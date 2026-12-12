import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/transactions_provider.dart';
import '../../utils/constants.dart';
import '../main_shell.dart';
import 'login_screen.dart';

class EmailVerificationScreen extends ConsumerStatefulWidget {
  final String email;

  const EmailVerificationScreen({super.key, required this.email});

  @override
  ConsumerState<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen> {
  Timer? _checkTimer;
  Timer? _resendTimer;
  int _resendCountdown = 60;
  bool _canResend = false;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    _startResendCountdown();
    // Poll Firebase every 4 seconds to see if user clicked the link
    _checkTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      _checkIfVerified();
    });
  }

  @override
  void dispose() {
    _checkTimer?.cancel();
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendCountdown() {
    setState(() {
      _canResend = false;
      _resendCountdown = 60;
    });
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_resendCountdown > 0) {
          _resendCountdown--;
        } else {
          _canResend = true;
          timer.cancel();
        }
      });
    });
  }

  Future<void> _checkIfVerified() async {
    if (_isChecking) return;
    _isChecking = true;

    final isVerified =
        await ref.read(authNotifierProvider.notifier).checkEmailVerified();

    _isChecking = false;

    if (isVerified && mounted) {
      _checkTimer?.cancel();
      // Restore cloud data, seed demo only if account is empty
      await ref
          .read(transactionsNotifierProvider.notifier)
          .syncAndSeedIfEmpty();
      ref.invalidate(categoryBudgetsProvider);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    }
  }

  Future<void> _resendEmail() async {
    await ref.read(authNotifierProvider.notifier).resendVerification();
    _startResendCountdown();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification email resent. Check your inbox.'),
          backgroundColor: AppConstants.accentColor,
        ),
      );
    }
  }

  Future<void> _cancelAndGoBack() async {
    // Sign out the unverified account so they don't get stuck
    await ref.read(authNotifierProvider.notifier).signOut();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppConstants.spacingXXL),

              // Icon
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppConstants.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mark_email_unread_outlined,
                    size: 52,
                    color: AppConstants.primaryColor,
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingXL),

              const Text(
                'Verify your email',
                style: TextStyle(
                  fontSize: AppConstants.fontSizeXXL,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textPrimaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.spacingM),

              Text(
                'We sent a verification link to',
                style: TextStyle(
                  fontSize: AppConstants.fontSizeM,
                  color: AppConstants.textSecondaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.spacingS),
              Text(
                widget.email,
                style: const TextStyle(
                  fontSize: AppConstants.fontSizeM,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.primaryColor,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppConstants.spacingL),

              // Instructions
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingM),
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                  border: Border.all(
                    color: AppConstants.primaryColor.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Step(number: '1', text: 'Open your email inbox'),
                    const SizedBox(height: AppConstants.spacingS),
                    _Step(
                        number: '2',
                        text: 'Click the verification link from Chillara'),
                    const SizedBox(height: AppConstants.spacingS),
                    _Step(
                        number: '3',
                        text: 'Come back here — you\'ll be logged in automatically'),
                  ],
                ),
              ),

              const SizedBox(height: AppConstants.spacingXL),

              // Auto-checking indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppConstants.textSecondaryColor,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingS),
                  Text(
                    'Checking automatically...',
                    style: TextStyle(
                      fontSize: AppConstants.fontSizeS,
                      color: AppConstants.textSecondaryColor,
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // Resend button
              OutlinedButton(
                onPressed: _canResend ? _resendEmail : null,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      vertical: AppConstants.spacingM),
                  side: const BorderSide(color: AppConstants.primaryColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppConstants.radiusM),
                  ),
                ),
                child: Text(
                  _canResend
                      ? 'Resend Verification Email'
                      : 'Resend in ${_resendCountdown}s',
                  style: TextStyle(
                    color: _canResend
                        ? AppConstants.primaryColor
                        : AppConstants.textSecondaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingM),

              TextButton(
                onPressed: _cancelAndGoBack,
                child: Text(
                  'Use a different email',
                  style: TextStyle(color: AppConstants.textSecondaryColor),
                ),
              ),
              const SizedBox(height: AppConstants.spacingM),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String number;
  final String text;

  const _Step({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: AppConstants.primaryColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: AppConstants.fontSizeXS,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppConstants.spacingS),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: AppConstants.fontSizeS,
              color: AppConstants.textPrimaryColor,
            ),
          ),
        ),
      ],
    );
  }
}
