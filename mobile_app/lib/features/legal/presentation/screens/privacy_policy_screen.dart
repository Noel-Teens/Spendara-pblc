import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Privacy Policy', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const Text('Last updated: March 2026', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            _buildSection(context, '1. Information We Collect', 'We collect information you provide directly to us when you create an account, update your profile, use the app to track expenses, or communicate with us. This includes your email address, password, and financial data you input or scan via receipts.'),
            _buildSection(context, '2. How We Use Your Information', 'We use the information we collect to operate, maintain, and improve our services, to process your transactions, communicate with you, and to personalize your experience based on AI insights.'),
            _buildSection(context, '3. Data Security', 'We take reasonable measures to help protect information about you from loss, theft, misuse, and unauthorized access. However, no internet or email transmission is ever fully secure or error-free.'),
            _buildSection(context, '4. Sharing of Information', 'We do not share your personal information with third parties except as necessary to provide our services, comply with the law, or protect our rights.'),
            _buildSection(context, '5. Contact Us', 'If you have any questions about this Privacy Policy, please contact us at privacy@spendara.com.'),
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
