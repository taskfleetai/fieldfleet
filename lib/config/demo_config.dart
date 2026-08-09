/// Compile-time configuration for TaskFleet's public FieldFleet demo.
///
/// Demo credentials are intentionally supplied only to the deployed web build
/// with `--dart-define`; they are not defaults for self-hosted installations.
class DemoConfig {
  DemoConfig._();

  static const bool isReadOnly =
      bool.fromEnvironment('READ_ONLY_DEMO', defaultValue: false);

  static const String email = String.fromEnvironment('DEMO_EMAIL');
  static const String password = String.fromEnvironment('DEMO_PASSWORD');

  static const String sourceUrl = 'https://github.com/taskfleetai/fieldfleet';

  static bool get hasCredentials => email.isNotEmpty && password.isNotEmpty;
}
