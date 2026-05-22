import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:weafrica_marketplace/src/core/network/supabase_database_datasource.dart';
import '../../providers/auth_provider.dart';

class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _confirmTextCtrl = TextEditingController();
  bool _isDeleting = false;
  String? _error;

  @override
  void dispose() {
    _confirmTextCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Delete Account'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Warning icon
          Icon(
            Icons.warning_amber_rounded,
            size: 64,
            color: theme.colorScheme.error,
          ),
          const SizedBox(height: 16),

          Text(
            'Delete Your Account',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),

          Text(
            'We\'re sorry to see you go. Before you proceed, please read the following carefully:',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),

          _warningBox(
            theme,
            Icons.delete_forever,
            'What gets deleted',
            [
              'Your profile and personal information',
              'Your phone number and email',
              'All your listings and products',
              'Your chat messages',
              'Your verification documents',
              'Your saved items and preferences',
            ],
          ),
          const SizedBox(height: 16),

          _warningBox(
            theme,
            Icons.archive_outlined,
            'What may be retained',
            [
              'Transaction records for legal compliance',
              'Anonymized data for analytics',
              'Records required by law enforcement',
            ],
          ),
          const SizedBox(height: 16),

          _warningBox(
            theme,
            Icons.timer,
            'Timeline',
            [
              'Account deactivated immediately',
              'Data permanently deleted within 30 days',
              'Some financial records retained for up to 7 years per legal requirements',
            ],
          ),
          const SizedBox(height: 32),

          // Confirmation instructions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'To confirm, type "DELETE" below:',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _confirmTextCtrl,
                  decoration: InputDecoration(
                    hintText: 'Type DELETE here',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: theme.colorScheme.surface,
                  ),
                  textCapitalization: TextCapitalization.characters,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Error message
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: theme.colorScheme.error),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _error!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Delete button
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _isDeleting
                  ? null
                  : (_confirmTextCtrl.text.trim() == 'DELETE'
                      ? _deleteAccount
                      : null),
              icon: _isDeleting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.delete_forever),
              label: Text(_isDeleting ? 'Deleting...' : 'Delete My Account'),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade400,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Cancel button
          OutlinedButton(
            onPressed: _isDeleting ? null : () => context.pop(),
            child: const Text('Cancel'),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _warningBox(ThemeData theme, IconData icon, String title, List<String> items) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...items.map((item) => Padding(
                padding: const EdgeInsets.only(left: 28, top: 4),
                child: Text(
                  '• $item',
                  style: theme.textTheme.bodySmall,
                ),
              )),
        ],
      ),
    );
  }

  Future<void> _deleteAccount() async {
    setState(() {
      _isDeleting = true;
      _error = null;
    });

    try {
      final user = ref.read(currentUserProvider);
      final uid = user?.uid;
      final phone = user?.phoneNumber;

      // 1. Delete user data from Supabase
      if (uid != null) {
        final supabase = SupabaseDatabaseDataSource(dio: Dio());
        try {
          // Mark account as deleted instead of hard delete (for recovery window)
          await supabase.update('profiles', uid, {
            'deleted_at': DateTime.now().toIso8601String(),
            'status': 'deleted',
          });

          // Delete user's products/ads
          await supabase.delete('products', uid);

          // Delete user's jobs
          await supabase.delete('jobs', uid);

          // Store deletion request for processing
          await supabase.insert('account_deletions', {
            'user_id': uid,
            'phone': phone,
            'requested_at': DateTime.now().toIso8601String(),
            'status': 'pending',
          });
        } catch (e) {
          // Continue even if Supabase operations fail — Firebase is the primary auth
        }
      }

      // 2. Delete Firebase Auth account
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser != null) {
        await firebaseUser.delete();
      }

      // 3. Sign out from the app
      ref.read(authRepositoryProvider).signOut();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your account has been deleted. We\'re sorry to see you go.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 4),
          ),
        );
        context.go('/login');
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _isDeleting = false;
        if (e.code == 'requires-recent-login') {
          _error = 'For security reasons, please sign out and sign in again before deleting your account.';
        } else {
          _error = 'Failed to delete account: ${e.message}';
        }
      });
    } catch (e) {
      setState(() {
        _isDeleting = false;
        _error = 'An error occurred. Please try again or contact support.';
      });
    }
  }
}