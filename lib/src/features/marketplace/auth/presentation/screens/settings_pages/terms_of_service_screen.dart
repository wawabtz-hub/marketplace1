import 'package:flutter/material.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Terms of Service'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'WeAfrica Marketplace Terms of Service',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Last updated: ${DateTime.now().year}',
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 24),

          _section(theme, '1. Acceptance of Terms',
              'By downloading, installing, or using the WeAfrica Marketplace application ("the App"), you agree to be bound by these Terms of Service ("Terms"). If you do not agree to these Terms, do not use the App.'),

          _section(theme, '2. Description of Service',
              'WeAfrica Marketplace is a pan-African digital marketplace that connects buyers, sellers, service providers, employers, job seekers, drivers, creators, and businesses across Africa. The App facilitates listing, discovery, and transactions but does not take ownership of listed products or services.'),

          _section(theme, '3. User Accounts',
              'You must create an account to use certain features of the App. You are responsible for maintaining the confidentiality of your account credentials and for all activities that occur under your account. You must provide accurate, current, and complete information during registration and keep your account information updated.'),

          _section(theme, '4. User Conduct',
              'You agree not to:\n'
              '• Post false, misleading, or fraudulent content\n'
              '• List prohibited or illegal items\n'
              '• Harass, threaten, or abuse other users\n'
              '• Use the App for any unlawful purpose\n'
              '• Attempt to gain unauthorized access to other accounts\n'
              '• Spam, phish, or distribute malware\n'
              '• Violate any applicable local, national, or international laws'),

          _section(theme, '5. Listings and Transactions',
              'Sellers are responsible for the accuracy of their listings, including descriptions, prices, and availability. WeAfrica does not guarantee the quality, safety, or legality of items listed. Buyers are encouraged to verify sellers through our Trust Score system and to use secure payment methods available in the App. WeAfrica is not a party to any transaction between buyers and sellers.'),

          _section(theme, '6. Fees and Payments',
              'WeAfrica may charge fees for certain services, including but not limited to premium listings, verified seller badges, and promoted posts. All fees are clearly displayed before you commit to a purchase. Payments are processed through our integrated payment partners (PayChangu, Flutterwave). WeAfrica is not responsible for payment processing errors caused by third-party providers.'),

          _section(theme, '7. Intellectual Property',
              'The App, including its design, logo, trademarks, and content, is the property of WeAfrica. Users retain ownership of content they post but grant WeAfrica a worldwide, non-exclusive, royalty-free license to use, display, and distribute that content in connection with the App.'),

          _section(theme, '8. Privacy',
              'Your use of the App is also governed by our Privacy Policy, which explains how we collect, use, and protect your personal data. Please review the Privacy Policy in the App settings.'),

          _section(theme, '9. Data Deletion',
              'You may request deletion of your account and associated data at any time through the App settings ("Delete My Account"). Upon deletion, your personal data will be permanently removed from our systems within 30 days, subject to any legal retention requirements. Certain transaction records may be retained for legal compliance.'),

          _section(theme, '10. Limitation of Liability',
              'WeAfrica provides the App "as is" without warranties of any kind. To the fullest extent permitted by law, WeAfrica shall not be liable for any indirect, incidental, special, or consequential damages arising from your use of the App, including but not limited to loss of profits, data, or business opportunities.'),

          _section(theme, '11. Dispute Resolution',
              'Any disputes arising from these Terms shall first be resolved through good-faith negotiation. If negotiation fails, disputes shall be resolved through binding arbitration in accordance with the laws of the user\'s country of residence.'),

          _section(theme, '12. Changes to Terms',
              'WeAfrica reserves the right to modify these Terms at any time. We will notify users of material changes through the App or via email. Continued use of the App after changes constitutes acceptance of the modified Terms.'),

          _section(theme, '13. Contact',
              'For questions about these Terms, please contact us at:\n'
              'Email: legal@weafrica.app\n'
              'Help Center: Use the Help & Support section in App Settings'),

          const SizedBox(height: 40),
          Text(
            'These Terms were last updated on ${DateTime.now().day} ${_monthName(DateTime.now().month)} ${DateTime.now().year}.',
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _section(ThemeData theme, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(body, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month];
  }
}