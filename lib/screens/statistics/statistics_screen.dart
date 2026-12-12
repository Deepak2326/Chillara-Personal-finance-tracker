import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/category.dart';
import '../../providers/budget_provider.dart';
import '../../providers/transactions_provider.dart';
import '../../utils/constants.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final income = ref.watch(monthlyIncomeProvider);
    final expenses = ref.watch(monthlyExpensesProvider);
    final balance = ref.watch(monthlyBalanceProvider);
    final byCategory = ref.watch(expensesByCategoryProvider);
    final savingsRate = ref.watch(savingsRateProvider);
    final weekly = ref.watch(weeklySpendingProvider);

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.surface,
        title: Text(DateFormat('MMMM yyyy').format(month),
            style: TextStyle(color: context.textPrimary)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        children: [
          // ── Summary cards ──────────────────────────────
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  label: 'Income',
                  value: income,
                  color: AppConstants.accentColor,
                  icon: Icons.arrow_downward,
                ),
              ),
              const SizedBox(width: AppConstants.spacingM),
              Expanded(
                child: _SummaryCard(
                  label: 'Expenses',
                  value: expenses,
                  color: AppConstants.errorColor,
                  icon: Icons.arrow_upward,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingM),
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  label: 'Balance',
                  value: balance,
                  color: AppConstants.primaryColor,
                  icon: Icons.account_balance_wallet_outlined,
                ),
              ),
              const SizedBox(width: AppConstants.spacingM),
              Expanded(
                child: _SummaryCard(
                  label: 'Savings Rate',
                  value: savingsRate,
                  color: AppConstants.secondaryColor,
                  icon: Icons.savings_outlined,
                  isSavings: true,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacingL),

          // ── Income vs Expense bar ──────────────────────
          _SectionHeader(title: 'Income vs Expenses'),
          const SizedBox(height: AppConstants.spacingM),
          _IncomeExpenseBar(income: income, expenses: expenses),

          const SizedBox(height: AppConstants.spacingL),

          // ── Weekly spending ────────────────────────────
          _SectionHeader(title: 'Daily Spending (Last 7 Days)'),
          const SizedBox(height: AppConstants.spacingM),
          _WeeklyChart(data: weekly),

          const SizedBox(height: AppConstants.spacingL),

          // ── Category breakdown ─────────────────────────
          if (byCategory.isNotEmpty) ...[
            _SectionHeader(
              title: 'Spending by Category',
              subtitle: '₹${expenses.toStringAsFixed(0)} total',
            ),
            const SizedBox(height: AppConstants.spacingM),
            ...(byCategory.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value)))
                .take(8)
                .map((e) => _CategoryBar(
                      categoryId: e.key,
                      amount: e.value,
                      total: expenses,
                    )),
          ],

          const SizedBox(height: AppConstants.spacingXXL),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;

  const _SectionHeader({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(
              fontSize: AppConstants.fontSizeL,
              fontWeight: FontWeight.bold,
              color: AppConstants.textPrimaryColor,
            )),
        if (subtitle != null)
          Text(subtitle!,
              style: const TextStyle(
                fontSize: AppConstants.fontSizeS,
                color: AppConstants.textSecondaryColor,
              )),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final IconData icon;
  final bool isSavings;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.isSavings = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(label,
                  style: TextStyle(
                      fontSize: AppConstants.fontSizeXS,
                      color: AppConstants.textSecondaryColor)),
            ],
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            isSavings
                ? '${value.toStringAsFixed(1)}%'
                : '₹${_fmt(value)}',
            style: TextStyle(
              fontSize: AppConstants.fontSizeL,
              fontWeight: FontWeight.bold,
              color: color,
            ),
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

class _IncomeExpenseBar extends StatelessWidget {
  final double income, expenses;

  const _IncomeExpenseBar({required this.income, required this.expenses});

  @override
  Widget build(BuildContext context) {
    final total = income + expenses;
    final incomeRatio = total == 0 ? 0.5 : (income / total);

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04), blurRadius: 6)
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 20,
              child: Row(
                children: [
                  Expanded(
                    flex: (incomeRatio * 100).round(),
                    child: Container(color: AppConstants.accentColor),
                  ),
                  Expanded(
                    flex: ((1 - incomeRatio) * 100).round(),
                    child: Container(color: AppConstants.errorColor),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Legend(
                  color: AppConstants.accentColor,
                  label: 'Income',
                  value: '₹${income.toStringAsFixed(0)}'),
              _Legend(
                  color: AppConstants.errorColor,
                  label: 'Expenses',
                  value: '₹${expenses.toStringAsFixed(0)}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label, value;

  const _Legend(
      {required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 12,
            height: 12,
            decoration:
                BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: AppConstants.fontSizeXS,
                    color: AppConstants.textSecondaryColor)),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: AppConstants.fontSizeS,
                    color: AppConstants.textPrimaryColor)),
          ],
        ),
      ],
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  final Map<DateTime, double> data;

  const _WeeklyChart({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox.shrink();
    }
    final maxVal =
        data.values.fold<double>(0, (m, v) => v > m ? v : m);

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04), blurRadius: 6)
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.entries.map((e) {
          final ratio = maxVal == 0 ? 0.0 : e.value / maxVal;
          final isToday = e.key.day == DateTime.now().day &&
              e.key.month == DateTime.now().month;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (e.value > 0)
                    Text(
                      '${(e.value / 1000).toStringAsFixed(1)}k',
                      style: const TextStyle(
                          fontSize: 9,
                          color: AppConstants.textSecondaryColor),
                    ),
                  const SizedBox(height: 2),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    height: 80 * ratio + (e.value > 0 ? 4 : 2),
                    decoration: BoxDecoration(
                      color: isToday
                          ? AppConstants.primaryColor
                          : AppConstants.primaryColor
                              .withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('E').format(e.key),
                    style: TextStyle(
                      fontSize: AppConstants.fontSizeXS,
                      color: isToday
                          ? AppConstants.primaryColor
                          : AppConstants.textSecondaryColor,
                      fontWeight: isToday
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  final String categoryId;
  final double amount, total;

  const _CategoryBar({
    required this.categoryId,
    required this.amount,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final cat = DefaultCategories.findById(categoryId);
    final pct = total == 0 ? 0.0 : (amount / total);

    return Padding(
      padding:
          const EdgeInsets.only(bottom: AppConstants.spacingM),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: (cat?.color ?? Colors.grey)
                      .withValues(alpha: 0.15),
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusS),
                ),
                child: Icon(cat?.icon ?? Icons.money_off,
                    size: 16, color: cat?.color ?? Colors.grey),
              ),
              const SizedBox(width: AppConstants.spacingS),
              Expanded(
                child: Text(cat?.name ?? categoryId,
                    style: const TextStyle(
                        fontSize: AppConstants.fontSizeS,
                        color: AppConstants.textPrimaryColor,
                        fontWeight: FontWeight.w500)),
              ),
              Text('₹${amount.toStringAsFixed(0)}',
                  style: const TextStyle(
                      fontSize: AppConstants.fontSizeS,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textPrimaryColor)),
              const SizedBox(width: AppConstants.spacingS),
              Text('${(pct * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(
                      fontSize: AppConstants.fontSizeXS,
                      color: AppConstants.textSecondaryColor)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor:
                  (cat?.color ?? Colors.grey).withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                  cat?.color ?? Colors.grey),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}
