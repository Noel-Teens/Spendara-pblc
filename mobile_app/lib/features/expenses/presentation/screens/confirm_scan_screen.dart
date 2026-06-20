import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/expense_service.dart';
import '../../../../core/services/category_service.dart';
import '../../../../core/utils/color_utils.dart';
import '../../../../core/providers/currency_provider.dart';

class ConfirmScanScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> scannedData;
  final File imageFile;

  const ConfirmScanScreen({
    super.key,
    required this.scannedData,
    required this.imageFile,
  });

  @override
  ConsumerState<ConfirmScanScreen> createState() => _ConfirmScanScreenState();
}

class _ConfirmScanScreenState extends ConsumerState<ConfirmScanScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _amountController;
  late TextEditingController _merchantController;
  late TextEditingController _notesController;
  late DateTime _selectedDate;
  String? _selectedCategoryId;
  List<Map<String, dynamic>> _categories = [];
  
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeForm();
    _loadCategories();
  }

  void _initializeForm() {
    final data = widget.scannedData;
    
    _amountController = TextEditingController(
      text: data['amount'] != null 
          ? (data['amount'] as num).toStringAsFixed(2) 
          : '',
    );
    
    _merchantController = TextEditingController(
      text: data['merchant'] ?? '',
    );
    
    _notesController = TextEditingController(
      text: '',
    );
    
    // Parse date from scanned data
    if (data['date'] != null) {
      _selectedDate = DateTime.tryParse(data['date']) ?? DateTime.now();
    } else {
      _selectedDate = DateTime.now();
    }
    
    _isLoading = false;
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await CategoryService().getCategories();
      setState(() {
        _categories = cats;
        
        // Auto-select category based on scanned data
        if (_selectedCategoryId == null && cats.isNotEmpty) {
          final scannedCategory = widget.scannedData['category'];
          if (scannedCategory != null) {
            // Try to find matching category
            final matchingCat = cats.firstWhere(
              (c) => c['name'].toLowerCase() == scannedCategory.toLowerCase(),
              orElse: () => cats[0],
            );
            _selectedCategoryId = matchingCat['id'];
          } else {
            _selectedCategoryId = cats[0]['id'];
          }
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load categories: $e';
        });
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

  Future<void> _handleConfirm() async {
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
      final dateStr = '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
      final notes = _notesController.text.trim();

      // Add scanned items to notes if available
      final currency = ref.read(currencyProvider);
      final lineItems = widget.scannedData['line_items'] as List?;
      final fullNotes = lineItems != null && lineItems.isNotEmpty
          ? 'Items: ${lineItems.map((item) => '${item['name']} ($currency${item['price']})').join(', ')}' + (notes.isNotEmpty ? '\n$notes' : '')
          : notes;

      await ExpenseService().createExpense(
        amount: amount,
        categoryId: _selectedCategoryId!,
        merchant: merchant,
        date: dateStr,
        paymentMethod: 'Card', // Default for scanned receipts
        notes: fullNotes.isNotEmpty ? fullNotes : null,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Expense created successfully!'),
            backgroundColor: Color(0xFF2E7D32),
          ),
        );
        Navigator.pop(context, true); // true = expense created
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create expense: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = widget.scannedData;
    final currency = ref.watch(currencyProvider);
    final confidence = (data['confidence'] as num?)?.toDouble() ?? 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Details'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Confidence indicator
                    if (confidence > 0) ...[
                      Card(
                        color: _getConfidenceColor(confidence).withOpacity(0.1),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Icon(
                                confidence > 0.7
                                    ? Icons.verified_user
                                    : confidence > 0.4
                                        ? Icons.info_outline
                                        : Icons.warning,
                                color: _getConfidenceColor(confidence),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'AI Confidence: ${(confidence * 100).toInt()}%',
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        color: _getConfidenceColor(confidence),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      _getConfidenceMessage(confidence),
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: _getConfidenceColor(confidence),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Amount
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
                    const SizedBox(height: 16),

                    // Merchant
                    TextFormField(
                      controller: _merchantController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Merchant / Description',
                        prefixIcon: Icon(Icons.store_outlined),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a merchant' : null,
                    ),
                    const SizedBox(height: 16),

                    // Category Picker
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
                    const SizedBox(height: 16),

                    // Date Picker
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
                    const SizedBox(height: 16),

                    // Notes
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Additional Notes (optional)',
                        prefixIcon: Icon(Icons.notes_outlined),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Line Items (if available)
                    if (data['line_items'] != null && (data['line_items'] as List).isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Extracted Items',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      ...(data['line_items'] as List).map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item['name'] ?? 'Unknown item',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$currency${(item['price'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      )).toList(),
                      const SizedBox(height: 16),
                    ],

                    // Error message
                    if (_error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _error!,
                                style: const TextStyle(color: Colors.red, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Confirm button
                    ElevatedButton.icon(
                      onPressed: _isSaving ? null : _handleConfirm,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_circle),
                      label: Text(_isSaving ? 'Creating...' : 'Confirm & Save Expense'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 16),
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Cancel button
                    OutlinedButton(
                      onPressed: _isSaving ? null : () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence > 0.7) return const Color(0xFF2E7D32); // Green
    if (confidence > 0.4) return const Color(0xFFF59E0B); // Orange
    return const Color(0xFFDC2626); // Red
  }

  String _getConfidenceMessage(double confidence) {
    if (confidence > 0.7) return 'Data extracted with high accuracy. Please verify before saving.';
    if (confidence > 0.4) return 'Some fields may be incorrect. Please review carefully.';
    return 'Low confidence extraction. Manual verification strongly recommended.';
  }
}
