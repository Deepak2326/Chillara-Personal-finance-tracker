// statistics_screen.dart — Charts and spending analytics.
// Full implementation in Phase 2. Scaffold for now.

import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bar_chart_rounded, size: 64, color: AppColors.grey300),
            const SizedBox(height: 16),
            Text(
              'Statistics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.grey500,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Charts and insights will appear here\nonce you add transactions.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
