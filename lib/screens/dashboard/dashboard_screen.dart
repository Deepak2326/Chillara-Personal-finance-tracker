import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/budget.dart';
import '../../models/category.dart';
import '../../models/transaction.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/transactions_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/transaction_tile.dart';
import '../transactions/add_transaction_screen.dart';

class DashboardScreen extends ConsumerWidget {
  /// Called when user taps "See all" — switches MainShell to Transactions tab
  final VoidCallback? onSeeAll;

  const DashboardScreen({super.key, this.onSeeAll});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final month = ref.watch(selectedMonthProvider);
    final income = ref.watch(monthlyIncomeProvider);
    final expenses = ref.watch(monthlyExpensesProvider);
    final balance = ref.watch(monthlyBalanceProvider);
    final recentTxns =
        ref.watch(monthlyTransactionsProvider).take(5).toList();
    final budgetStatus = ref.watch(budgetStatusProvider);
    final savingsRate = ref.watch(savingsRateProvider);

    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ──────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppConstants.spacingL,
                    AppConstants.spacingL,
                    AppConstants.spacingL,
                    0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _greeting(),
                            style: TextStyle(
                              fontSize: AppConstants.fontSizeS,
                              color: context.textSecondary,
                            ),
                          ),
                          Text(
                            user?.displayName?.split(' ').first ??
                                'there',
                            style: TextStyle(
                              fontSize: AppConstants.fontSizeXXL,
                              fontWeight: FontWeight.bold,
                              color: context.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CircleAvatar(
                      backgroundColor:
                          AppConstants.primaryColor.withValues(alpha: 0.15),
                      radius: 22,
                      child: Text(
                        _initials(user?.displayName),
                        style: const TextStyle(
                          color: AppConstants.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: AppConstants.fontSizeM,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Month selector ───────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingL,
                    vertical: AppConstants.spacingM),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () {
                        final prev =
                            DateTime(month.year, month.month - 1);
                        ref
                            .read(selectedMonthProvider.notifier)
                            .state = prev;
                      },
                      color: context.textSecondary,
                    ),
                    Text(
                      DateFormat('MMMM yyyy').format(month),
                      style: TextStyle(
                        fontSize: AppConstants.fontSizeM,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: month.year == DateTime.now().year &&
                              month.month == DateTime.now().month
                          ? null
                          : () {
                              final next =
                                  DateTime(month.year, month.month + 1);
                              ref
                                  .read(selectedMonthProvider.notifier)
                                  .state = next;
                            },
                      color: context.textSecondary,
                    ),
                  ],
                ),
              ),
            ),

            // ── Balance card ─────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingL),
                child: _BalanceCard(
                  balance: balance,
                  income: income,
                  expenses: expenses,
                  savingsRate: savingsRate,
                ),
              ),
            ),

            // ── Budget bar ───────────────────────────────
            if (budgetStatus != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppConstants.spacingL,
                      AppConstants.spacingM,
                      AppConstants.spacingL,
                      0),
                  child: _BudgetBar(budgetStatus: budgetStatus),
                ),
              ),

            // ── Quick actions ────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppConstants.spacingL,
                    AppConstants.spacingM,
                    AppConstants.spacingL,
                    0),
                child: Row(
                  children: [
                    Expanded(
                      child: _QuickAction(
                        label: 'Add Expense',
                        icon: Icons.remove_circle_outline,
                        color: AppConstants.errorColor,
                        // Task #5: opens on Expense tab (default, index 0)
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddTransactionScreen(
                              initialType: TransactionType.expense,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppConstants.spacingM),
                    Expanded(
                      child: _QuickAction(
                        label: 'Add Income',
                        icon: Icons.add_circle_outline,
                        color: AppConstants.accentColor,
                        // Task #5: opens on Income tab (index 1)
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddTransactionScreen(
                              initialType: TransactionType.income,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Recent transactions ──────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppConstants.spacingL,
                    AppConstants.spacingL,
                    AppConstants.spacingL,
                    AppConstants.spacingS),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent',
                      style: TextStyle(
                        fontSize: AppConstants.fontSizeL,
                        fontWeight: FontWeight.bold,
                        color: context.textPrimary,
                      ),
                    ),
                    // Task #4: "See all" now navigates to Transactions tab
                    TextButton(
                      onPressed: onSeeAll,
                      child: const Text('See all'),
                    ),
                  ],
                ),
              ),
            ),

            recentTxns.isEmpty
                ? SliverToBoxAdapter(
                    child: Padding(
                      padding:
                          const EdgeInsets.all(AppConstants.spacingXL),
                      child: Column(
                        children: [
                          Icon(Icons.receipt_long_outlined,
                              size: 60, color: Colors.grey[400]),
                          const SizedBox(height: AppConstants.spacingM),
                          Text(
                            'No transactions this month',
                            style: TextStyle(
                                color: context.textSecondary),
                          ),
                          const SizedBox(height: AppConstants.spacingS),
                          Text(
                            'Tap + to add your first transaction',
                            style: TextStyle(
                                fontSize: AppConstants.fontSizeS,
                                color: context.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingL),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, index) {
                          final t = recentTxns[index];
                          return TransactionTile(
                            transaction: t,
                            onDelete: () => ref
                                .read(transactionsNotifierProvider
                                    .notifier)
                                .delete(t.id),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddTransactionScreen(existing: t),
                              ),
                            ),
                          );
                        },
                        childCount: recentTxns.length,
                      ),
                    ),
                  ),

            const SliverToBoxAdapter(
                child: SizedBox(height: AppConstants.spacingXXL)),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => const AddTransactionScreen()),
        ),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning,';
    if (h < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  String _initials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}

