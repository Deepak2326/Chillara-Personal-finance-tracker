import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/category.dart';
import '../../models/transaction.dart';
import '../../providers/transactions_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() =>
      _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  TransactionType? _typeFilter;
  String? _categoryFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Transaction> _filtered(List<Transaction> all) {
    return all.where((t) {
      final q = _query.toLowerCase();
      final matchesQuery = q.isEmpty ||
          (t.merchant?.toLowerCase().contains(q) ?? false) ||
          (t.note?.toLowerCase().contains(q) ?? false) ||
          (DefaultCategories.findById(t.categoryId)
                  ?.name
                  .toLowerCase()
                  .contains(q) ??
              false);
      final matchesType =
          _typeFilter == null || t.type == _typeFilter;
      final matchesCategory =
          _categoryFilter == null || t.categoryId == _categoryFilter;
      return matchesQuery && matchesType && matchesCategory;
    }).toList();
  }

  Map<String, List<Transaction>> _groupByDate(List<Transaction> txns) {
    final map = <String, List<Transaction>>{};
    for (final t in txns) {
      final key = DateFormat('dd MMMM yyyy').format(t.date);
      map.putIfAbsent(key, () => []).add(t);
    }
    return map;
  }

  bool get _hasFilter =>
      _typeFilter != null || _categoryFilter != null;

  @override
  Widget build(BuildContext context) {
    final month = ref.watch(selectedMonthProvider);
    final all = ref.watch(monthlyTransactionsProvider);
    final filtered = _filtered(all);
    final grouped = _groupByDate(filtered);
    final dateKeys = grouped.keys.toList();

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.surface,
        title: Text('Transactions',
            style: TextStyle(color: context.textPrimary)),
        actions: [
          TextButton.icon(
            onPressed: _showFilterSheet,
            icon: Icon(
              Icons.filter_list,
              color: _hasFilter
                  ? AppConstants.primaryColor
                  : context.textSecondary,
              size: 20,
            ),
            label: Text(
              'Filter',
              style: TextStyle(
                color: _hasFilter
                    ? AppConstants.primaryColor
                    : context.textSecondary,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Month selector ───────────────────────────
          Container(
            color: context.surface,
            padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingL,
                vertical: AppConstants.spacingS),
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
                ),
                Text(
                  DateFormat('MMMM yyyy').format(month),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: AppConstants.fontSizeM,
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
                ),
              ],
            ),
          ),

          // ── Search bar ───────────────────────────────
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingM),
            child: TextField(
              controller: _searchController,
              onChanged: (v) =>
                  setState(() => _query = v.toLowerCase().trim()),
              decoration: InputDecoration(
                hintText: 'Search by merchant, note or category...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusL),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: context.surface,
              ),
            ),
          ),

          // ── Active filter chips ──────────────────────
          if (_hasFilter)
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingM),
              child: Row(
                children: [
                  if (_typeFilter != null)
                    Padding(
                      padding: const EdgeInsets.only(
                          right: AppConstants.spacingS),
                      child: Chip(
                        label: Text(_typeFilter!.name
                            .substring(0, 1)
                            .toUpperCase() +
                            _typeFilter!.name.substring(1)),
                        deleteIcon: const Icon(Icons.close, size: 16),
                        onDeleted: () =>
                            setState(() => _typeFilter = null),
                        backgroundColor: AppConstants.primaryColor
                            .withValues(alpha: 0.1),
                        labelStyle: const TextStyle(
                            color: AppConstants.primaryColor,
                            fontSize: AppConstants.fontSizeS),
                      ),
                    ),
                  if (_categoryFilter != null)
                    Chip(
                      label: Text(
                          DefaultCategories.findById(_categoryFilter!)
                                  ?.name ??
                              _categoryFilter!),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () =>
                          setState(() => _categoryFilter = null),
                      backgroundColor: AppConstants.primaryColor
                          .withValues(alpha: 0.1),
                      labelStyle: const TextStyle(
                          color: AppConstants.primaryColor,
                          fontSize: AppConstants.fontSizeS),
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => setState(() {
                      _typeFilter = null;
                      _categoryFilter = null;
                    }),
                    child: const Text('Clear all'),
                  ),
                ],
              ),
            ),

          // ── List ─────────────────────────────────────
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.receipt_long_outlined,
                            size: 64, color: Colors.grey[400]),
                        const SizedBox(height: AppConstants.spacingM),
                        Text(
                          _hasFilter || _query.isNotEmpty
                              ? 'No transactions match'
                              : 'No transactions this month',
                          style: TextStyle(
                              color: context.textSecondary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingM),
                    itemCount: dateKeys.length,
                    itemBuilder: (context, i) {
                      final key = dateKeys[i];
                      final dayTxns = grouped[key]!;
                      final dayExpenses = dayTxns
                          .where((t) => t.isExpense)
                          .fold<double>(0, (s, t) => s + t.amount);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: AppConstants.spacingS),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(key,
                                    style: TextStyle(
                                      fontSize: AppConstants.fontSizeS,
                                      fontWeight: FontWeight.w600,
                                      color: context.textSecondary,
                                    )),
                                if (dayExpenses > 0)
                                  Text(
                                    '−₹${dayExpenses.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: AppConstants.fontSizeS,
                                      color: AppConstants.errorColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          ...dayTxns.map((t) => TransactionTile(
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
                              )),
                          const SizedBox(height: AppConstants.spacingS),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => const AddTransactionScreen()),
        ),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Task #3: Filter sheet now includes BOTH type AND category filters
  void _showFilterSheet() {
    // Get categories that actually exist in current month's transactions
    final txns = ref.read(monthlyTransactionsProvider);
    final usedCategoryIds =
        txns.map((t) => t.categoryId).toSet().toList();
    final usedCategories = usedCategoryIds
        .map((id) => DefaultCategories.findById(id))
        .whereType<Category>()
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstants.radiusXXL)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.85,
          expand: false,
          builder: (ctx, scroll) => Padding(
            padding: const EdgeInsets.all(AppConstants.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingM),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Filter Transactions',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: AppConstants.fontSizeL)),
                    TextButton(
                      onPressed: () {
                        setSheet(() {});
                        setState(() {
                          _typeFilter = null;
                          _categoryFilter = null;
                        });
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingM),

                // Type filter
                const Text('Type',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: AppConstants.fontSizeS)),
                const SizedBox(height: AppConstants.spacingS),
                Wrap(
                  spacing: AppConstants.spacingS,
                  runSpacing: AppConstants.spacingS,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _typeFilter == null,
                      onSelected: (_) {
                        setSheet(() {});
                        setState(() => _typeFilter = null);
                      },
                      showCheckmark: false,
                    ),
                    ChoiceChip(
                      label: const Text('Expense'),
                      selected: _typeFilter == TransactionType.expense,
                      selectedColor: AppConstants.errorColor,
                      labelStyle: TextStyle(
                          color:
                              _typeFilter == TransactionType.expense
                                  ? Colors.white
                                  : null),
                      onSelected: (_) {
                        setSheet(() {});
                        setState(() =>
                            _typeFilter = TransactionType.expense);
                      },
                      showCheckmark: false,
                    ),
                    ChoiceChip(
                      label: const Text('Income'),
                      selected: _typeFilter == TransactionType.income,
                      selectedColor: AppConstants.accentColor,
                      labelStyle: TextStyle(
                          color:
                              _typeFilter == TransactionType.income
                                  ? Colors.white
                                  : null),
                      onSelected: (_) {
                        setSheet(() {});
                        setState(() =>
                            _typeFilter = TransactionType.income);
                      },
                      showCheckmark: false,
                    ),
                  ],
                ),

                const SizedBox(height: AppConstants.spacingL),

                // Task #3: Category filter
                const Text('Category',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: AppConstants.fontSizeS)),
                const SizedBox(height: AppConstants.spacingS),

                usedCategories.isEmpty
                    ? Text('No categories this month',
                        style: TextStyle(
                            color: context.textSecondary,
                            fontSize: AppConstants.fontSizeS))
                    : Expanded(
                        child: SingleChildScrollView(
                          controller: scroll,
                          child: Wrap(
                            spacing: AppConstants.spacingS,
                            runSpacing: AppConstants.spacingS,
                            children: [
                              // "All categories" chip
                              GestureDetector(
                                onTap: () {
                                  setSheet(() {});
                                  setState(
                                      () => _categoryFilter = null);
                                },
                                child: AnimatedContainer(
                                  duration: AppConstants.animationFast,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: AppConstants.spacingM,
                                      vertical: AppConstants.spacingS),
                                  decoration: BoxDecoration(
                                    color: _categoryFilter == null
                                        ? AppConstants.primaryColor
                                        : AppConstants.primaryColor
                                            .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(
                                        AppConstants.radiusXXL),
                                    border: Border.all(
                                      color: AppConstants.primaryColor
                                          .withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Text(
                                    'All',
                                    style: TextStyle(
                                      fontSize: AppConstants.fontSizeS,
                                      color: _categoryFilter == null
                                          ? Colors.white
                                          : AppConstants.primaryColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                              ...usedCategories.map((cat) {
                                final sel = _categoryFilter == cat.id;
                                return GestureDetector(
                                  onTap: () {
                                    setSheet(() {});
                                    setState(() =>
                                        _categoryFilter = cat.id);
                                  },
                                  child: AnimatedContainer(
                                    duration:
                                        AppConstants.animationFast,
                                    padding:
                                        const EdgeInsets.symmetric(
                                            horizontal:
                                                AppConstants.spacingM,
                                            vertical:
                                                AppConstants.spacingS),
                                    decoration: BoxDecoration(
                                      color: sel
                                          ? cat.color
                                          : cat.color
                                              .withValues(alpha: 0.1),
                                      borderRadius:
                                          BorderRadius.circular(
                                              AppConstants.radiusXXL),
                                      border: Border.all(
                                        color: sel
                                            ? cat.color
                                            : cat.color.withValues(
                                                alpha: 0.3),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(cat.icon,
                                            size: 14,
                                            color: sel
                                                ? Colors.white
                                                : cat.color),
                                        const SizedBox(width: 4),
                                        Text(
                                          cat.name,
                                          style: TextStyle(
                                            fontSize:
                                                AppConstants.fontSizeS,
                                            color: sel
                                                ? Colors.white
                                                : context.textPrimary,
                                            fontWeight: sel
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),

                const SizedBox(height: AppConstants.spacingM),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          vertical: AppConstants.spacingM)),
                  child: const Text('Apply',
                      style:
                          TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
