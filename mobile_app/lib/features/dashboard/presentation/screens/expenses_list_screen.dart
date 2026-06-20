import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import '../../../../core/services/expense_service.dart';
import '../../../../core/services/category_service.dart';
import '../../../../core/utils/color_utils.dart';
import '../../../../core/providers/currency_provider.dart';
import '../../../../core/config/app_theme.dart';
import '../../../expenses/presentation/screens/add_expense_screen.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ExpensesListScreen extends ConsumerStatefulWidget {
  const ExpensesListScreen({super.key});

  @override
  ConsumerState<ExpensesListScreen> createState() => _ExpensesListScreenState();
}

class _ExpensesListScreenState extends ConsumerState<ExpensesListScreen> {
  Map<String, Map<String, dynamic>> _categoriesMap = {};
  bool _isLoading = true;
  String? _error;
  Map<String, List<Map<String, dynamic>>> _groupedExpenses = {};

  // ── Filter / Search state ──
  String _searchQuery = '';
  String? _selectedCategoryId;
  bool _showFilters = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final String? queryParam = _searchQuery.trim().isNotEmpty ? _searchQuery.trim() : null;
      final results = await Future.wait([
        ExpenseService().getExpenses(categoryId: _selectedCategoryId, query: queryParam),
        CategoryService().getCategories(),
      ]);

      final expenses = results[0] as List<Map<String, dynamic>>;
      final categories = results[1] as List<Map<String, dynamic>>;

      final catMap = <String, Map<String, dynamic>>{};
      for (final cat in categories) {
        catMap[cat['id'] as String] = cat;
      }

      expenses.sort((a, b) {
        final da = DateTime.tryParse(a['date'] ?? '') ?? DateTime(2000);
        final db = DateTime.tryParse(b['date'] ?? '') ?? DateTime(2000);
        return db.compareTo(da);
      });

