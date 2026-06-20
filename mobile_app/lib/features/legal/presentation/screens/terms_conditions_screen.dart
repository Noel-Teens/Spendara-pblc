import 'package:flutter/material.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms and Conditions'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Terms & Conditions', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const Text('Last updated: March 2026', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            _buildSection(context, '1. Acceptance of Terms', 'By accessing and using Spendara, you accept and agree to be bound by the terms and provision of this agreement. In addition, when using these particular services, you shall be subject to any posted guidelines or rules applicable to such services.'),
            _buildSection(context, '2. User Accounts', 'To use certain features of the app, you must register for an account. You are responsible for maintaining the confidentiality of your account password and for all activities that occur under your account.'),
            _buildSection(context, '3. Acceptable Use', 'You agree not to use the app to collect, upload, transmit, display, or distribute any user content that violates any third-party right or any applicable law, regulation, or obligation or restriction.'),
            _buildSection(context, '4. AI Insights & Financial Advice', 'The Spendara AI features provide insights based on your data. These insights do not constitute professional financial advice. Always consult with a qualified financial advisor before making important financial decisions.'),
            _buildSection(context, '5. Limitations of Liability', 'Spendara shall not be liable for any indirect, incidental, special, consequential or punitive damages, including without limitation, loss of profits, data, use, goodwill, or other intangible losses, resulting from your access to or use of or inability to access or use the application.'),
            _buildSection(context, '6. Modifications to Terms', 'We reserve the right to modify these terms at any time. Your continued use of the app after any such changes constitutes your acceptance of the new Terms.'),
            const SizedBox(height: 48), // Bottom padding
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