// ── Balance card ──────────────────────────────────────────────
class _BalanceCard extends StatelessWidget {
  final double balance, income, expenses, savingsRate;

  const _BalanceCard({
    required this.balance,
    required this.income,
    required this.expenses,
    required this.savingsRate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppConstants.primaryColor, AppConstants.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusXL),
        boxShadow: [
          BoxShadow(
            color: AppConstants.primaryColor.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text('Monthly Balance',
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: AppConstants.fontSizeS)),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            '₹${_fmt(balance)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            'Savings rate: ${savingsRate.toStringAsFixed(1)}%',
            style: const TextStyle(
                color: Colors.white60,
                fontSize: AppConstants.fontSizeXS),
          ),
          const SizedBox(height: AppConstants.spacingL),
          Row(
            children: [
              Expanded(
                child: _StatCol(
                  label: 'Income',
                  value: '₹${_fmt(income)}',
                  icon: Icons.arrow_downward,
                  color: const Color(0xFF6EE7B7),
                ),
              ),
              Container(
                  width: 1,
                  height: 40,
                  color: Colors.white.withValues(alpha: 0.2)),
              Expanded(
                child: _StatCol(
                  label: 'Expenses',
                  value: '₹${_fmt(expenses)}',
                  icon: Icons.arrow_upward,
                  color: const Color(0xFFFCA5A5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _fmt(double v) {
    if (v.abs() >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(0);
  }
}

class _StatCol extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;

  const _StatCol(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    color: color, fontSize: AppConstants.fontSizeXS)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: AppConstants.fontSizeL,
                fontWeight: FontWeight.bold)),
      ],
    );
  }
}

// ── Budget bar ────────────────────────────────────────────────
class _BudgetBar extends StatelessWidget {
  final BudgetStatus budgetStatus;

  const _BudgetBar({required this.budgetStatus});

  @override
  Widget build(BuildContext context) {
    final pct = (budgetStatus.utilization * 100).clamp(0, 100);
    final color = budgetStatus.isOver
        ? AppConstants.errorColor
        : budgetStatus.isDanger
            ? AppConstants.warningColor
            : AppConstants.accentColor;

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        boxShadow: [
          BoxShadow(
              color: context.cardShadow, blurRadius: 6)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Monthly Budget',
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: AppConstants.fontSizeS,
                      color: context.textPrimary)),
              Text(
                budgetStatus.isOver
                    ? 'Over budget!'
                    : '₹${budgetStatus.remaining.toStringAsFixed(0)} left',
                style: TextStyle(
                    fontSize: AppConstants.fontSizeS,
                    color: color,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingS),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: budgetStatus.utilization.clamp(0.0, 1.0),
              backgroundColor: color.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '₹${budgetStatus.spent.toStringAsFixed(0)} of '
            '₹${budgetStatus.budget.limitAmount.toStringAsFixed(0)} '
            '(${pct.toStringAsFixed(0)}%)',
            style: TextStyle(
                fontSize: AppConstants.fontSizeXS,
                color: context.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── Quick action button ───────────────────────────────────────
class _QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: AppConstants.spacingM,
            horizontal: AppConstants.spacingS),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: AppConstants.spacingS),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: AppConstants.fontSizeS,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