      if (mounted) {
        setState(() {
          _categoriesMap = catMap;
          _groupedExpenses = _calculateGroups(expenses);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  Future<void> _openAddExpense() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
    );
    if (result == true) _loadData();
  }

  Future<void> _openEditExpense(Map<String, dynamic> expense) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddExpenseScreen(expense: expense)),
    );
    if (result == true) _loadData();
  }

  Future<void> _deleteExpense(Map<String, dynamic> expense) async {
    final currency = ref.read(currencyProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Expense'),
        content: Text(
          'Delete $currency${(expense['amount'] as num).toStringAsFixed(2)} at ${expense['merchant']}?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ExpenseService().deleteExpense(expense['id']);
        _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Expense deleted')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Delete failed: $e')),
          );
        }
      }
    }
  }

  Map<String, List<Map<String, dynamic>>> _calculateGroups(List<Map<String, dynamic>> expenses) {
    final groups = <String, List<Map<String, dynamic>>>{};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    for (final expense in expenses) {
      final date = DateTime.tryParse(expense['date'] ?? '');
      String label;
      if (date == null) {
        label = 'Unknown';
      } else {
        final d = DateTime(date.year, date.month, date.day);
        if (d == today) {
          label = 'Today';
        } else if (d == yesterday) {
          label = 'Yesterday';
        } else {
          label = DateFormat('EEE, MMM d, yyyy').format(date);
        }
      }
      groups.putIfAbsent(label, () => []).add(expense);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Expenses'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(_showFilters ? Icons.filter_list_off : Icons.filter_list),
            onPressed: () => setState(() => _showFilters = !_showFilters),
            tooltip: 'Filter',
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Filter / Search Bar ──
          if (_showFilters)
            AppTheme.glassEffect(
              borderRadius: 0,
              blur: 15,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withOpacity(0.5),
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.black.withOpacity(0.05),
                    ),
                  ),
                ),
                child: Column(
                children: [
                  // Search field
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Search by merchant or notes…',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      filled: true,
                      fillColor: theme.colorScheme.surface,
                    ),
                    onChanged: (val) {
                      _searchQuery = val;
                      if (_debounce?.isActive ?? false) _debounce!.cancel();
                      _debounce = Timer(const Duration(milliseconds: 500), () {
                        _loadData();
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  // Category chips
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          selected: _selectedCategoryId == null,
                          onSelected: (_) {
                            _selectedCategoryId = null;
                            _loadData();
                          },
                        ),
                        const SizedBox(width: 6),
                        ..._categoriesMap.entries.map((entry) {
                          final cat = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              avatar: CircleAvatar(
                                backgroundColor: parseHexColor(cat['color'] as String?),
                                radius: 6,
                              ),
                              label: Text(cat['name'] as String? ?? ''),
                              selected: _selectedCategoryId == entry.key,
                              onSelected: (_) {
                                _selectedCategoryId = _selectedCategoryId == entry.key ? null : entry.key;
                                _loadData();
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // ── Expense List ──
          Expanded(child: _buildBody(theme, currency)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddExpense,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(ThemeData theme, String currency) {
    if (_error != null && !_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text('Failed to sync expenses', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry Refresh'),
            ),
          ],
        ),
      );
    }

    final groups = _isLoading ? _getDummyGroups() : _groupedExpenses;

    if (!_isLoading && groups.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.receipt_long_rounded, size: 64, color: Color(0xFFD1D5DB)),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty || _selectedCategoryId != null
                  ? 'No matching records'
                  : 'No expenses yet',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isNotEmpty || _selectedCategoryId != null
                  ? 'Try refining your search terms'
                  : 'Tap + to track your first expense',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: Skeletonizer(
        enabled: _isLoading,
        child: ListView.builder(
          padding: const EdgeInsets.only(bottom: 100),
          itemCount: groups.length,
          itemBuilder: (context, sectionIndex) {
            final label = groups.keys.elementAt(sectionIndex);
            final items = groups[label]!;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                  child: AppTheme.glassEffect(
                    borderRadius: 20,
                    blur: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
                      ),
                      child: Text(
                        label.toUpperCase(),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
                ...items.map((expense) {
                  final cat = _categoriesMap[expense['category_id']];
                  final catName = cat?['name'] ?? 'Uncategorized';
                  final catColor = parseHexColor(cat?['color'] as String?);
                  final amount = (expense['amount'] as num).toDouble();
                  final merchant = expense['merchant'] ?? 'Merchant Name';
                  final payment = expense['payment_method'] ?? 'Payment Method';

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: InkWell(
                      onTap: _isLoading ? null : () => _openEditExpense(expense),
                      borderRadius: BorderRadius.circular(24),
                      child: AppTheme.glassEffect(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: AppTheme.glassDecoration(context: context, opacity: 0.25),
                          child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: catColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.receipt_rounded, color: catColor),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    merchant,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    [catName, if (payment.isNotEmpty) payment].join(' • '),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '$currency${amount.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 16, 
                                    fontWeight: FontWeight.w800, 
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                                if (!_isLoading)
                                  PopupMenuButton<String>(
                                    icon: const Icon(Icons.more_horiz, size: 20),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 100),
                                    onSelected: (action) {
                                      if (action == 'edit') _openEditExpense(expense);
                                      if (action == 'delete') _deleteExpense(expense);
                                    },
                                    itemBuilder: (_) => [
                                      const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_rounded, size: 18), SizedBox(width: 8), Text('Edit')])),
                                      const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_rounded, size: 18, color: Colors.red), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.red))])),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
                }),
              ],
            );
          },
        ),
      ),
    );
  }

  Map<String, List<Map<String, dynamic>>> _getDummyGroups() {
    return {
      'Today': List.generate(3, (i) => {
        'id': 'dummy-$i',
        'merchant': 'Loading Merchant...',
        'amount': 0.0,
        'date': DateTime.now().toIso8601String(),
        'category_id': 'dummy-cat',
        'payment_method': 'Card',
      }),
      'Yesterday': List.generate(2, (i) => {
        'id': 'dummy-y-$i',
        'merchant': 'Fetching Data...',
        'amount': 0.0,
        'date': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        'category_id': 'dummy-cat',
        'payment_method': 'Cash',
      }),
    };
  }
}
