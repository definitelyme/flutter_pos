import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_pos/core/constants/export.dart';
import 'package:flutter_pos/core/presentation/export.dart';
import 'package:flutter_pos/managers/export.dart';

final themeNotifierProvider = NotifierProvider<ThemeNotifier, ThemeState>(
  ThemeNotifier.new,
);

class ThemeNotifier extends Notifier<ThemeState> {
  SharedPreferences get _sharedPreferences => getIt();

  @override
  ThemeState build() {
    final stored = _sharedPreferences.getString(Constants.selectedBrightnessKey);
    final isLight = stored == 'light';

    return ThemeState(
      isLight: isLight,
      themeData: AppTheme().init(
        brightness: isLight ? Brightness.light : Brightness.dark,
      ),
    );
  }

  Future<void> changeBrightness(bool isLight) async {
    await _sharedPreferences.setString(
      Constants.selectedBrightnessKey,
      isLight ? 'light' : 'dark',
    );
    state = ThemeState(
      isLight: isLight,
      themeData: AppTheme().init(
        brightness: isLight ? Brightness.light : Brightness.dark,
      ),
    );
  }
}
