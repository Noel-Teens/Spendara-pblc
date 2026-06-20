import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/recurring_service.dart';
import '../../../../core/providers/currency_provider.dart';
import '../../../../core/services/notification_service.dart';
import 'add_recurring_screen.dart';

class RecurringExpensesScreen extends ConsumerStatefulWidget {
  const RecurringExpensesScreen({super.key});

  @override
  ConsumerState<RecurringExpensesScreen> createState() => _RecurringExpensesScreenState();
}

class _RecurringExpensesScreenState extends ConsumerState<RecurringExpensesScreen> {
  bool _isLoading = true;
  List<dynamic> _rules = [];

  @override
  void initState() {
    super.initState();
    _loadRules();
    // Request notification permissions early
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService().requestPermissions();
    });
  }

  Future<void> _loadRules() async {
    setState(() => _isLoading = true);
    try {
      final rules = await RecurringService().getRules();
      if (mounted) setState(() => _rules = rules);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load rules: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteRule(dynamic rule) async {
    try {
      await RecurringService().deleteRule(rule['id']);
      // Also cancel notification
      await NotificationService().cancelReminder(rule['id'].hashCode);
      _loadRules();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete rule: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Recurring Bills & Subscriptions')),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _rules.isEmpty
          ? const Center(child: Text('No recurring rules set. Add one!'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _rules.length,
              itemBuilder: (context, index) {
                final rule = _rules[index];
                final isVar = rule['is_variable_amount'] ?? false;
                
                String freqStr = rule['frequency'].toString();
                if (freqStr == 'custom') {
                  freqStr = 'Every ${rule['interval_value']} ${rule['interval_unit']}';
                } else {
                  // Capitalize the first letter
                  freqStr = freqStr[0].toUpperCase() + freqStr.substring(1);
                }
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(rule['merchant'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Due: ${rule['next_due_date']}\n$freqStr | ${isVar ? 'Remind Only' : 'Auto-Log'}'),
                    isThreeLine: true,
                    trailing: Text(
                      isVar ? 'Est. $currency${rule['amount']}' : '$currency${rule['amount']}',
                      style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    onLongPress: () => _showDeleteDialog(rule),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddRecurringScreen()),
          );
          if (result == true) _loadRules();
        },
        label: const Text('Add Rule'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  void _showDeleteDialog(dynamic rule) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Rule'),
        content: Text('Are you sure you want to delete ${rule['merchant']}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteRule(rule);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          )
        ],
      )
    );
  }
}
