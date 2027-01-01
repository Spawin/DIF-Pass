import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/audit/audit_providers.dart';
import '../../../../core/settings/settings_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../beneficiaries/presentation/providers/beneficiary_providers.dart';
import '../../../events/presentation/providers/event_providers.dart';
import '../../../tickets/presentation/providers/ticket_providers.dart';
import '../check_in_feedback.dart';
import '../check_in_processor.dart';
import '../providers/check_in_providers.dart';
import '../widgets/check_in_manual_entry_field.dart';

class CheckInScanScreen extends ConsumerStatefulWidget {
  const CheckInScanScreen({required this.eventId, super.key});

  final int eventId;

  @override
  ConsumerState<CheckInScanScreen> createState() => _CheckInScanScreenState();
}

class _CheckInScanScreenState extends ConsumerState<CheckInScanScreen> {
  final _controller = MobileScannerController();
  bool _manualEntry = false;
  bool _busy = false;
  CheckInFeedback? _feedback;
  int _scanGeneration = 0;
  DateTime? _feedbackShownAt;
  String? _feedbackPresenceMode;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_busy) return;
    final rawValue =
        capture.barcodes.isEmpty ? null : capture.barcodes.first.rawValue;
    if (rawValue == null) return;
    await _process(rawValue);
  }

  Future<void> _process(String rawInput) async {
    final generation = ++_scanGeneration;
    setState(() => _busy = true);
    await _controller.stop();

    CheckInFeedback? feedback;
    if (mounted) {
      try {
        final event = await ref.read(eventProvider(widget.eventId).future);
        feedback = await processCheckIn(
          ticketRepository: ref.read(ticketRepositoryProvider),
          checkInRepository: ref.read(checkInRepositoryProvider),
          beneficiaryRepository: ref.read(beneficiaryRepositoryProvider),
          eventId: widget.eventId,
          presenceMode: event.presenceMode,
          rawInput: rawInput,
        );
        if (mounted) {
          setState(() => _feedback = feedback);
          _feedbackShownAt = DateTime.now();
          _feedbackPresenceMode = event.presenceMode.name;
          if (feedback is CheckInFeedbackRecorded) {
            HapticFeedback.mediumImpact();
          } else {
            HapticFeedback.heavyImpact();
          }
        }
      } catch (_) {
        if (mounted) {
          final l10n = AppLocalizations.of(context)!;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.checkinUnexpectedError)),
          );
        }
        _dismissFeedback();
        return;
      }
    }

    if (feedback != null && checkInFeedbackAutoDismisses(feedback)) {
      final delayMs = ref.read(appSettingsProvider).checkinFeedbackDelayMs;
      await Future<void>.delayed(Duration(milliseconds: delayMs));
      if (generation == _scanGeneration) {
        _dismissFeedback(auto: true);
      }
    }
    // Exceptions (already recorded / not found) wait for the overlay's OK
    // button to call _dismissFeedback instead of a timer.
  }

  void _dismissFeedback({bool auto = false}) {
    if (!mounted) return;
    final feedback = _feedback;
    final shownAt = _feedbackShownAt;
    if (feedback != null && shownAt != null) {
      ref.read(auditLoggerProvider).logCheckinScan(
            result: checkInFeedbackResultLabel(feedback),
            presenceMode: _feedbackPresenceMode ?? 'simple',
            feedbackDurationMs: DateTime.now().difference(shownAt).inMilliseconds,
            dismissedBy: auto ? 'auto' : 'manual',
          );
    }
    _feedbackShownAt = null;
    _scanGeneration++;
    setState(() {
      _feedback = null;
      _busy = false;
    });
    if (!_manualEntry) {
      _controller.start();
    }
  }

  void _toggleManualEntry() {
    setState(() => _manualEntry = !_manualEntry);
    if (_manualEntry) {
      _controller.stop();
    }
  }

  List<({String name, String readableId})> _ticketHolders() {
    final tickets =
        ref.watch(ticketsProvider(widget.eventId)).valueOrNull ?? const [];
    final beneficiaries =
        ref.watch(beneficiariesProvider(widget.eventId)).valueOrNull ??
            const [];
    final names = {for (final b in beneficiaries) b.id: b.name};
    return [
      for (final ticket in tickets)
        (
          name: names[ticket.beneficiaryId] ?? '',
          readableId: ticket.readableId,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final eventAsync = ref.watch(eventProvider(widget.eventId));
    final (checkedIn, total) = ref.watch(checkInCounterProvider(widget.eventId));

    return Scaffold(
      appBar: AppBar(
        title: eventAsync.when(
          data: (event) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.checkinScreenTitle),
              Text(event.name, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          loading: () => Text(l10n.checkinScreenTitle),
          error: (_, _) => Text(l10n.checkinScreenTitle),
        ),
        actions: [
          if (!_manualEntry)
            ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, state, _) => IconButton(
                icon: Icon(
                  state.torchState == TorchState.on
                      ? Icons.flash_on
                      : Icons.flash_off,
                ),
                tooltip: l10n.checkinTorchAction,
                onPressed: state.torchState == TorchState.unavailable
                    ? null
                    : _controller.toggleTorch,
              ),
            ),
          IconButton(
            icon: Icon(
              _manualEntry ? Icons.qr_code_scanner : Icons.keyboard_outlined,
            ),
            tooltip: _manualEntry
                ? l10n.checkinBackToScanAction
                : l10n.checkinManualEntryToggleAction,
            onPressed: _busy ? null : _toggleManualEntry,
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: l10n.checkinHistoryAction,
            onPressed: () => context.push('/events/${widget.eventId}/checkin/history'),
          ),
        ],
      ),
      body: Stack(
        children: [
          if (!_manualEntry)
            MobileScanner(
              controller: _controller,
              onDetect: _onDetect,
              overlayBuilder: (context, constraints) {
                final size = constraints.biggest;
                final windowSide = size.shortestSide * 0.7;
                final scanWindow = Rect.fromCenter(
                  center: size.center(Offset.zero),
                  width: windowSide,
                  height: windowSide,
                );
                return ScanWindowOverlay(
                  controller: _controller,
                  scanWindow: scanWindow,
                  borderColor: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  borderWidth: 3,
                ).animate(onPlay: (controller) => controller.repeat(reverse: true)).scale(
                      begin: const Offset(1, 1),
                      end: const Offset(1.03, 1.03),
                      duration: 900.ms,
                    );
              },
            )
          else
            // Top padding keeps the field clear of the counter pill.
            Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 56),
                child: CheckInManualEntryField(
                  enabled: !_busy,
                  onSubmit: _process,
                  suggestions: _ticketHolders(),
                ),
              ),
            ),
          Positioned(
            top: 16,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.ink.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  l10n.checkinCounterLabel(checkedIn, total),
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.merge(ticketMonoStyle(Theme.of(context).colorScheme))
                      .copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                )
                    .animate(key: ValueKey(checkedIn))
                    .scale(duration: 300.ms)
                    .fadeIn(duration: 300.ms),
              ),
            ),
          ),
          if (_feedback != null)
            _CheckInFeedbackOverlay(feedback: _feedback!, locale: locale, onDismiss: _dismissFeedback),
        ],
      ),
    );
  }
}

