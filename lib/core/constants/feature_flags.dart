/// Feature flags controlling rollout of capabilities.
class FeatureFlags {
  FeatureFlags._();

  /// Whether payment reminders are enabled in the UI.
  /// Local notifications only (iOS); hidden where unsupported.
  static const bool kRemindersEnabled = true;
}
