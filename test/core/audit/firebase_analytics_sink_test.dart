import 'package:dif_pass/core/audit/firebase_analytics_sink.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('booleans are sent as 0/1, since Analytics only accepts strings and numbers', () {
    expect(
      toAnalyticsParameters({'generic': true, 'other': false, 'count': 3, 'action': 'export'}),
      {'generic': 1, 'other': 0, 'count': 3, 'action': 'export'},
    );
  });

  // Firebase is deliberately not initialized here: same situation as a failed
  // Firebase.initializeApp() at startup. An unhandled async error would fail
  // the test.
  test('never throws when Firebase is not initialized', () async {
    const sink = FirebaseAnalyticsSink();

    expect(() => sink.setCollectionEnabled(true), returnsNormally);
    expect(() => sink.logEvent('backup_action', {'action': 'export'}), returnsNormally);
    await Future<void>.delayed(Duration.zero);
  });
}
