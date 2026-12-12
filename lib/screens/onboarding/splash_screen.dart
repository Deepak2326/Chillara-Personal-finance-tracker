import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/database_provider.dart';
import '../../providers/transactions_provider.dart';
import '../../utils/constants.dart';
import '../auth/login_screen.dart';
import '../auth/email_verification_screen.dart';
import '../main_shell.dart';
import 'onboarding_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnim = CurvedAnimation(
        parent: _animController, curve: Curves.easeIn);
    _scaleAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
          parent: _animController, curve: Curves.easeOutBack),
    );
    _animController.forward();

    // Navigate after animation
    Future.delayed(const Duration(milliseconds: 2000), _navigate);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _navigate() async {
    if (!mounted) return;

    final db = ref.read(databaseProvider);
    final authService = ref.read(authServiceProvider);

    // Check first launch
    final launched = await db.getPreference('has_launched');
    final isFirstLaunch = launched == null;

    if (isFirstLaunch) {
      await db.setPreference('has_launched', 'true');
    }

    // Wait for splash animation and Firebase to restore persisted login
    final results = await Future.wait([
      Future.delayed(const Duration(milliseconds: 2000)),
      authService.waitForAuthReady(),
    ]);

    if (!mounted) return;

    final user = results[1] as fb.User?;

    if (user != null) {
      // Refresh verification status from server
      await authService.reloadUser();
    }

    if (!mounted) return;

    final resolvedUser = authService.currentUser;

    if (resolvedUser == null) {
      // Not logged in
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => isFirstLaunch
              ? const OnboardingScreen()
              : const LoginScreen(),
        ),
      );
      return;
    }

    if (!resolvedUser.emailVerified) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              EmailVerificationScreen(email: resolvedUser.email ?? ''),
        ),
      );
      return;
    }

    // Logged in — restore cloud data, seed demo only if account is empty
    await ref
        .read(transactionsNotifierProvider.notifier)
        .syncAndSeedIfEmpty();
    ref.invalidate(categoryBudgetsProvider);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.primaryColor,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // App icon placeholder
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet,
                    size: 56,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingL),
                const Text(
                  'Chillara',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingS),
                Text(
                  'Know where your money goes',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeM,
                    color: Colors.white.withValues(alpha: 0.8),
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingXXL),
                SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
