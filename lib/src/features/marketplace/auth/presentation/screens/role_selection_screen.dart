import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';

/// Welcome screen after signup — user picks what they want to do
class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});
  @override ConsumerState<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  bool _loading = false;

  static const _activities = [
    _ActivityCard('Shop', 'Browse & buy products', Icons.shopping_bag, Colors.blue, '/'),
    _ActivityCard('Sell', 'Start selling products', Icons.store, Colors.green, '/onboarding/seller'),
    _ActivityCard('Hire', 'Post jobs & hire talent', Icons.business, Colors.deepPurple, '/onboarding/employer'),
    _ActivityCard('Find Job', 'Browse & apply for jobs', Icons.work, Colors.orange, '/onboarding/job-seeker'),
    _ActivityCard('Offer Service', 'List your services', Icons.engineering, Colors.teal, '/onboarding/service'),
    _ActivityCard('Drive', 'Deliver with WeAfrica', Icons.local_shipping, Colors.brown, '/onboarding/driver'),
    _ActivityCard('Create Content', 'Sell through videos & live', Icons.videocam, Colors.pink, '/onboarding/creator'),
    _ActivityCard('Browse All', 'Just look around first', Icons.explore, Colors.grey, '/'),
  ];

  @override Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(child: Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
        const Spacer(),
        Icon(Icons.public, size: 64, color: theme.colorScheme.primary),
        const SizedBox(height: 16),
        Text('Welcome to WeAfrica', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text('What would you like to do?', style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
        const SizedBox(height: 32),
        Expanded(child: GridView.count(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.3, children: _activities.map((a) => _buildCard(theme, a)).toList())),
        const SizedBox(height: 16),
        Text('You can add more roles later', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
        const Spacer(),
      ]))),
    );
  }

  Widget _buildCard(ThemeData theme, _ActivityCard activity) {
    return GestureDetector(
      onTap: _loading ? null : () => _handleSelection(activity),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: activity.color.withOpacity(0.3))),
        child: Padding(padding: const EdgeInsets.all(16), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(activity.icon, size: 36, color: activity.color),
          const SizedBox(height: 8),
          Text(activity.label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: activity.color)),
          const SizedBox(height: 4),
          Text(activity.subtitle, style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant), textAlign: TextAlign.center, maxLines: 2),
        ])),
      ),
    );
  }

  Future<void> _handleSelection(_ActivityCard activity) async {
    setState(() => _loading = true);
    try {
      final repo = ref.read(authRepositoryProvider);
      // Always activate buyer role first
      await repo.activateRole('buyer');
      // For specific roles, activate them
      switch (activity.label) {
        case 'Sell': await repo.activateRole('seller'); break;
        case 'Hire': await repo.activateRole('employer'); break;
        case 'Find Job': await repo.activateRole('job_seeker'); break;
        case 'Offer Service': await repo.activateRole('service_provider'); break;
        case 'Drive': await repo.activateRole('driver'); break;
        case 'Create Content': await repo.activateRole('creator'); break;
      }

      debugPrint('ROLE_SELECTION: selected=${activity.label}, target=${activity.route}');
      if (!mounted) return;

      await Future.delayed(const Duration(milliseconds: 300));

      ref.invalidate(authStateProvider);
      ref.invalidate(currentUserProvider);
      ref.invalidate(userRoleProvider);

      switch (activity.label) {
        case 'Sell':
          context.go('/seller');
          break;
        case 'Hire':
          context.go('/onboarding/employer');
          break;
        case 'Find Job':
          context.go('/onboarding/job-seeker');
          break;
        case 'Offer Service':
          context.go('/onboarding/service');
          break;
        case 'Drive':
          context.go('/onboarding/driver');
          break;
        case 'Create Content':
          context.go('/onboarding/creator');
          break;
        default:
          context.go('/');
      }
    } catch (_) {
      if (mounted) context.go(activity.route);
    }
  }
}

class _ActivityCard {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;
  const _ActivityCard(this.label, this.subtitle, this.icon, this.color, this.route);
}