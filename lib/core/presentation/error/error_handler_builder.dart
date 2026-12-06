import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_pos/core/constants/export.dart';
import 'package:flutter_pos/core/data/export.dart';
import 'package:flutter_pos/core/presentation/export.dart';
import 'package:flutter_pos/managers/export.dart';
import 'package:flutter_pos/utils/utils.dart';

class ErrorHandlerBuilder extends ConsumerStatefulWidget {
  final Widget? child;

  const ErrorHandlerBuilder({
    super.key,
    this.child,
  });

  @override
  ErrorHandlerBuilderState createState() => ErrorHandlerBuilderState();
}

class ErrorHandlerBuilderState extends ConsumerState<ErrorHandlerBuilder> {
  ErrorLoggerService get _errorLoggerService => getIt();
  AppRoutes get _appRoutes => ref.read(appRoutesProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ErrorWidget.builder = (error) => AppErrorWidget(error: error, textOnly: true);
      FlutterError.onError = onFlutterError;
      PlatformDispatcher.instance.onError = onPlatformError;
    });
  }

  void onFlutterError(FlutterErrorDetails flutterError) {
    ce(flutterError.exception);
    _errorLoggerService.log(error: flutterError);

    if (!mounted) return;

    final library = flutterError.library?.toLowerCase() ?? '';
    if (Constants.nonCriticalErrorLibraries.any((lib) => library.contains(lib))) {
      return;
    }

    _navigateToErrorScreen(ErrorScreenParam(flutterError: flutterError));
  }

  bool onPlatformError(Object error, StackTrace stackTrace) {
    ce(error);
    _errorLoggerService.log(error: error, stackTrace: stackTrace);

    if (!mounted) return false;

    _navigateToErrorScreen(ErrorScreenParam(error: error, stackTrace: stackTrace));
    return true;
  }

  void _navigateToErrorScreen(ErrorScreenParam param) {
    if (_appRoutes.router.routeInformationProvider.value.uri.path != '/error') {
      _appRoutes.router.go('/error', extra: param);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: widget.child ?? const SizedBox.shrink(),
    );
  }
}
