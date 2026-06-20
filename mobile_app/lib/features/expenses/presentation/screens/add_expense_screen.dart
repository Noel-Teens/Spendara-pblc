import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/expense_service.dart';
import '../../../../core/services/category_service.dart';
import '../../../../core/utils/color_utils.dart';
import '../../../../core/providers/currency_provider.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  /// If provided, the form is in edit mode.
  final Map<String, dynamic>? expense;

  const AddExpenseScreen({super.key, this.expense});

  bool get isEditing => expense != null;

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _merchantController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();
  String _selectedPaymentMethod = 'Cash';
  bool _isLoading = false;
  bool _isSaving = false;

  List<Map<String, dynamic>> _categories = [];

  static const _paymentMethods = ['Cash', 'Card', 'UPI', 'Bank Transfer', 'Other'];

  @override
  void initState() {
    super.initState();
    _loadCategories();

    if (widget.isEditing) {
      final e = widget.expense!;
      _amountController.text = (e['amount'] as num).toStringAsFixed(2);
      _merchantController.text = e['merchant'] ?? '';
      _notesController.text = e['notes'] ?? '';
      _selectedCategoryId = e['category_id'];
      _selectedPaymentMethod = e['payment_method'] ?? 'Cash';
      if (e['date'] != null) {
        _selectedDate = DateTime.tryParse(e['date']) ?? DateTime.now();
      }
    }
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);
    try {
      final cats = await CategoryService().getCategories();
      setState(() {
        _categories = cats;
        _isLoading = false;
        // Auto-select first category if none selected
        if (_selectedCategoryId == null && cats.isNotEmpty) {
          _selectedCategoryId = cats[0]['id'];
        }
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load categories: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _merchantController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final amount = double.parse(_amountController.text.trim());
      final merchant = _merchantController.text.trim();
      // Send as YYYY-MM-DD to avoid UTC timezone shift
      final dateStr = '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
      final notes = _notesController.text.trim();

      if (widget.isEditing) {
        await ExpenseService().updateExpense(widget.expense!['id'], {
          'amount': amount,
          'category_id': _selectedCategoryId,
          'merchant': merchant,
          'date': dateStr,
          'payment_method': _selectedPaymentMethod,
          if (notes.isNotEmpty) 'notes': notes,
        });
      } else {
        await ExpenseService().createExpense(
          amount: amount,
          categoryId: _selectedCategoryId!,
          merchant: merchant,
          date: dateStr,
          paymentMethod: _selectedPaymentMethod,
          notes: notes.isNotEmpty ? notes : null,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.isEditing ? 'Expense updated!' : 'Expense added!'),
            backgroundColor: const Color(0xFF2E7D32),
          ),
        );
        Navigator.pop(context, true); // true = data changed, refresh list
      }
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      String errorMessage = 'Failed to save';
      if (e.response?.data != null) {
        final data = e.response!.data;
        if (data is Map && data.containsKey('detail')) {
          errorMessage += ': ${data['detail']}';
        } else {
          errorMessage += ': ${e.response!.data}';
        }
      } else {
        errorMessage += ': ${e.message}';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage, maxLines: 5)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save: $e')),
      );
    }
  }



  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Expense' : 'Add Expense'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Amount ──
                    TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                      ],
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        labelText: 'Amount',
                        prefixText: '$currency ',
                        prefixStyle: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Enter an amount';
                        if (double.tryParse(v) == null || double.parse(v) <= 0) {
                          return 'Enter a valid amount';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // ── Merchant ──
                    TextFormField(
                      controller: _merchantController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Merchant / Description',
                        prefixIcon: Icon(Icons.store_outlined),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a merchant' : null,
                    ),
                    const SizedBox(height: 20),

                    // ── Category Picker ──
                    DropdownButtonFormField<String>(
                      value: _selectedCategoryId,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: _categories.map((cat) {
                        return DropdownMenuItem<String>(
                          value: cat['id'] as String,
                          child: Row(
                            children: [
                              Container(
                                width: 14,
                                height: 14,
                                margin: const EdgeInsets.only(right: 10),
                                decoration: BoxDecoration(
                                  color: parseHexColor(cat['color'] as String?),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Text(cat['name'] as String),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (v) => setState(() => _selectedCategoryId = v),
                      validator: (v) => v == null ? 'Select a category' : null,
                    ),
                    const SizedBox(height: 20),

                    // ── Date Picker ──
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(12),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        child: Text(
                          DateFormat('EEE, MMM d, yyyy').format(_selectedDate),
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Payment Method ──
                    DropdownButtonFormField<String>(
                      value: _selectedPaymentMethod,
                      decoration: const InputDecoration(
                        labelText: 'Payment Method',
                        prefixIcon: Icon(Icons.payment_outlined),
                      ),
                      items: _paymentMethods
                          .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedPaymentMethod = v);
                      },
                    ),
                    const SizedBox(height: 20),

                    // ── Notes ──
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                        prefixIcon: Icon(Icons.notes_outlined),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // ── Save Button ──
                    FilledButton.icon(
                      onPressed: _isSaving ? null : _handleSave,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(widget.isEditing ? Icons.save : Icons.add),
                      label: Text(widget.isEditing ? 'Update Expense' : 'Add Expense'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
