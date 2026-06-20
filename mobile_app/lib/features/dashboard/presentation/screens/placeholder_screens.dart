import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/currency_provider.dart';
import '../../../../core/services/auth_service.dart';
import '../../../categories/presentation/screens/categories_screen.dart';
import '../../../expenses/presentation/screens/recurring_expenses_screen.dart';
import '../../../../core/config/app_theme.dart';

// Note: ScanScreen has been moved to features/expenses/presentation/screens/scan_screen.dart
// This is kept for backward compatibility but should not be used

@Deprecated('Use ScanScreen from features/expenses/presentation/screens/scan_screen.dart')
class ScanScreenPlaceholder extends StatelessWidget {
  const ScanScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Receipt'), automaticallyImplyLeading: false),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt, size: 64, color: Color(0xFF2E7D32)),
            SizedBox(height: 16),
            Text('Scan Receipt - Coming Soon', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('OCR and AI parsing will be implemented here', style: TextStyle(color: Color(0xFF6B7280))),
          ],
        ),
      ),
    );
  }
}

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Insights'), automaticallyImplyLeading: false),
      body: const Center(child: Text('AI Insights - Coming Soon')),
    );
  }
}

class ProfileScreen extends ConsumerStatefulWidget {
  final VoidCallback onLogout;
  const ProfileScreen({super.key, required this.onLogout});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _authService = AuthService();
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _userProfile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await _authService.getCurrentUser();
      if (mounted) {
        setState(() {
          _userProfile = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load profile';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _showChangePasswordDialog() async {
    final oldPasswordCtrl = TextEditingController();
    final newPasswordCtrl = TextEditingController();
    bool isSaving = false;
    String? dialogError;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 24,
              right: 24,
              top: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Change Password',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                if (dialogError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      dialogError!,
                      style: const TextStyle(color: Colors.red, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ),
                TextField(
                  controller: oldPasswordCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Current Password',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: newPasswordCtrl,
                  decoration: const InputDecoration(
                    labelText: 'New Password',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock_reset),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (oldPasswordCtrl.text.isEmpty || newPasswordCtrl.text.isEmpty) {
                            setModalState(() => dialogError = 'Please fill all fields');
                            return;
                          }
                          setModalState(() {
                            isSaving = true;
                            dialogError = null;
                          });
                          try {
                            await _authService.changePassword(
                              oldPassword: oldPasswordCtrl.text,
                              newPassword: newPasswordCtrl.text,
                            );
                            if (mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                const SnackBar(content: Text('Password updated successfully!')),
                              );
                            }
                          } catch (e) {
                            setModalState(() {
                              isSaving = false;
                              dialogError = e.toString().replaceFirst('Exception: ', '');
                            });
                          }
                        },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Confirm', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        });
      },
    );
  }

  void _showCurrencyDialog() {
    final currentCurrency = ref.read(currencyProvider);
    final currencies = [
      {'label': 'USD Dollar', 'symbol': '\$'},
      {'label': 'INR Rupee', 'symbol': '₹'},
      {'label': 'EUR Euro', 'symbol': '€'},
      {'label': 'GBP Pound', 'symbol': '£'},
      {'label': 'JPY Yen', 'symbol': '¥'},
    ];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Select Currency'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: currencies.length,
            itemBuilder: (context, index) {
              final curr = currencies[index];
              final isSelected = curr['symbol'] == currentCurrency;
              return ListTile(
                title: Text('${curr['label']} (${curr['symbol']})'),
                trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
                onTap: () {
                  ref.read(currencyProvider.notifier).setCurrency(curr['symbol']!);
                  Navigator.pop(ctx);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(_error!),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _loadProfile, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final email = _userProfile?['email'] ?? 'User';
    final initial = email.isNotEmpty ? email[0].toUpperCase() : '?';
    
    // Parse the creation date
    String memberSince = 'Unknown';
    if (_userProfile?['created_at'] != null) {
      try {
        final date = DateTime.parse(_userProfile!['created_at']);
        memberSince = DateFormat('MMMM yyyy').format(date);
      } catch (_) {}
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          // Profile Header
          Center(
            child: CircleAvatar(
              radius: 50,
              backgroundColor: const Color(0xFF2E7D32).withOpacity(0.15),
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            email,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Member since $memberSince',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
          ),
          const SizedBox(height: 48),

          // Settings Options
          const Text(
            'Account Settings',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6B7280),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 16),
          _SettingsTile(
            icon: Icons.attach_money,
            title: 'Default Currency (${ref.watch(currencyProvider)})',
            onTap: _showCurrencyDialog,
          ),
          const Divider(height: 1),
          _SettingsTile(
            icon: Icons.category_outlined,
            title: 'Manage Categories',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CategoriesScreen()),
              );
            },
          ),
          const Divider(height: 1),
          _SettingsTile(
            icon: Icons.repeat,
            title: 'Recurring Expenses',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RecurringExpensesScreen()),
              );
            },
          ),
          const Divider(height: 1),
          _SettingsTile(
            icon: Icons.lock_outline,
            title: 'Change Password',
            onTap: _showChangePasswordDialog,
          ),
          const Divider(height: 1),
          _SettingsTile(
            icon: Icons.shield_outlined,
            title: 'Privacy Policy',
            onTap: () {
              Navigator.pushNamed(context, '/privacy');
            },
          ),
          const Divider(height: 1),
          _SettingsTile(
            icon: Icons.gavel_outlined,
            title: 'Terms & Conditions',
            onTap: () {
              Navigator.pushNamed(context, '/terms');
            },
          ),
          const Divider(height: 1),
          _SettingsTile(
            icon: Icons.logout,
            title: 'Log Out',
            iconColor: Colors.red,
            textColor: Colors.red,
            onTap: widget.onLogout,
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? textColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: AppTheme.glassEffect(
        borderRadius: 8,
        blur: 10,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (iconColor ?? const Color(0xFF6B7280)).withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: (iconColor ?? const Color(0xFF6B7280)).withOpacity(0.2)),
          ),
          child: Icon(icon, color: iconColor ?? const Color(0xFF6B7280)),
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
      onTap: onTap,
    );
  }
}
