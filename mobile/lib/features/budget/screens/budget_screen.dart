// budget_screen.dart — Monthly budget tracking.
// Full implementation in Phase 1/2. Scaffold for now.

import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Budget')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.savings_outlined, size: 64, color: AppColors.grey300),
            const SizedBox(height: 16),
            Text(
              'Budget',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.grey500,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Set a monthly budget to track\nyour spending limits.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: ElevatedButton(
                onPressed: () {},
                child: const Text('Set Monthly Budget'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
