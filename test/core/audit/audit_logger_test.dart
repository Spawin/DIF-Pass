import 'dart:convert';
import 'dart:io';

import 'package:dif_pass/core/audit/analytics_sink.dart';
import 'package:dif_pass/core/audit/audit_logger.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.path);
  final String path;
  @override
  Future<String?> getApplicationSupportPath() async => path;
}

class _FakeAnalyticsSink implements AnalyticsSink {
  final calls = <(String, Map<String, Object>)>[];
  final collection = <bool>[];

  @override
  void setCollectionEnabled(bool value) => collection.add(value);

  @override
  void logEvent(String name, Map<String, Object> parameters) {
    calls.add((name, parameters));
  }
}

class _ThrowingAnalyticsSink implements AnalyticsSink {
  @override
  void setCollectionEnabled(bool value) => throw StateError('no firebase');

  @override
  void logEvent(String name, Map<String, Object> parameters) => throw StateError('no firebase');
}

// ponytail: AuditLogger's log methods are deliberately fire-and-forget
// (void, not Future<void>) so instrumented call sites never await disk I/O.
// A single `Future<void>.delayed(Duration.zero)` is not always enough to let
// that write land on slower/antivirus-scanned disks (observed ~100ms here on
// Windows), so tests wait a short real delay instead of one event-loop turn.
const _writeSettleDelay = Duration(milliseconds: 800);

