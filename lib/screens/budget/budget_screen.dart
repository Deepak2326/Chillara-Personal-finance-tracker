import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/category.dart';
import '../../models/budget.dart';
import '../../providers/budget_provider.dart';
import '../../providers/transactions_provider.dart';
import '../../utils/constants.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final budgetStatus = ref.watch(budgetStatusProvider);
    final categoryBudgets = ref.watch(categoryBudgetsProvider);
    final byCategory = ref.watch(expensesByCategoryProvider);
    final totalExpenses = ref.watch(monthlyExpensesProvider);

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.surface,
        title: const Text('Budget'),
        actions: [
          IconButton(
            onPressed: () => _showCategoryPicker(context, ref),
            icon: const Icon(Icons.category_outlined),
            tooltip: 'Add category budget',
          ),
          if (budgetStatus != null)
            TextButton(
              onPressed: () => _showSetBudgetSheet(context, ref,
                  current: budgetStatus.budget.limitAmount),
              child: const Text('Edit'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        children: [
          // ── Month ─────────────────────────────────────────
          Center(
            child: Text(
              DateFormat('MMMM yyyy').format(month),
              style: const TextStyle(
                fontSize: AppConstants.fontSizeM,
                fontWeight: FontWeight.w600,
                color: AppConstants.textSecondaryColor,
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),

          // ── No budget set ─────────────────────────────────
          if (budgetStatus == null) ...[
            Center(
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppConstants.primaryColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 48,
                      color: AppConstants.primaryColor,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingL),
                  const Text(
                    'No budget set',
                    style: TextStyle(
                      fontSize: AppConstants.fontSizeXL,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingS),
                  const Text(
                    'Set a monthly spending limit to\ntrack your budget progress.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppConstants.fontSizeM,
                      color: AppConstants.textSecondaryColor,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingXL),
                  ElevatedButton.icon(
                    onPressed: () =>
                        _showSetBudgetSheet(context, ref),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingXL,
                        vertical: AppConstants.spacingM,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusM),
                      ),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text(
                      'Set Monthly Budget',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: AppConstants.fontSizeM,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // ── Budget set ────────────────────────────────────
          if (budgetStatus != null) ...[
            // Big donut-style progress
            _BudgetRing(budgetStatus: budgetStatus),
            const SizedBox(height: AppConstants.spacingL),

            // Stats row
            Row(
              children: [
                Expanded(
                  child: _StatBox(
                    label: 'Budget',
                    value:
                        '₹${_fmt(budgetStatus.budget.limitAmount)}',
                    color: AppConstants.primaryColor,
                    icon: Icons.flag_outlined,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: _StatBox(
                    label: 'Spent',
                    value: '₹${_fmt(budgetStatus.spent)}',
                    color: AppConstants.errorColor,
                    icon: Icons.arrow_upward,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: _StatBox(
                    label: budgetStatus.isOver ? 'Over by' : 'Left',
                    value: '₹${_fmt(budgetStatus.remaining.abs())}',
                    color: budgetStatus.isOver
                        ? AppConstants.errorColor
                        : AppConstants.accentColor,
                    icon: budgetStatus.isOver
                        ? Icons.warning_amber_outlined
                        : Icons.savings_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingL),

            // Status message
            if (budgetStatus.isOver)
              _AlertBanner(
                message:
                    'You\'ve exceeded your monthly budget by ₹${budgetStatus.remaining.abs().toStringAsFixed(0)}',
                color: AppConstants.errorColor,
                icon: Icons.warning_amber_rounded,
              )
            else if (budgetStatus.isDanger)
              _AlertBanner(
                message:
                    'You\'ve used ${(budgetStatus.utilization * 100).toStringAsFixed(0)}% of your budget',
                color: AppConstants.warningColor,
                icon: Icons.info_outline,
              )
            else if (budgetStatus.isWarning)
              _AlertBanner(
                message:
                    'Over 70% of your budget used. Slow down on spending.',
                color: AppConstants.warningColor,
                icon: Icons.info_outline,
              ),

            const SizedBox(height: AppConstants.spacingL),

            // Category breakdown
            if (byCategory.isNotEmpty) ...[
              const Text(
                'Where your money went',
                style: TextStyle(
                  fontSize: AppConstants.fontSizeL,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textPrimaryColor,
                ),
              ),
              const SizedBox(height: AppConstants.spacingM),
              ...(byCategory.entries.toList()
                    ..sort((a, b) => b.value.compareTo(a.value)))
                  .map((e) => _CategorySpendRow(
                        categoryId: e.key,
                        amount: e.value,
                        budgetLimit: budgetStatus.budget.limitAmount,
                        totalExpenses: totalExpenses,
                      )),
            ],
          ],

          const SizedBox(height: AppConstants.spacingL),
          Row(
            children: [
              const Expanded(
                child: Text('Category budgets',
                    style: TextStyle(
                        fontSize: AppConstants.fontSizeL,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textPrimaryColor)),
              ),
              TextButton.icon(
                onPressed: () => _showCategoryPicker(context, ref),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
          if (categoryBudgets.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: AppConstants.spacingS),
              child: Text('Set limits for the categories you want to control.',
                  style: TextStyle(color: AppConstants.textSecondaryColor)),
            )
          else
            ...categoryBudgets.map((budget) => _CategoryBudgetRow(
                  budget: budget,
                  spent: byCategory[budget.categoryId] ?? 0,
                  onTap: () => _showCategoryBudgetSheet(context, ref,
                      DefaultCategories.findById(budget.categoryId!), budget),
                )),

          const SizedBox(height: AppConstants.spacingXXL),
        ],
      ),
    );
  }

  void _showSetBudgetSheet(BuildContext context, WidgetRef ref,
      {double? current}) {
    final controller = TextEditingController(
      text: current != null ? current.toStringAsFixed(0) : '',
    );
    final month = ref.read(selectedMonthProvider);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstants.radiusXXL)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: AppConstants.spacingL,
          right: AppConstants.spacingL,
          top: AppConstants.spacingL,
          bottom: MediaQuery.of(ctx).viewInsets.bottom +
              AppConstants.spacingL,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: AppConstants.spacingL),
            Text(
              current != null
                  ? 'Edit Monthly Budget'
                  : 'Set Monthly Budget',
              style: const TextStyle(
                fontSize: AppConstants.fontSizeXL,
                fontWeight: FontWeight.bold,
                color: AppConstants.textPrimaryColor,
              ),
            ),
            Text(
              DateFormat('MMMM yyyy').format(month),
              style: const TextStyle(
                  color: AppConstants.textSecondaryColor),
            ),
            const SizedBox(height: AppConstants.spacingL),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly
              ],
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppConstants.primaryColor,
              ),
              decoration: InputDecoration(
                prefixText: '₹  ',
                prefixStyle: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.primaryColor,
                ),
                hintText: '0',
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusM),
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacingL),
            ElevatedButton(
              onPressed: () {
                final val = double.tryParse(controller.text);
                if (val != null && val > 0) {
                  ref.read(budgetNotifierProvider.notifier).setBudget(
                        val,
                        month.month,
                        month.year,
                      );
                  Navigator.pop(ctx);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    vertical: AppConstants.spacingM),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusM),
                ),
              ),
              child: const Text('Save Budget',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: AppConstants.fontSizeM)),
            ),
            if (current != null) ...[
              const SizedBox(height: AppConstants.spacingS),
              TextButton(
                onPressed: () {
                  ref
                      .read(budgetNotifierProvider.notifier)
                      .clearBudget(month.month, month.year);
                  Navigator.pop(ctx);
                },
                child: const Text('Remove Budget',
                    style:
                        TextStyle(color: AppConstants.errorColor)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showCategoryPicker(BuildContext context, WidgetRef ref) {
    final budgets = ref.read(categoryBudgetsProvider);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.radiusXXL))),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Choose a category',
                style: TextStyle(fontWeight: FontWeight.bold))),
            ...DefaultCategories.expenses.map((category) {
              final existing = budgets.where((b) => b.categoryId == category.id);
              return ListTile(
                leading: Icon(category.icon, color: category.color),
                title: Text(category.name),
                trailing: existing.isNotEmpty ? const Icon(Icons.edit_outlined) : null,
                onTap: () {
                  Navigator.pop(ctx);
                  _showCategoryBudgetSheet(context, ref, category,
                      existing.isEmpty ? null : existing.first);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showCategoryBudgetSheet(
      BuildContext context, WidgetRef ref, Category? category, Budget? current) {
    if (category == null) return;
    final controller = TextEditingController(
        text: current?.limitAmount.toStringAsFixed(0) ?? '');
    final month = ref.read(selectedMonthProvider);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.radiusXXL))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: AppConstants.spacingL, right: AppConstants.spacingL,
            top: AppConstants.spacingL,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + AppConstants.spacingL),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${current == null ? 'Set' : 'Edit'} ${category.name} budget',
                style: const TextStyle(fontSize: AppConstants.fontSizeXL, fontWeight: FontWeight.bold)),
            const SizedBox(height: AppConstants.spacingS),
            Text(DateFormat('MMMM yyyy').format(month),
                style: const TextStyle(color: AppConstants.textSecondaryColor)),
            const SizedBox(height: AppConstants.spacingL),
            TextField(controller: controller, autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(prefixText: '₹  ', hintText: '0', border: OutlineInputBorder())),
            const SizedBox(height: AppConstants.spacingL),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(controller.text);
                if (amount == null || amount <= 0) return;
                ref.read(categoryBudgetsProvider.notifier).setCategoryBudget(
                    category.id, amount, month.month, month.year);
                Navigator.pop(ctx);
              },
              child: const Text('Save Budget'),
            ),
            if (current != null)
              TextButton(
                onPressed: () {
                  ref.read(categoryBudgetsProvider.notifier).clearCategoryBudget(
                      category.id, month.month, month.year);
                  Navigator.pop(ctx);
                },
                child: const Text('Remove Budget', style: TextStyle(color: AppConstants.errorColor)),
              ),
          ],
        ),
      ),
    );
  }

  String _fmt(double v) {
    if (v.abs() >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(0);
  }
}

