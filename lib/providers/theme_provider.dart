import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local/app_database.dart';
import 'database_provider.dart';

// ── Theme notifier — persists choice to SQLite ────────────────
class ThemeNotifier extends StateNotifier<ThemeMode> {
  final AppDatabase _db;

  ThemeNotifier(this._db) : super(ThemeMode.system) {
    _load();
  }

  Future<void> _load() async {
    final saved = await _db.getPreference('theme_mode');
    if (saved == 'dark') {
      state = ThemeMode.dark;
    } else if (saved == 'light') {
      state = ThemeMode.light;
    } else {
      state = ThemeMode.system;
    }
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = mode;
    await _db.setPreference('theme_mode', mode.name);
  }

  Future<void> toggle() async {
    final next =
        state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setTheme(next);
  }

  bool get isDark => state == ThemeMode.dark;
}

final themeProvider =
    StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier(ref.watch(databaseProvider));
});
