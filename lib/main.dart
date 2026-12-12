import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'providers/theme_provider.dart';
import 'utils/constants.dart';
import 'screens/onboarding/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    const ProviderScope(
      child: ChillaraApp(),
    ),
  );
}

class ChillaraApp extends ConsumerWidget {
  const ChillaraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'Chillara',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      home: const SplashScreen(),
    );
  }

  // ── Light theme ───────────────────────────────────────────

  ThemeData _buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppConstants.primaryColor,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppConstants.backgroundColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppConstants.surfaceColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme:
            IconThemeData(color: AppConstants.textPrimaryColor),
        titleTextStyle: TextStyle(
          color: AppConstants.textPrimaryColor,
          fontSize: AppConstants.fontSizeXL,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(AppConstants.radiusM),
          ),
        ),
      ),
      inputDecorationTheme: _inputTheme(Brightness.light),
      navigationBarTheme: _navBarTheme(Brightness.light),
      cardTheme: _cardTheme(Brightness.light),
      chipTheme: _chipTheme(Brightness.light),
    );
  }

  // ── Dark theme ────────────────────────────────────────────

  ThemeData _buildDarkTheme() {
    const darkSurface = Color(0xFF1E1E2E);
    const darkBackground = Color(0xFF13131F);
    const darkText = Color(0xFFE2E8F0);
    const darkSecondary = Color(0xFF94A3B8);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppConstants.primaryColor,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: darkText),
        titleTextStyle: TextStyle(
          color: darkText,
          fontSize: AppConstants.fontSizeXL,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(AppConstants.radiusM),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingM,
          vertical: AppConstants.spacingM,
        ),
        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(AppConstants.radiusM),
          borderSide:
              const BorderSide(color: Color(0xFF334155)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(AppConstants.radiusM),
          borderSide:
              const BorderSide(color: Color(0xFF334155)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(AppConstants.radiusM),
          borderSide: const BorderSide(
              color: AppConstants.primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(AppConstants.radiusM),
          borderSide: const BorderSide(
              color: AppConstants.errorColor),
        ),
        labelStyle:
            const TextStyle(color: darkSecondary),
        hintStyle:
            const TextStyle(color: darkSecondary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: darkSurface,
        elevation: 8,
        indicatorColor:
            AppConstants.primaryColor.withValues(alpha: 0.2),
        labelTextStyle:
            WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: AppConstants.primaryColor,
              fontSize: AppConstants.fontSizeXS,
              fontWeight: FontWeight.w600,
            );
          }
          return const TextStyle(
            color: darkSecondary,
            fontSize: AppConstants.fontSizeXS,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(
                color: AppConstants.primaryColor);
          }
          return const IconThemeData(color: darkSecondary);
        }),
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(AppConstants.radiusL),
        ),
      ),
    );
  }

  // ── Shared sub-themes ─────────────────────────────────────

  InputDecorationTheme _inputTheme(Brightness brightness) {
    return InputDecorationTheme(
      filled: true,
      fillColor: AppConstants.surfaceColor,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingM,
        vertical: AppConstants.spacingM,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        borderSide:
            const BorderSide(color: Color(0xFFD1D5DB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        borderSide:
            const BorderSide(color: Color(0xFFD1D5DB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        borderSide: const BorderSide(
            color: AppConstants.primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        borderSide:
            const BorderSide(color: AppConstants.errorColor),
      ),
      labelStyle: const TextStyle(
          color: AppConstants.textSecondaryColor),
    );
  }

  NavigationBarThemeData _navBarTheme(Brightness brightness) {
    return NavigationBarThemeData(
      backgroundColor: AppConstants.surfaceColor,
      elevation: 8,
      indicatorColor:
          AppConstants.primaryColor.withValues(alpha: 0.12),
      labelTextStyle:
          WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            color: AppConstants.primaryColor,
            fontSize: AppConstants.fontSizeXS,
            fontWeight: FontWeight.w600,
          );
        }
        return const TextStyle(
          color: AppConstants.textSecondaryColor,
          fontSize: AppConstants.fontSizeXS,
        );
      }),
    );
  }

  CardThemeData _cardTheme(Brightness brightness) {
    return CardThemeData(
      color: AppConstants.surfaceColor,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(AppConstants.radiusL),
      ),
    );
  }

  ChipThemeData _chipTheme(Brightness brightness) {
    return ChipThemeData(
      backgroundColor: AppConstants.surfaceColor,
      labelStyle:
          const TextStyle(fontSize: AppConstants.fontSizeS),
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(AppConstants.radiusXXL),
      ),
      side: const BorderSide(color: Color(0xFFD1D5DB)),
    );
  }
}
