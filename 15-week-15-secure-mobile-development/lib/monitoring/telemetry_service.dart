import 'package:flutter/foundation.dart';

/// A privacy-safe local fallback used when a Firebase project is unavailable.
///
/// The allowlist prevents note contents, email addresses, API keys, or arbitrary
/// user data from being written as analytics parameters. Replace the writer
/// with Firebase Analytics/Crashlytics only after configuring a real Firebase
/// app and reviewing its data collection settings.
class LocalTelemetryService {
  LocalTelemetryService({void Function(String message)? write})
    : _write = write ?? debugPrint;

  final void Function(String message) _write;

  static const _eventNames = {'note_created', 'beta_feedback_sent'};
  static const _screenNames = {'notes', 'settings'};

  void logEvent(String name, {String? screenName}) {
    if (!_eventNames.contains(name)) {
      throw ArgumentError.value(name, 'name', 'Event is not allowlisted.');
    }
    final safeScreen = _screenNames.contains(screenName) ? screenName : null;
    final parameters = safeScreen == null ? '' : ' screen_name=$safeScreen';
    _write('telemetry event=$name$parameters');
  }

  void recordError(Object error, StackTrace stack, {required bool fatal}) {
    // Deliberately omit error.toString() so user supplied text cannot leak.
    _write('telemetry error_type=${error.runtimeType} fatal=$fatal');
  }
}

final localTelemetry = LocalTelemetryService();
