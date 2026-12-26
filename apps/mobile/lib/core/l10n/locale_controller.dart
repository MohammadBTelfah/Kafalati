import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/secure_storage.dart';

const arabic = Locale('ar');
const english = Locale('en');
const _key = 'locale';

/// Arabic until the user picks another language, whatever the phone language is.
class LocaleController extends AsyncNotifier<Locale> {
  @override
  Future<Locale> build() async {
    try {
      final saved = await ref.watch(secureStorageProvider).read(key: _key);
      return saved == english.languageCode ? english : arabic;
    } on Exception {
      return arabic;
    }
  }

  Future<void> toggle() => set(state.value == english ? arabic : english);

  Future<void> set(Locale next) async {
    state = AsyncData(next);
    await ref
        .read(secureStorageProvider)
        .write(key: _key, value: next.languageCode);
  }
}

final localeProvider = AsyncNotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);
