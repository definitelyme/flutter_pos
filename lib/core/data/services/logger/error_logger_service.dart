import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:injectable/injectable.dart';

import 'package:flutter_pos/utils/utils.dart';

@lazySingleton
class ErrorLoggerService {
  final FirebaseCrashlytics _crashlytics;
  final DebugModeWrapper _debugMode;

  ErrorLoggerService(
    this._crashlytics, {
    @ignoreParam DebugModeWrapper? debugMode,
  }) : _debugMode = debugMode ?? DebugModeWrapper();

  void log({
    required Object error,
    StackTrace? stackTrace,
    String? title,
    String? message,
    String? state,
  }) {
    ce(error, title: title, message: message, state: state);

    if (!_debugMode.isDebugMode) {
      unawaited(_crashlytics.recordError(error, stackTrace));
    }
  }
}