// ── Budget ring ───────────────────────────────────────────────
class _BudgetRing extends StatelessWidget {
  final BudgetStatus budgetStatus;

  const _BudgetRing({required this.budgetStatus});

  @override
  Widget build(BuildContext context) {
    final pct = budgetStatus.utilization.clamp(0.0, 1.0);
    final color = budgetStatus.isOver
        ? AppConstants.errorColor
        : budgetStatus.isDanger
            ? AppConstants.warningColor
            : AppConstants.primaryColor;

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusXL),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10)
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 140,
                height: 140,
                child: CircularProgressIndicator(
                  value: pct,
                  strokeWidth: 14,
                  backgroundColor: color.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(pct * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    budgetStatus.isOver ? 'Over!' : 'used',
                    style: const TextStyle(
                      fontSize: AppConstants.fontSizeS,
                      color: AppConstants.textSecondaryColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label, value;
  final Color color;
  final IconData icon;

  const _StatBox({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingS),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: AppConstants.fontSizeS,
                  color: color)),
          Text(label,
              style: const TextStyle(
                  fontSize: AppConstants.fontSizeXS,
                  color: AppConstants.textSecondaryColor)),
        ],
      ),
    );
  }
}

class _AlertBanner extends StatelessWidget {
  final String message;
  final Color color;
  final IconData icon;

