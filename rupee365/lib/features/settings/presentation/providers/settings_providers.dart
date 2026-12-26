import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/core_providers.dart';

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ref.watch(storageServiceProvider).themeMode;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref.read(storageServiceProvider).setThemeMode(mode);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class DefaultCurrencyNotifier extends Notifier<String> {
  @override
  String build() {
    return ref.watch(storageServiceProvider).defaultCurrency;
  }

  Future<void> setCurrency(String currencyCode) async {
    state = currencyCode;
    await ref.read(storageServiceProvider).setDefaultCurrency(currencyCode);
  }
}

final defaultCurrencyProvider =
    NotifierProvider<DefaultCurrencyNotifier, String>(
      DefaultCurrencyNotifier.new,
    );
