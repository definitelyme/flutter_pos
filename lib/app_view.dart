import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_pos/core/locale/export.dart';
import 'package:flutter_pos/core/presentation/export.dart';
import 'package:flutter_pos/managers/export.dart';

class AppView extends ConsumerWidget {
  const AppView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeData = ref.watch(themeNotifierProvider.select((state) => state.themeData));
    final routerConfig = ref.watch(appRoutesProvider).router;

    return MaterialApp.router(
      title: 'Flutter POS',
      theme: themeData,
      debugShowCheckedModeBanner: kDebugMode,
      routerConfig: routerConfig,
      locale: AppLocale.defaultLocale,
      supportedLocales: AppLocale.supportedLocales,
      localizationsDelegates: AppLocale.localizationsDelegates,
      builder: (context, child) => ErrorHandlerBuilder(child: child),
    );
  }
}
