import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../models/category.dart';
import '../../models/transaction.dart';
import '../../providers/auth_provider.dart';
import '../../providers/transactions_provider.dart';
import '../../utils/constants.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  final Transaction? existing;       // non-null = edit mode
  final TransactionType? initialType; // pre-select Expense or Income tab

  const AddTransactionScreen({
    super.key,
    this.existing,
    this.initialType,
  });

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _typeTab;
  final _amountController = TextEditingController();
  final _merchantController = TextEditingController();
  final _noteController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  TransactionType _type = TransactionType.expense;
  String? _selectedCategoryId;
  PaymentMethod _paymentMethod = PaymentMethod.upi;
  DateTime _date = DateTime.now();

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _typeTab = TabController(length: 3, vsync: this);
    _typeTab.addListener(() {
      if (!_typeTab.indexIsChanging) {
        setState(() {
          _type = switch (_typeTab.index) {
            0 => TransactionType.expense,
            1 => TransactionType.income,
            _ => TransactionType.refund,
          };
          _selectedCategoryId = null;
        });
      }
    });

    if (_isEditing) {
      // Edit mode — pre-fill from existing transaction
      final t = widget.existing!;
      _amountController.text = t.amount.toStringAsFixed(0);
      _merchantController.text = t.merchant ?? '';
      _noteController.text = t.note ?? '';
      _type = t.type;
      _selectedCategoryId = t.categoryId;
      _paymentMethod = t.paymentMethod;
      _date = t.date;
      _typeTab.index = t.isExpense ? 0 : t.isIncome ? 1 : 2;
    } else if (widget.initialType != null) {
      // Task #5: pre-select tab based on caller (Add Expense vs Add Income)
      _type = widget.initialType!;
      _typeTab.index = _type == TransactionType.expense ? 0 : 1;
    }
  }

  @override
  void dispose() {
    _typeTab.dispose();
    _amountController.dispose();
    _merchantController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  List<Category> get _currentCategories =>
      switch (_type) {
        TransactionType.expense => DefaultCategories.expenses,
        TransactionType.income => DefaultCategories.incomes,
        TransactionType.refund => DefaultCategories.refunds,
        TransactionType.transfer => const [],
      };

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
              primary: AppConstants.primaryColor),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  // Task #7: properly async save — awaits DB write before popping
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final uid = ref.read(currentUserProvider)?.uid ?? 'local';
      final amount =
          double.parse(_amountController.text.replaceAll(',', ''));

      if (_isEditing) {
        final updated = widget.existing!.copyWith(
          type: _type,
          amount: amount,
          categoryId: _selectedCategoryId,
          merchant: _merchantController.text.trim().isEmpty
              ? null
              : _merchantController.text.trim(),
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
          paymentMethod: _paymentMethod,
          date: _date,
          updatedAt: DateTime.now(),
        );
        // Await DB write — Task #7
        await ref
            .read(transactionsNotifierProvider.notifier)
            .update(updated);
      } else {
        final t = Transaction(
          id: const Uuid().v4(),
          userId: uid,
          type: _type,
          amount: amount,
          categoryId: _selectedCategoryId!,
          merchant: _merchantController.text.trim().isEmpty
              ? null
              : _merchantController.text.trim(),
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
          paymentMethod: _paymentMethod,
          date: _date,
          createdAt: DateTime.now(),
        );
        // Await DB write — Task #7
        await ref.read(transactionsNotifierProvider.notifier).add(t);
      }

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              _isEditing ? 'Transaction updated' : 'Transaction saved'),
          backgroundColor: AppConstants.accentColor,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving transaction: $e'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isExpense = _type == TransactionType.expense;
    final accentColor =
        isExpense ? AppConstants.errorColor : AppConstants.accentColor;

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Transaction' : 'Add Transaction'),
        backgroundColor: context.surface,
        actions: [
          _isSaving
              ? const Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: AppConstants.spacingM),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : TextButton(
                  onPressed: _save,
                  child: Text(
                    'Save',
                    style: TextStyle(
                      color: accentColor,
                      fontWeight: FontWeight.bold,
                      fontSize: AppConstants.fontSizeM,
                    ),
                  ),
                ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.spacingL),
          children: [
            // ── Type tabs ────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: context.surface,
                borderRadius:
                    BorderRadius.circular(AppConstants.radiusM),
              ),
              child: TabBar(
                controller: _typeTab,
                labelColor: Colors.white,
                unselectedLabelColor: context.textSecondary,
                indicator: BoxDecoration(
                  color: accentColor,
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusM),
                ),
                dividerColor: Colors.transparent,
                tabs: const [
                  Tab(text: 'Expense'),
                  Tab(text: 'Income'),
                  Tab(text: 'Refund'),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacingL),

            // ── Amount ───────────────────────────────────
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingL),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.08),
                borderRadius:
                    BorderRadius.circular(AppConstants.radiusL),
                border: Border.all(
                    color: accentColor.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Amount',
                    style: TextStyle(
                      fontSize: AppConstants.fontSizeS,
                      color: accentColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingS),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '₹',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: accentColor,
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacingS),
                      Expanded(
                        child: TextFormField(
                          controller: _amountController,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                                  decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'[\d,.]'))
                          ],
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: accentColor,
                          ),
                          decoration: const InputDecoration(
                            hintText: '0',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Enter an amount';
                            }
                            final val = double.tryParse(
                                v.replaceAll(',', ''));
                            if (val == null || val <= 0) {
                              return 'Enter a valid amount';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacingL),

            // ── Category ─────────────────────────────────
            _Label(label: 'Category'),
            const SizedBox(height: AppConstants.spacingS),
            Wrap(
              spacing: AppConstants.spacingS,
              runSpacing: AppConstants.spacingS,
              children: _currentCategories.map((cat) {
                final selected = _selectedCategoryId == cat.id;
                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedCategoryId = cat.id),
                  child: AnimatedContainer(
                    duration: AppConstants.animationFast,
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingM,
                        vertical: AppConstants.spacingS),
                    decoration: BoxDecoration(
                      color: selected
                          ? cat.color
                          : cat.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(
                          AppConstants.radiusXXL),
                      border: Border.all(
                        color: selected
                            ? cat.color
                            : cat.color.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(cat.icon,
                            size: 16,
                            color:
                                selected ? Colors.white : cat.color),
                        const SizedBox(width: 4),
                        Text(
                          cat.name,
                          style: TextStyle(
                            fontSize: AppConstants.fontSizeS,
                            color: selected
                                ? Colors.white
                                : context.textPrimary,
                            fontWeight: selected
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
            const SizedBox(height: AppConstants.spacingL),

            // ── Merchant ─────────────────────────────────
            _Label(
                label: isExpense
                    ? 'Merchant (optional)'
                    : 'Source (optional)'),
            const SizedBox(height: AppConstants.spacingS),
            TextFormField(
              controller: _merchantController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: isExpense
                    ? 'e.g. Zomato, Amazon, Landlord'
                    : 'e.g. Employer, Client',
                prefixIcon: const Icon(Icons.store_outlined),
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusM),
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacingM),

            // ── Note ─────────────────────────────────────
            _Label(label: 'Note (optional)'),
            const SizedBox(height: AppConstants.spacingS),
            TextFormField(
              controller: _noteController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Add a short note...',
                prefixIcon: const Icon(Icons.notes_outlined),
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusM),
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacingL),

            // ── Payment method ────────────────────────────
            _Label(label: 'Payment Method'),
            const SizedBox(height: AppConstants.spacingS),
            Wrap(
              spacing: AppConstants.spacingS,
              runSpacing: AppConstants.spacingS,
              children: PaymentMethod.values.map((pm) {
                final selected = _paymentMethod == pm;
                return ChoiceChip(
                  label: Text(pm.label),
                  selected: selected,
                  onSelected: (_) =>
                      setState(() => _paymentMethod = pm),
                  selectedColor: AppConstants.primaryColor,
                  labelStyle: TextStyle(
                    color: selected
                        ? Colors.white
                        : context.textPrimary,
                    fontSize: AppConstants.fontSizeS,
                  ),
                  showCheckmark: false,
                  backgroundColor: context.surface,
                );
              }).toList(),
            ),
            const SizedBox(height: AppConstants.spacingL),

            // ── Date ─────────────────────────────────────
            _Label(label: 'Date'),
            const SizedBox(height: AppConstants.spacingS),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.all(AppConstants.spacingM),
                decoration: BoxDecoration(
                  color: context.surface,
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusM),
                  border: Border.all(color: context.divider),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        color: AppConstants.primaryColor, size: 20),
                    const SizedBox(width: AppConstants.spacingM),
                    Text(
                      DateFormat('EEEE, dd MMMM yyyy').format(_date),
                      style: TextStyle(
                        fontSize: AppConstants.fontSizeM,
                        color: context.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.chevron_right,
                        color: context.textSecondary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacingXXL),

            // ── Save button ───────────────────────────────
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    vertical: AppConstants.spacingM),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusM),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white))
                  : Text(
                      _isEditing
                          ? 'Update Transaction'
                          : 'Save Transaction',
                      style: const TextStyle(
                          fontSize: AppConstants.fontSizeM,
                          fontWeight: FontWeight.bold),
                    ),
            ),
            const SizedBox(height: AppConstants.spacingXL),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String label;
  const _Label({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: AppConstants.fontSizeS,
        fontWeight: FontWeight.w600,
        color: context.textSecondary,
        letterSpacing: 0.3,
      ),
    );
  }
}
