import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/app_theme.dart';
import 'core/services/auth_service.dart';
import 'core/services/notification_service.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/auth/presentation/screens/forgot_password_screen.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/ai_assistant/presentation/screens/ai_hub_screen.dart';
import 'features/ai_assistant/presentation/screens/ai_chat_screen.dart';
import 'features/ai_assistant/presentation/screens/ai_insights_screen.dart';
import 'features/ai_assistant/presentation/screens/budget_recommendations_screen.dart';
import 'features/legal/presentation/screens/privacy_policy_screen.dart';
import 'features/legal/presentation/screens/terms_conditions_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  
  // Initialize local notifications
  await NotificationService().init();
  
  runApp(
    const ProviderScope(
      child: SpendaraApp(),
    ),
  );
}

class SpendaraApp extends ConsumerWidget {
  const SpendaraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Spendara',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const AuthGate(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/ai-hub': (context) => const AiHubScreen(),
        '/ai-chat': (context) => const AiChatScreen(),
        '/ai-insights': (context) => const AiInsightsScreen(),
        '/ai-budget': (context) => const BudgetRecommendationsScreen(),
        '/privacy': (context) => const PrivacyPolicyScreen(),
        '/terms': (context) => const TermsConditionsScreen(),
      },
    );
  }
}

/// Checks login state after the app renders, then redirects.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final loggedIn = await AuthService().isLoggedIn();
    if (!mounted) return;

    final route = loggedIn ? '/dashboard' : '/login';
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    // Brief splash while checking auth
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.account_balance_wallet,
              size: 80,
              color: Color(0xFF2E7D32),
            ),
            const SizedBox(height: 16),
            const Text(
              'Spendara',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),
            const SizedBox(height: 24),
            CircularProgressIndicator(
              color: const Color(0xFF2E7D32),
            ),
          ],
        ),
      ),
    );
  }
}
