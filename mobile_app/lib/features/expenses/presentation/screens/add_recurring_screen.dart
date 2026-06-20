import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/recurring_service.dart';
import '../../../../core/providers/currency_provider.dart';
import '../../../../core/services/notification_service.dart';

class AddRecurringScreen extends ConsumerStatefulWidget {
  const AddRecurringScreen({super.key});

  @override
  ConsumerState<AddRecurringScreen> createState() => _AddRecurringScreenState();
}

class _AddRecurringScreenState extends ConsumerState<AddRecurringScreen> {
  final _formKey = GlobalKey<FormState>();
  final _merchantController = TextEditingController();
  final _amountController = TextEditingController();
  
  bool _isVariableAmount = false;
  bool _autoLogExpense = true;
  
  String _frequency = 'monthly';
  DateTime _nextDueDate = DateTime.now().add(const Duration(days: 1));
  
  int _customIntervalValue = 1;
  String _customIntervalUnit = 'months';
  
  bool _isLoading = false;

  @override
  void dispose() {
    _merchantController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    try {
      final data = {
        'merchant': _merchantController.text.trim(),
        'amount': double.parse(_amountController.text),
        'frequency': _frequency,
        'interval_value': _customIntervalValue,
        'interval_unit': _customIntervalUnit,
        'is_variable_amount': _isVariableAmount,
        'auto_log_expense': _autoLogExpense,
        'next_due_date': _nextDueDate.toIso8601String().split('T')[0],
      };
      
      final result = await RecurringService().createRule(data);
      final rule = result['data']['rule'];
      
      bool notificationScheduled = true;
      try {
        final notificationDate = _nextDueDate.subtract(const Duration(days: 2));
        final currency = ref.read(currencyProvider);
        await NotificationService().scheduleRecurringReminder(
          rule['id'].hashCode, 
          _isVariableAmount ? 'Bill Reminder: ${rule['merchant']}' : 'Upcoming Expense: ${rule['merchant']}',
          _isVariableAmount 
            ? 'Your variable bill is due in 2 days. Open Spendara to log it!' 
            : 'Your fixed expense of $currency${rule['amount']} will be auto-logged in 2 days.',
          notificationDate,
        );
      } catch (ne) {
        debugPrint('Notification scheduling failed: $ne');
        notificationScheduled = false;
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(notificationScheduled 
              ? 'Recurring rule added successfully!' 
              : 'Rule added, but reminder could not be set (check permissions).'),
            backgroundColor: notificationScheduled ? const Color(0xFF2E7D32) : Colors.orange.shade800,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to add rule: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('New Recurring Rule')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _merchantController,
                decoration: const InputDecoration(labelText: 'Merchant / Bill Name', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: _isVariableAmount ? 'Estimated Amount' : 'Amount', 
                  prefixText: '$currency ', 
                  border: const OutlineInputBorder()
                ),
                validator: (v) => (v == null || double.tryParse(v) == null) ? 'Invalid amount' : null,
              ),
              const SizedBox(height: 24),
              
              const Text('Billing Type', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              SwitchListTile(
                title: const Text('Variable Amount (Remind Only)'),
                subtitle: const Text('For utility bills that fluctuate.'),
                value: _isVariableAmount,
                onChanged: (val) {
                  setState(() {
                    _isVariableAmount = val;
                    if (val) _autoLogExpense = false;
                  });
                },
              ),
              if (!_isVariableAmount)
                SwitchListTile(
                  title: const Text('Auto-Log Expense'),
                  subtitle: const Text('Automatically record expense on due date.'),
                  value: _autoLogExpense,
                  onChanged: (val) => setState(() => _autoLogExpense = val),
                ),
              const Divider(),
              
              const Text('Frequency', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _frequency,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'monthly', child: Text('Monthly (same date)')),
                  DropdownMenuItem(value: 'yearly', child: Text('Annually')),
                  DropdownMenuItem(value: 'custom', child: Text('Custom Interval')),
                ],
                onChanged: (val) => setState(() => _frequency = val!),
              ),
              
              if (_frequency == 'custom') ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<int>(
                        value: _customIntervalValue,
                        decoration: const InputDecoration(labelText: 'Every', border: OutlineInputBorder()),
                        items: List.generate(
                          _customIntervalUnit == 'days' ? 31 : _customIntervalUnit == 'months' ? 12 : 2,
                          (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}')),
                        ),
                        onChanged: (val) => setState(() => _customIntervalValue = val!),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        value: _customIntervalUnit,
                        decoration: const InputDecoration(labelText: 'Unit', border: OutlineInputBorder()),
                        items: const [
                          DropdownMenuItem(value: 'days', child: Text('Days')),
                          DropdownMenuItem(value: 'months', child: Text('Months')),
                          DropdownMenuItem(value: 'years', child: Text('Years')),
                        ],
                        onChanged: (val) => setState(() {
                          _customIntervalUnit = val!;
                          _customIntervalValue = 1; 
                        }),
                      ),
                    ),
                  ],
                ),
              ],
              
              const SizedBox(height: 24),
              ListTile(
                title: const Text('Next Due Date'),
                subtitle: Text('${_nextDueDate.toLocal()}'.split(' ')[0]),
                trailing: const Icon(Icons.calendar_today),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey.shade400)
                ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _nextDueDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _nextDueDate = picked);
                },
              ),
              
              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                onPressed: _isLoading ? null : _handleSave,
                child: _isLoading ? const CircularProgressIndicator() : const Text('Save Rule'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
