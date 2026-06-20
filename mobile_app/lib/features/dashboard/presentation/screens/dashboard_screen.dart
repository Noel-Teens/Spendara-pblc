import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/recurring_service.dart';
import 'dashboard_home.dart';
import 'expenses_list_screen.dart';
import 'placeholder_screens.dart' hide ScanScreenPlaceholder;
import '../../../expenses/presentation/screens/scan_screen.dart';
import '../../../ai_assistant/presentation/screens/ai_hub_screen.dart';
import '../../../../core/config/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const DashboardHome(),
      const ExpensesListScreen(),
      const ScanScreen(),
      ProfileScreen(onLogout: _handleLogout),
    ];
    
    // Lazy sync recurring rules silently in background
    RecurringService().syncRules().catchError((_) {});
    
    // Request app permissions
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.camera,
      Permission.photos,
      Permission.storage,
      Permission.notification,
      Permission.scheduleExactAlarm,
    ].request();
  }

  Future<void> _handleLogout() async {
    await AuthService().logout();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true, // Allow body to extend behind the Nav Bar
      body: Stack(
        children: [
          const PremiumBackground(),
          IndexedStack(
            index: _selectedIndex,
            children: _screens,
          ),
        ],
      ),
      // AI FAB only visible on the Dashboard tab (index 0)
      floatingActionButton: _selectedIndex == 0
          ? Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2E7D32).withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: FloatingActionButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AiHubScreen()),
                  );
                },
                backgroundColor: Colors.transparent,
                elevation: 0,
                tooltip: 'AI Assistant',
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: AppTheme.glassEffect(
        borderRadius: 0,
        blur: 30,
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.black.withOpacity(0.4)
                : Colors.white.withOpacity(0.6),
            border: Border(
              top: BorderSide(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.white.withOpacity(0.4),
                width: 1,
              ),
            ),
          ),
          child: NavigationBar(
            selectedIndex: _selectedIndex,
            backgroundColor: Colors.transparent,
            elevation: 0,
            indicatorColor: const Color(0xFF2E7D32).withOpacity(0.15),
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard, color: Color(0xFF2E7D32)),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long, color: Color(0xFF2E7D32)),
                label: 'Expenses',
              ),
              NavigationDestination(
                icon: Icon(Icons.camera_alt_outlined),
                selectedIcon: Icon(Icons.camera_alt, color: Color(0xFF2E7D32)),
                label: 'Scan',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person, color: Color(0xFF2E7D32)),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
