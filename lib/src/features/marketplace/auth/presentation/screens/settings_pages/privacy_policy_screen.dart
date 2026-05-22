import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Privacy Policy'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'WeAfrica Marketplace Privacy Policy',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Last updated: ${DateTime.now().year}',
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 24),

          _section(theme, '1. Introduction',
              'WeAfrica ("we," "our," or "us") is committed to protecting your privacy. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use the WeAfrica Marketplace mobile application ("the App"). Please read this policy carefully.'),

          _section(theme, '2. Information We Collect',
              'We collect the following types of information:\n\n'
              'Personal Information:\n'
              '• Phone number (used for authentication)\n'
              '• Name or display name\n'
              '• Email address (optional)\n'
              '• Profile photo (optional)\n'
              '• Government ID or business documents (for verified accounts)\n'
              '• Location data (city, country)\n\n'
              'Transaction Information:\n'
              '• Purchase and sale history\n'
              '• Payment method details\n'
              '• Delivery addresses\n\n'
              'Device Information:\n'
              '• Device type and operating system\n'
              '• App version\n'
              '• IP address'),

          _section(theme, '3. How We Use Your Information',
              'We use your information to:\n'
              '• Create and manage your account\n'
              '• Authenticate your identity via phone verification\n'
              '• Facilitate transactions between buyers and sellers\n'
              '• Process payments through our payment partners\n'
              '• Display relevant listings based on your location\n'
              '• Send notifications about orders, messages, and promotions\n'
              '• Verify seller identities through our Trust Score system\n'
              '• Improve the App and develop new features\n'
              '• Comply with legal obligations\n'
              '• Prevent fraud and abuse'),

          _section(theme, '4. Data Sharing',
              'We may share your information with:\n'
              '• Other users (e.g., your name and phone number shared with a seller when you place an order)\n'
              '• Payment processors (PayChangu, Flutterwave) to process transactions\n'
              '• Firebase (Google) for phone authentication and push notifications\n'
              '• Supabase for database and file storage\n'
              '• Law enforcement, if required by law\n\n'
              'We do NOT sell your personal data to third parties.'),

          _section(theme, '5. Data Storage and Security',
              'Your data is stored on secure servers provided by:\n'
              '• Supabase (PostgreSQL database hosted in the EU)\n'
              '• Firebase (authentication data)\n\n'
              'We implement industry-standard security measures including encryption in transit (TLS) and at rest. However, no method of electronic storage is 100% secure, and we cannot guarantee absolute security.'),

          _section(theme, '6. Data Retention',
              'We retain your personal data for as long as your account is active. When you delete your account:\n'
              '• Personal profile data is permanently deleted within 30 days\n'
              '• Transaction records may be retained for legal compliance purposes\n'
              '• Anonymized data may be retained for analytics'),

          _section(theme, '7. Your Rights',
              'Depending on your country of residence, you may have the right to:\n'
              '• Access your personal data\n'
              '• Correct inaccurate data\n'
              '• Delete your account and data\n'
              '• Object to processing of your data\n'
              '• Data portability\n'
              '• Withdraw consent at any time\n\n'
              'To exercise these rights, use the options in App Settings or contact us at privacy@weafrica.app.'),

          _section(theme, '8. Children\'s Privacy',
              'The App is not intended for children under 13 years of age. We do not knowingly collect personal information from children under 13. If you are a parent or guardian and believe your child has provided us with personal data, please contact us.'),

          _section(theme, '9. International Data Transfers',
              'Your information may be transferred to and processed in countries other than your country of residence. We ensure appropriate safeguards are in place for such transfers in compliance with applicable data protection laws.'),

          _section(theme, '10. Third-Party Links',
              'The App may contain links to third-party websites or services. We are not responsible for the privacy practices of these third parties. We encourage you to read their privacy policies before providing any personal information.'),

          _section(theme, '11. Changes to This Policy',
              'We may update this Privacy Policy from time to time. We will notify you of material changes through the App or via email. Continued use of the App after changes constitutes acceptance of the updated policy.'),

          _section(theme, '12. Contact Us',
              'If you have questions about this Privacy Policy, please contact us at:\n'
              'Email: privacy@weafrica.app\n'
              'Help Center: Use the Help & Support section in App Settings'),

          const SizedBox(height: 40),
          Text(
            'This Privacy Policy was last updated on ${DateTime.now().day} ${_monthName(DateTime.now().month)} ${DateTime.now().year}.',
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