import 'package:flutter/material.dart';
import 'package:dif_pass/l10n/app_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/audit/audit_logger.dart';
import 'core/audit/audit_providers.dart';
import 'core/audit/firebase_analytics_sink.dart';
import 'core/router/app_router.dart';
import 'core/settings/app_settings.dart';
import 'core/settings/settings_providers.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp().timeout(const Duration(seconds: 5));
  } catch (e) {
    // ponytail: cloud analytics is optional, the offline app must still start.
    debugPrint('Firebase.initializeApp failed: $e');
  }
  final initialSettings = await AppSettings.load();
  final auditLogger = AuditLogger(
    enabled: initialSettings.auditEnabled,
    cloudEnabled: initialSettings.auditCloudEnabled,
    fileResolver: resolveAuditFile,
    analyticsSink: const FirebaseAnalyticsSink(),
  );
  await auditLogger.init();
  runApp(
    ProviderScope(
      overrides: [
        appSettingsProvider.overrideWith(() => AppSettingsNotifier(initialSettings)),
        auditLoggerProvider.overrideWithValue(auditLogger),
      ],
      child: const DifPassApp(),
    ),
  );
}

class DifPassApp extends ConsumerWidget {
  const DifPassApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeOverride = ref.watch(appSettingsProvider).localeOverride;
    return MaterialApp.router(
      title: 'DIF Pass',
      theme: buildAppTheme(),
      routerConfig: appRouter,
      locale: localeOverride != null ? Locale(localeOverride) : null,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
