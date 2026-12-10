import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_mobile_development/monitoring/telemetry_service.dart';

void main() {
  test('logs only allowlisted event names and screen metadata', () {
    final messages = <String>[];
    final telemetry = LocalTelemetryService(write: messages.add);

    telemetry.logEvent('beta_feedback_sent', screenName: 'settings');

    expect(messages, [
      'telemetry event=beta_feedback_sent screen_name=settings',
    ]);
  });

  test('does not write exception messages that may contain user data', () {
    final messages = <String>[];
    final telemetry = LocalTelemetryService(write: messages.add);
    final error = StateError('private note contents');

    telemetry.recordError(error, StackTrace.current, fatal: false);

    expect(messages.single, 'telemetry error_type=StateError fatal=false');
    expect(messages.single, isNot(contains('private note contents')));
  });

  test('rejects event names outside the allowlist', () {
    final telemetry = LocalTelemetryService(write: (_) {});

    expect(
      () => telemetry.logEvent('note_title: private text'),
      throwsArgumentError,
    );
  });
}
