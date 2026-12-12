// app.dart — The root widget of the Chillara application.
//
// This file wires together:
//   - The theme (colors, fonts, visual design)
//   - The router (which screen to show and when)
//
// Think of this as the "frame" of the app — everything visible
// lives inside this widget.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class ChillaraApp extends ConsumerWidget {
  const ChillaraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the router — it rebuilds navigation when auth state changes
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Chillara',
      debugShowCheckedModeBanner: false,

      // Light theme
      theme: AppTheme.lightTheme,

      // Dark theme
      darkTheme: AppTheme.darkTheme,

      // Follows the device's system setting (light/dark)
      themeMode: ThemeMode.system,

      // go_router handles all navigation declaratively
      routerConfig: router,
    );
  }
}
