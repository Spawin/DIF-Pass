import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

import 'analytics_sink.dart';

/// Production AnalyticsSink, backed by Google Analytics for Firebase. Only
/// the "never throws" contract is unit-tested; see
/// docs/superpowers/specs/2026-09-24-firebase-audit-cloud-design.md.
class FirebaseAnalyticsSink implements AnalyticsSink {
  const FirebaseAnalyticsSink();

  @override
  void setCollectionEnabled(bool value) => unawaited(
        _guard(() => FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(value)),
      );

  @override
  void logEvent(String name, Map<String, Object> parameters) => unawaited(
        _guard(() => FirebaseAnalytics.instance.logEvent(
              name: name,
              parameters: toAnalyticsParameters(parameters),
            )),
      );

  /// Covers both a synchronous throw (FirebaseAnalytics.instance when
  /// Firebase failed to initialize) and a failed platform call.
  Future<void> _guard(Future<void> Function() call) async {
    try {
      await call();
    } catch (e) {
      debugPrint('FirebaseAnalyticsSink failed: $e');
    }
  }
}

/// Analytics only accepts String and num parameter values.
@visibleForTesting
Map<String, Object> toAnalyticsParameters(Map<String, Object> parameters) =>
    parameters.map((key, value) => MapEntry(key, value is bool ? (value ? 1 : 0) : value));
