// dashboard_screen.dart — The home screen of Chillara.
//
// This is what users see first after logging in. It shows:
//   - Current balance (income - expenses)
//   - Quick income/expense summary cards
//   - Recent transactions list
//
// Full implementation with real data comes in Phase 1.
// This version shows placeholder UI so we can see the layout and design.

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──────────────────────────────────────────────────────
          SliverAppBar(
            floating: true,
            titleSpacing: 20,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good morning 👋',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
                Text('Deepak', style: theme.textTheme.titleLarge),
              ],
            ),
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none_rounded),
              ),
              const SizedBox(width: 8),
            ],
          ),

          // ── Content ──────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Balance Card
                _BalanceCard(isDark: isDark),
                const SizedBox(height: 20),

                // Income / Expense summary row
                _SummaryRow(),
                const SizedBox(height: 28),

                // Recent transactions header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Recent Transactions',
                        style: theme.textTheme.titleLarge),
                    TextButton(
                      onPressed: () {},
                      child: const Text('See all'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Placeholder transaction items
                ..._placeholderTransactions.map(
                  (t) => _TransactionItem(data: t),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Balance Card ─────────────────────────────────────────────────────────────

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF003D30), const Color(0xFF00A87E)]
              : [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Balance',
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '₹0.00',
            style: AppTextStyles.displayMedium.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            'August 2026',
            style: AppTextStyles.bodySmall.copyWith(
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Summary Row (Income / Expense) ──────────────────────────────────────────

class _SummaryRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        const Expanded(
          child: const _SummaryCard(
            label: 'Income',
            amount: '₹0.00',
            icon: Icons.arrow_downward_rounded,
            color: AppColors.income,
          ),
        ),
        SizedBox(width: 12),
        const Expanded(
          child: const _SummaryCard(
            label: 'Expenses',
            amount: '₹0.00',
            icon: Icons.arrow_upward_rounded,
            color: AppColors.expense,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.icon,
    required this.color,
  });

  final String label;
  final String amount;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 16),
                ),
                const SizedBox(width: 8),
                Text(label, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 10),
            Text(amount, style: AppTextStyles.amount.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

// ─── Transaction Item ─────────────────────────────────────────────────────────

class _TransactionItem extends StatelessWidget {
  const _TransactionItem({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final isExpense = data['type'] == 'expense';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: (data['color'] as Color).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(data['icon'] as IconData, color: data['color'] as Color, size: 22),
          ),
          title: Text(
            data['title'] as String,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          subtitle: Text(
            data['category'] as String,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isExpense ? '-' : '+'}${data['amount']}',
                style: AppTextStyles.amountSmall.copyWith(
                  color: isExpense ? AppColors.expense : AppColors.income,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                data['date'] as String,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Placeholder Data (replaced with real data in Phase 1) ───────────────────

final _placeholderTransactions = [
  {
    'title': 'Zomato',
    'category': 'Food & Dining',
    'amount': '₹450',
    'type': 'expense',
    'date': 'Today',
    'icon': Icons.restaurant_rounded,
    'color': AppColors.categoryFood,
  },
  {
    'title': 'Salary',
    'category': 'Income',
    'amount': '₹60,000',
    'type': 'income',
    'date': 'Yesterday',
    'icon': Icons.work_rounded,
    'color': AppColors.income,
  },
  {
    'title': 'Uber',
    'category': 'Transport',
    'amount': '₹320',
    'type': 'expense',
    'date': 'Yesterday',
    'icon': Icons.directions_car_rounded,
    'color': AppColors.categoryTransport,
  },
  {
    'title': 'Electricity Bill',
    'category': 'Bills & Utilities',
    'amount': '₹1,200',
    'type': 'expense',
    'date': 'Aug 26',
    'icon': Icons.electric_bolt_rounded,
    'color': AppColors.categoryBills,
  },
];