class _CheckInFeedbackOverlay extends StatelessWidget {
  const _CheckInFeedbackOverlay({
    required this.feedback,
    required this.locale,
    required this.onDismiss,
  });

  final CheckInFeedback feedback;
  final String locale;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isSuccess = feedback is CheckInFeedbackRecorded;
    // Three outcomes, three colors: recorded, already recorded, unknown.
    final (color, foreground, icon) = switch (feedback) {
      CheckInFeedbackRecorded() => (
          AppColors.teal,
          Colors.white,
          Icons.check_circle,
        ),
      CheckInFeedbackAlreadyRecorded() => (
          AppColors.ochre,
          AppColors.ink,
          Icons.warning_rounded,
        ),
      CheckInFeedbackNotFound() => (
          theme.colorScheme.error,
          Colors.white,
          Icons.error,
        ),
    };

    String? name;
    Uint8List? photo;
    String? message;
    switch (feedback) {
      case CheckInFeedbackRecorded(:final beneficiaryName, :final beneficiaryPhoto):
        name = beneficiaryName;
        photo = beneficiaryPhoto;
      case CheckInFeedbackAlreadyRecorded(
          :final beneficiaryName,
          :final scannedAt,
          :final beneficiaryPhoto,
        ):
        name = beneficiaryName;
        photo = beneficiaryPhoto;
        message = l10n.checkinAlreadyRecordedMessage(
          DateFormat.Hm(locale).format(scannedAt),
        );
      case CheckInFeedbackNotFound():
        message = l10n.checkinNotFoundMessage;
    }

    return Positioned.fill(
      child: GestureDetector(
        // A success can be skipped by tapping anywhere; the two exceptions
        // still need the explicit OK.
        onTap: isSuccess ? onDismiss : null,
        child: ColoredBox(
          color: color.withValues(alpha: 0.92),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: foreground, size: 96),
                  const SizedBox(height: 24),
                  if (photo != null) ...[
                    CircleAvatar(
                      backgroundImage: MemoryImage(photo),
                      radius: 72,
                    ),
                    const SizedBox(height: 24),
                  ],
                  if (name != null)
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.displaySmall
                          ?.copyWith(color: foreground),
                    ),
                  if (message != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(color: foreground),
                    ),
                  ],
                  const SizedBox(height: 24),
                  TextButton(
                    onPressed: onDismiss,
                    child: Text(
                      isSuccess ? l10n.checkinSkipAction : l10n.commonOk,
                      style: TextStyle(color: foreground, fontSize: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
