// add_transaction_screen.dart — The form to add a new transaction.
//
// This is one of the most important screens. It lets users record:
//   - Type: expense, income, transfer, refund
//   - Amount
//   - Category
//   - Merchant / description
//   - Date
//   - Payment method
//
// Full implementation with form validation and save logic in Phase 1.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  // Which transaction type is selected
  String _selectedType = 'expense';

  // The four transaction types
  final _types = [
    {'key': 'expense', 'label': 'Expense', 'color': AppColors.expense},
    {'key': 'income', 'label': 'Income', 'color': AppColors.income},
    {'key': 'transfer', 'label': 'Transfer', 'color': AppColors.transfer},
    {'key': 'refund', 'label': 'Refund', 'color': AppColors.refund},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor = _types.firstWhere(
      (t) => t['key'] == _selectedType,
    )['color'] as Color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Transaction'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // TODO (Phase 1): validate and save
              context.pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Transaction Type Selector ────────────────────────────────
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _types.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final type = _types[i];
                  final isSelected = _selectedType == type['key'];
                  return ChoiceChip(
                    label: Text(type['label'] as String),
                    selected: isSelected,
                    selectedColor: (type['color'] as Color).withValues(alpha: 0.15),
                    labelStyle: TextStyle(
                      color: isSelected ? type['color'] as Color : AppColors.grey500,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                    onSelected: (_) =>
                        setState(() => _selectedType = type['key'] as String),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),

            // ── Amount ───────────────────────────────────────────────────
            Text('Amount', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: AppTextStyles.amountLarge.copyWith(color: activeColor),
              decoration: InputDecoration(
                prefixText: '₹  ',
                prefixStyle: AppTextStyles.amountLarge.copyWith(
                  color: AppColors.grey400,
                ),
                hintText: '0.00',
              ),
            ),
            const SizedBox(height: 24),

            // ── Category ─────────────────────────────────────────────────
            Text('Category', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              readOnly: true,
              decoration: const InputDecoration(
                hintText: 'Select category',
                suffixIcon: Icon(Icons.chevron_right_rounded),
              ),
              onTap: () {
                // TODO (Phase 1): open category picker bottom sheet
              },
            ),
            const SizedBox(height: 24),

            // ── Merchant ─────────────────────────────────────────────────
            Text('Merchant / Description', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              decoration: const InputDecoration(
                hintText: 'e.g. Zomato, Salary, Electricity bill',
              ),
            ),
            const SizedBox(height: 24),

            // ── Date ─────────────────────────────────────────────────────
            Text('Date', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              readOnly: true,
              decoration: const InputDecoration(
                hintText: 'Today',
                suffixIcon: Icon(Icons.calendar_today_outlined),
              ),
              onTap: () {
                // TODO (Phase 1): open date picker
              },
            ),
            const SizedBox(height: 24),

            // ── Payment Method ────────────────────────────────────────────
            Text('Payment Method', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              readOnly: true,
              decoration: const InputDecoration(
                hintText: 'Select payment method',
                suffixIcon: Icon(Icons.chevron_right_rounded),
              ),
              onTap: () {
                // TODO (Phase 1): open method picker
              },
            ),
            const SizedBox(height: 24),

            // ── Notes ─────────────────────────────────────────────────────
            Text('Notes (optional)', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Any additional notes...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 40),

            // Save button
            ElevatedButton(
              onPressed: () {
                // TODO (Phase 1): validate and save
                context.pop();
              },
              child: const Text('Save Transaction'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