  const _AlertBanner({
    required this.message,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: AppConstants.spacingS),
          Expanded(
            child: Text(message,
                style: TextStyle(
                    color: color,
                    fontSize: AppConstants.fontSizeS,
                    fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}

class _CategorySpendRow extends StatelessWidget {
  final String categoryId;
  final double amount, budgetLimit, totalExpenses;

  const _CategorySpendRow({
    required this.categoryId,
    required this.amount,
    required this.budgetLimit,
    required this.totalExpenses,
  });

  @override
  Widget build(BuildContext context) {
    final cat = DefaultCategories.findById(categoryId);
    final pctOfBudget = budgetLimit == 0 ? 0.0 : amount / budgetLimit;
    final pctOfSpend =
        totalExpenses == 0 ? 0.0 : amount / totalExpenses;

    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingS),
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: (cat?.color ?? Colors.grey).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppConstants.radiusS),
            ),
            child: Icon(cat?.icon ?? Icons.money_off,
                size: 18, color: cat?.color ?? Colors.grey),
          ),
          const SizedBox(width: AppConstants.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(cat?.name ?? categoryId,
                        style: const TextStyle(
                            fontSize: AppConstants.fontSizeS,
                            fontWeight: FontWeight.w600,
                            color: AppConstants.textPrimaryColor)),
                    Text(
                      '₹${amount.toStringAsFixed(0)}  •  ${(pctOfSpend * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                          fontSize: AppConstants.fontSizeXS,
                          color: AppConstants.textSecondaryColor),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pctOfBudget.clamp(0.0, 1.0),
                    backgroundColor: (cat?.color ?? Colors.grey)
                        .withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(
                        cat?.color ?? Colors.grey),
                    minHeight: 5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBudgetRow extends StatelessWidget {
  final Budget budget;
  final double spent;
  final VoidCallback onTap;

  const _CategoryBudgetRow({
    required this.budget,
    required this.spent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final category = DefaultCategories.findById(budget.categoryId!);
    final utilization = spent / budget.limitAmount;
    final isOver = utilization > 1;
    final color = isOver ? AppConstants.errorColor : category?.color ?? Colors.grey;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.radiusM),
      child: Container(
        margin: const EdgeInsets.only(top: AppConstants.spacingS),
        padding: const EdgeInsets.all(AppConstants.spacingM),
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        child: Column(
          children: [
            Row(children: [
              Icon(category?.icon ?? Icons.category_outlined, color: color),
              const SizedBox(width: AppConstants.spacingM),
              Expanded(child: Text(category?.name ?? budget.categoryId!,
                  style: TextStyle(fontWeight: FontWeight.w600, color: context.textPrimary))),
              Text('₹${spent.toStringAsFixed(0)} / ₹${budget.limitAmount.toStringAsFixed(0)}',
                  style: TextStyle(fontSize: AppConstants.fontSizeS, color: isOver ? color : context.textSecondary)),
              const SizedBox(width: AppConstants.spacingS),
              Icon(Icons.edit_outlined, size: 18, color: context.textSecondary),
            ]),
            const SizedBox(height: AppConstants.spacingS),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: utilization.clamp(0.0, 1.0),
                minHeight: 7,
                backgroundColor: color.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            if (isOver)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Align(alignment: Alignment.centerLeft,
                  child: Text('Over by ₹${(spent - budget.limitAmount).toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: AppConstants.fontSizeXS, color: AppConstants.errorColor))),
              ),
          ],
        ),
      ),
    );
  }
}