void main() {
  late Directory tempDir;
  late File auditFile;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('dif_pass_audit_test');
    auditFile = File(p.join(tempDir.path, 'audit.jsonl'));
  });

  tearDown(() => tempDir.delete(recursive: true));

  test('resolveAuditFile joins the app support path with audit.jsonl', () async {
    // Fakes only the platform channel that reports the directory path - no
    // real filesystem access, so this is safe from the File.exists()/
    // File.delete() hang this project's sandboxed test environment shows
    // when the target actually exists on disk (see settings_screen_test.dart
    // for the fuller writeup).
    final original = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _FakePathProviderPlatform('some/app/support/dir');
    addTearDown(() => PathProviderPlatform.instance = original);

    final file = await resolveAuditFile();

    expect(file.path, p.join('some/app/support/dir', 'audit.jsonl'));
  });

  AuditLogger buildLogger({bool enabled = true}) => AuditLogger(
        enabled: enabled,
        fileResolver: () async => auditFile,
      );

  Future<List<Map<String, dynamic>>> readLines() async {
    if (!await auditFile.exists()) return [];
    final lines = await auditFile.readAsLines();
    return lines
        .where((l) => l.trim().isNotEmpty)
        .map((l) => jsonDecode(l) as Map<String, dynamic>)
        .toList();
  }

  test('a disabled logger writes nothing', () async {
    final logger = buildLogger(enabled: false);
    logger.logCheckinScan(
      result: 'new',
      presenceMode: 'simple',
      feedbackDurationMs: 1800,
      dismissedBy: 'auto',
    );
    await Future<void>.delayed(_writeSettleDelay);

    expect(await auditFile.exists(), isFalse);
  });

  test('logCheckinScan appends a well-formed line with the expected keys', () async {
    final logger = buildLogger();
    logger.logCheckinScan(
      result: 'already',
      presenceMode: 'multiple',
      feedbackDurationMs: 2400,
      dismissedBy: 'manual',
    );
    await Future<void>.delayed(_writeSettleDelay);

    final lines = await readLines();
    expect(lines, hasLength(1));
    expect(lines.single['type'], 'checkin_scan');
    expect(lines.single['result'], 'already');
    expect(lines.single['presenceMode'], 'multiple');
    expect(lines.single['feedbackDurationMs'], 2400);
    expect(lines.single['dismissedBy'], 'manual');
    expect(lines.single['ts'], isNotNull);
    expect(lines.single['session'], isNotNull);
  });

  test('each of the six log methods writes its own event type', () async {
    final logger = buildLogger();
    logger.logEventCreated(presenceMode: 'simple', customFieldCount: 2);
    logger.logTicketsGenerated(count: 10, durationMs: 50);
    logger.logBeneficiariesImported(rowCount: 5, errorCount: 1, durationMs: 30);
    logger.logEventArchiveAction(action: 'archive');
    logger.logBackupAction(action: 'export');
    await Future<void>.delayed(_writeSettleDelay);

    final types = (await readLines()).map((l) => l['type']).toList();
    expect(
      types,
      containsAll(<String>[
        'event_created',
        'tickets_generated',
        'beneficiaries_imported',
        'event_archive_action',
        'backup_action',
      ]),
    );
  });

  test('logTicketsGenerated defaults generic to false and records it when true', () async {
    final logger = buildLogger();
    logger.logTicketsGenerated(count: 3, durationMs: 20);
    logger.logTicketsGenerated(count: 2, durationMs: 15, generic: true);
    await Future<void>.delayed(_writeSettleDelay);

    final lines = await readLines();
    expect(lines, hasLength(2));
    expect(lines[0]['generic'], isFalse);
    expect(lines[1]['generic'], isTrue);
  });

  test('two log calls from the same logger share the same session id', () async {
    final logger = buildLogger();
    logger.logBackupAction(action: 'export');
    logger.logBackupAction(action: 'import');
    await Future<void>.delayed(_writeSettleDelay);

    final lines = await readLines();
    expect(lines, hasLength(2));
    expect(lines[0]['session'], lines[1]['session']);
  });

  test('a fresh logger instance has a different session id', () async {
    final a = buildLogger();
    final b = buildLogger();
    a.logBackupAction(action: 'export');
    b.logBackupAction(action: 'export');
    await Future<void>.delayed(_writeSettleDelay);

    final lines = await readLines();
    expect(lines[0]['session'], isNot(lines[1]['session']));
  });

  test('setEnabled(false) stops future writes without touching the file', () async {
    final logger = buildLogger();
    logger.logBackupAction(action: 'export');
    await Future<void>.delayed(_writeSettleDelay);
    logger.setEnabled(false);
    logger.logBackupAction(action: 'import');
    await Future<void>.delayed(_writeSettleDelay);

    final lines = await readLines();
    expect(lines, hasLength(1));
  });

  test('cloud forwarding is off by default even when local logging is on', () async {
    final sink = _FakeAnalyticsSink();
    final logger = AuditLogger(
      enabled: true,
      fileResolver: () async => auditFile,
      analyticsSink: sink,
    );
    logger.logBackupAction(action: 'export');
    await Future<void>.delayed(_writeSettleDelay);

    expect(sink.calls, isEmpty);
    expect(await readLines(), hasLength(1));
  });

  test('cloud forwarding sends the event name and fields when both flags are on', () async {
    final sink = _FakeAnalyticsSink();
    final logger = AuditLogger(
      enabled: true,
      cloudEnabled: true,
      fileResolver: () async => auditFile,
      analyticsSink: sink,
    );
    logger.logCheckinScan(
      result: 'new',
      presenceMode: 'simple',
      feedbackDurationMs: 1800,
      dismissedBy: 'auto',
    );
    await Future<void>.delayed(_writeSettleDelay);

    expect(sink.calls, hasLength(1));
    expect(sink.calls.single.$1, 'checkin_scan');
    expect(sink.calls.single.$2, {
      'result': 'new',
      'presenceMode': 'simple',
      'feedbackDurationMs': 1800,
      'dismissedBy': 'auto',
    });
  });

  test('cloud forwarding stays off when only cloudEnabled is set but local logging is off', () async {
    final sink = _FakeAnalyticsSink();
    final logger = AuditLogger(
      enabled: false,
      cloudEnabled: true,
      fileResolver: () async => auditFile,
      analyticsSink: sink,
    );
    logger.logBackupAction(action: 'export');
    await Future<void>.delayed(_writeSettleDelay);

    expect(sink.calls, isEmpty);
    expect(await auditFile.exists(), isFalse);
  });

  test('setCloudEnabled(true) turns on forwarding without recreating the logger', () async {
    final sink = _FakeAnalyticsSink();
    final logger = AuditLogger(
      enabled: true,
      fileResolver: () async => auditFile,
      analyticsSink: sink,
    );
    logger.logBackupAction(action: 'export');
    await Future<void>.delayed(_writeSettleDelay);
    logger.setCloudEnabled(true);
    logger.logBackupAction(action: 'import');
    await Future<void>.delayed(_writeSettleDelay);

    expect(sink.calls, hasLength(1));
    expect(sink.calls.single.$1, 'backup_action');
  });

  test('a write failure does not throw', () async {
    // fileResolver pointing at a path whose parent cannot be created
    // (a file used as a directory segment) simulates a write failure.
    final blocker = File(p.join(tempDir.path, 'blocker'));
    await blocker.writeAsString('x');
    final badFile = File(p.join(blocker.path, 'audit.jsonl'));
    final logger = AuditLogger(enabled: true, fileResolver: () async => badFile);

    expect(
      () => logger.logBackupAction(action: 'export'),
      returnsNormally,
    );
    await Future<void>.delayed(_writeSettleDelay);
  });

  group('analytics collection opt-in', () {
    late _FakeAnalyticsSink sink;
    setUp(() => sink = _FakeAnalyticsSink());

    AuditLogger build({required bool enabled, required bool cloudEnabled}) => AuditLogger(
          enabled: enabled,
          cloudEnabled: cloudEnabled,
          fileResolver: () async => auditFile,
          analyticsSink: sink,
        );

    for (final (enabled, cloudEnabled, expected) in [
      (false, false, false),
      (true, false, false),
      (false, true, false),
      (true, true, true),
    ]) {
      test('init with enabled=$enabled cloudEnabled=$cloudEnabled sets collection to $expected', () async {
        await build(enabled: enabled, cloudEnabled: cloudEnabled).init();

        expect(sink.collection, [expected]);
      });
    }

    test('init sets collection even when the log file cannot be resolved', () async {
      final logger = AuditLogger(
        enabled: true,
        cloudEnabled: true,
        fileResolver: () async => throw const FileSystemException('no dir'),
        analyticsSink: sink,
      );

      await logger.init();

      expect(sink.collection, [true]);
    });

    test('setEnabled(false) turns collection off', () {
      build(enabled: true, cloudEnabled: true).setEnabled(false);

      expect(sink.collection, [false]);
    });

    test('setCloudEnabled(false) turns collection off', () {
      build(enabled: true, cloudEnabled: true).setCloudEnabled(false);

      expect(sink.collection, [false]);
    });

    test('collection turns on only once both toggles are on', () {
      final logger = build(enabled: false, cloudEnabled: false);
      logger.setEnabled(true);
      logger.setCloudEnabled(true);

      expect(sink.collection, [false, true]);
    });

    test('a throwing sink never breaks init or the toggles', () async {
      final logger = AuditLogger(
        enabled: true,
        cloudEnabled: true,
        fileResolver: () async => auditFile,
        analyticsSink: _ThrowingAnalyticsSink(),
      );

      await expectLater(logger.init(), completes);
      expect(() => logger.setEnabled(false), returnsNormally);
      expect(() => logger.setCloudEnabled(false), returnsNormally);
    });
  });

  group('init', () {
    test('does nothing when no file exists', () async {
      final logger = buildLogger();
      await logger.init();
      expect(await auditFile.exists(), isFalse);
    });

    test('drops lines older than 12 months and keeps only the most recent 20000', () async {
      final now = DateTime.now();
      final old = now.subtract(const Duration(days: 400));
      final recent = now.subtract(const Duration(days: 1));
      final lines = [
        jsonEncode({'ts': old.toIso8601String(), 'session': 's', 'type': 'backup_action', 'action': 'export'}),
        for (var i = 0; i < 3; i++)
          jsonEncode({'ts': recent.toIso8601String(), 'session': 's', 'type': 'backup_action', 'action': 'export'}),
      ];
      await auditFile.writeAsString('${lines.join('\n')}\n');

      final logger = buildLogger();
      await logger.init();

      final kept = await readLines();
      expect(kept, hasLength(3));
      expect(kept.every((l) => DateTime.parse(l['ts'] as String).isAfter(old)), isTrue);
    });

    test('caps at the most recent 20000 lines even if all are recent', () async {
      final now = DateTime.now();
      final lines = List.generate(
        20005,
        (i) => jsonEncode({'ts': now.toIso8601String(), 'session': 's', 'type': 'backup_action', 'action': 'export'}),
      );
      await auditFile.writeAsString('${lines.join('\n')}\n');

      final logger = buildLogger();
      await logger.init();

      final kept = await auditFile.readAsLines();
      expect(kept.where((l) => l.trim().isNotEmpty), hasLength(AuditLogger.maxLines));
    });
  });
}
