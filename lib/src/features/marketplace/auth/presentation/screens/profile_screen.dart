import 'package:flutter/material.dart';
import 'package:weafrica_marketplace/src/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';

/// User Profile & Settings screen
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(leading: BackButton(), title: const Text('Account'), actions: [
        IconButton(icon: const Icon(Icons.settings), onPressed: () => context.push('/settings')),
      ]),
      body: authState.when(
        data: (user) => user == null ? const Center(child: Text('Not logged in'))
          : SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Profile Header
              Center(child: Column(children: [
                CircleAvatar(radius: 40, backgroundColor: theme.colorScheme.primaryContainer, child: Text((user.displayName ?? user.phoneNumber ?? '?')[0].toUpperCase(), style: TextStyle(fontSize: 32, color: theme.colorScheme.primary))),
                const SizedBox(height: 12),
                Text(user.displayName ?? user.phoneNumber ?? 'User', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                if (user.email != null) Text(user.email!, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
                const SizedBox(height: 4),
                _buildVerificationBadge(theme),
              ])),
              const SizedBox(height: 24),
              _buildCompleteProfileCard(theme),
              const SizedBox(height: 16),

              // Active Roles
              Text('Your Roles', style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
              const SizedBox(height: 8),
              _buildRolesSection(theme),
              const SizedBox(height: 16),

              // Verification Level
              Text('Verification', style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
              const SizedBox(height: 8),
              _buildVerificationSection(theme),
              const SizedBox(height: 16),

              // Quick Stats
              Text('Activity', style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
              const SizedBox(height: 8),
              _buildStatsSection(theme),
              const SizedBox(height: 16),

              Text('Marketplace', style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
              const SizedBox(height: 8),
              _buildMarketplaceActions(theme),
              const SizedBox(height: 16),

              // Settings
              Text('Settings', style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
              const SizedBox(height: 8),
              _buildSettingsSection(theme),
              const SizedBox(height: 16),

              // Add More Roles
              _buildAddRolesButton(theme),
              const SizedBox(height: 24),

              // Logout
              SizedBox(width: double.infinity, child: OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(authRepositoryProvider).signOut();
                  if (mounted) context.go('/login');
                },
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Logout', style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(12)),
              )),
            ]),
          ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Error loading profile')),
      ),
    );
  }


  Widget _buildCompleteProfileCard(ThemeData theme) {
    const progress = 0.45;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant.withOpacity(0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.verified_user_outlined, color: Colors.green),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Complete your profile',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const Text('45%', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
            ]),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: Colors.grey.shade200,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Build trust with buyers, sellers, employers and service providers.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _profileStepChip(Icons.phone_android, 'Phone', true),
                _profileStepChip(Icons.location_on, 'Location', false, route: '/location-settings'),
                _profileStepChip(Icons.badge, 'ID', false, route: '/id-verification'),
                _profileStepChip(Icons.photo_camera, 'Photo', false, route: '/profile-photo'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileStepChip(IconData icon, String label, bool done, {String? route}) {
    return ActionChip(
      onPressed: route == null ? null : () => context.push(route),
      avatar: Icon(icon, size: 16, color: done ? Colors.green : Colors.grey),
      label: Text(label),
      side: BorderSide(color: done ? Colors.green.shade200 : Colors.grey.shade300),
      backgroundColor: done ? Colors.green.shade50 : Colors.grey.shade50,
    );
  }

  Widget _buildVerificationBadge(ThemeData theme) {
    final user = ref.read(authStateProvider).valueOrNull;
    final level = user?.verificationLevel ?? 0;
    final (emoji, label, color) = switch (level) {
      4 => ('💎', 'Premium Trusted', Colors.purple),
      3 => ('🏢', 'Business Verified', Colors.orange),
      2 => ('🛡️', 'ID Verified', Colors.blue),
      1 => ('📱', 'Phone Verified', Colors.green),
      _ => ('🆕', 'New User', Colors.grey),
    };
    return Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.3))), child: Text('$emoji $label', style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)));
  }

  Widget _buildRolesSection(ThemeData theme) {
    final user = ref.read(authStateProvider).valueOrNull;
    // Static roles display based on user state
    final roles = <_RoleInfo>[
      _RoleInfo('Buyer', 'Browse & buy products', Icons.shopping_bag, Colors.blue, true),
      _RoleInfo('Seller', 'Sell products', Icons.store, Colors.green, user?.role.canSell ?? false),
      _RoleInfo('Employer', 'Hire talent', Icons.business, Colors.deepPurple, false),
      _RoleInfo('Job Seeker', 'Find work', Icons.work, Colors.orange, false),
      _RoleInfo('Service Provider', 'Offer services', Icons.engineering, Colors.teal, false),
      _RoleInfo('Driver', 'Deliver', Icons.local_shipping, Colors.brown, false),
      _RoleInfo('Creator', 'Create content', Icons.videocam, Colors.pink, false),
    ];

    return Wrap(spacing: 8, runSpacing: 8, children: roles.map((r) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: r.active ? r.color.withOpacity(0.1) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: r.active ? r.color.withOpacity(0.3) : Colors.grey.shade200),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(r.icon, size: 16, color: r.active ? r.color : Colors.grey),
        const SizedBox(width: 4),
        Text(r.label, style: TextStyle(fontSize: 11, color: r.active ? r.color : Colors.grey, fontWeight: r.active ? FontWeight.w600 : FontWeight.normal)),
      ]),
    )).toList());
  }

  Widget _buildVerificationSection(ThemeData theme) {
    return Card(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: theme.colorScheme.outlineVariant.withOpacity(0.3))), child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
      _verificationRow(Icons.phone_android, 'Phone Verified', true, theme),
      const Divider(height: 1),
      _verificationRow(Icons.badge, 'ID Verification', false, theme, route: '/id-verification'),
      const Divider(height: 1),
      _verificationRow(Icons.business_center, 'Business Verification', false, theme, route: '/business-verification'),
      const Divider(height: 1),
      _verificationRow(Icons.verified_user, 'Premium Trusted', false, theme),
    ])));
  }

  Widget _verificationRow(IconData icon, String label, bool done, ThemeData theme, {String? route}) {
    return InkWell(
      onTap: route == null ? null : () => context.push(route),
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(children: [
      Icon(icon, size: 20, color: done ? Colors.green : Colors.grey),
      const SizedBox(width: 12),
      Expanded(child: Text(label, style: TextStyle(fontSize: 13, color: done ? theme.colorScheme.onSurface : Colors.grey))),
      Icon(done ? Icons.check_circle : Icons.arrow_forward_ios, size: 16, color: done ? Colors.green : Colors.grey),
    ])),
    );
  }

  Widget _buildStatsSection(ThemeData theme) {
    return Row(children: [
      _statCard('0', 'Orders', Icons.receipt, Colors.blue, theme),
      const SizedBox(width: 8),
      _statCard('0', 'Products', Icons.inventory, Colors.green, theme),
      const SizedBox(width: 8),
      _statCard('0', 'Reviews', Icons.star, Colors.amber, theme),
    ]);
  }

  Widget _statCard(String value, String label, IconData icon, Color color, ThemeData theme) {
    return Expanded(child: Card(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: theme.colorScheme.outlineVariant.withOpacity(0.3))), child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
      Icon(icon, size: 20, color: color),
      const SizedBox(height: 4),
      Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: color)),
      Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
    ]))));
  }


  Widget _buildMarketplaceActions(ThemeData theme) {
    final items = [
      _ActionInfo('My Ads', Icons.campaign, '/seller', Colors.green),
      _ActionInfo('Orders', Icons.receipt_long, '/orders', Colors.blue),
      _ActionInfo('Wallet', Icons.account_balance_wallet, '/wallet', Colors.orange),
      _ActionInfo('Chats', Icons.chat_bubble_outline, '/chats', Colors.purple),
      _ActionInfo('Saved Items', Icons.favorite_border, '/saved-items', Colors.red),
      _ActionInfo('Reviews', Icons.star_border, '/reviews', Colors.amber),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.8,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemBuilder: (context, index) {
        final item = items[index];

        return InkWell(
          onTap: () => context.push(item.route),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.4)),
              color: item.color.withOpacity(0.06),
            ),
            child: Row(
              children: [
                Icon(item.icon, color: item.color, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.label,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
                const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSettingsSection(ThemeData theme) {
    return Column(children: [
      ListTile(leading: const Icon(Icons.language), title: const Text('Language'), subtitle: const Text('English'), trailing: const Icon(Icons.chevron_right, size: 18), dense: true, onTap: () => context.push('/language'), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
      ListTile(leading: const Icon(Icons.dark_mode), title: const Text('Dark Mode'), trailing: Switch(value: ref.watch(themeModeProvider) == ThemeMode.dark, onChanged: (value) => ref.read(themeModeProvider.notifier).state = value ? ThemeMode.dark : ThemeMode.light), dense: true, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
      ListTile(leading: const Icon(Icons.notifications), title: const Text('Notifications'), trailing: const Icon(Icons.chevron_right, size: 18), dense: true, onTap: () => context.push('/notifications'), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
      ListTile(leading: const Icon(Icons.lock), title: const Text('Privacy & Security'), trailing: const Icon(Icons.chevron_right, size: 18), dense: true, onTap: () => context.push('/privacy-security'), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
      ListTile(leading: const Icon(Icons.help), title: const Text('Help & Support'), trailing: const Icon(Icons.chevron_right, size: 18), dense: true, onTap: () => context.push('/help-support'), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
    ]);
  }

  Widget _buildAddRolesButton(ThemeData theme) {
    return SizedBox(width: double.infinity, child: OutlinedButton.icon(
      onPressed: () => context.push('/role-selection'),
      icon: const Icon(Icons.add_circle_outline),
      label: const Text('Add / Change Roles'),
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(12)),
    ));
  }
}

class _ActionInfo {
  final String label;
  final IconData icon;
  final String route;
  final Color color;
  const _ActionInfo(this.label, this.icon, this.route, this.color);
}

class _RoleInfo {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool active;
  const _RoleInfo(this.label, this.subtitle, this.icon, this.color, this.active);
}