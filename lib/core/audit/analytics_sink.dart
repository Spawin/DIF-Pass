/// Seam between AuditLogger and whatever forwards events to the cloud.
/// See docs/superpowers/specs/2026-09-24-firebase-audit-cloud-design.md.
abstract class AnalyticsSink {
  void logEvent(String name, Map<String, Object> parameters);
}

/// Default sink used whenever cloud forwarding is off - does nothing.
class NoopAnalyticsSink implements AnalyticsSink {
  const NoopAnalyticsSink();

  @override
  void logEvent(String name, Map<String, Object> parameters) {}
}
