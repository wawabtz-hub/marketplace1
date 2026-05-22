import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weafrica_marketplace/src/features/marketplace/auth/domain/entities/user.dart';
import 'package:weafrica_marketplace/src/shared_widgets/listing_recommendation_bar.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/job.dart';
import '../providers/job_provider.dart';

class BrowseJobsScreen extends ConsumerWidget {
  const BrowseJobsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(jobsProvider);
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(leading: BackButton(), 
        title: const Text('Find Jobs'),
        actions: [
          IconButton(icon: const Icon(Icons.person_outline), onPressed: () => ref.read(authNotifierProvider.notifier).signOut()),
        ],
      ),
      body: jobsAsync.when(
        data: (jobs) {
          if (jobs.isEmpty) {
            return const Center(child: Text('No jobs available yet'));
          }
          return Column(
            children: [
              const ListingRecommendationBar(
                categoryLabel: 'Jobs',
                targetType: 'job',
                seeAllRoute: '/jobs',
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: jobs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => _buildJobCard(context, jobs[index], theme, ref, user),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildJobCard(BuildContext context, JobPost job, ThemeData theme, WidgetRef ref, WeAfricaUser? user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(job.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600))),
            if (job.isFeatured) Icon(Icons.star, color: Colors.amber, size: 20),
          ]),
          const SizedBox(height: 4),
          Text(job.companyName, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary)),
          const SizedBox(height: 8),
          Wrap(spacing: 12, runSpacing: 6, children: [
            _chip(Icons.location_on, job.location.isNotEmpty ? job.location : 'Remote', theme),
            _chip(Icons.work, job.jobType.toUpperCase(), theme),
            if (job.salary.isNotEmpty) _chip(Icons.attach_money, job.salary, theme),
          ]),
          const SizedBox(height: 12),
          Text(job.description, maxLines: 3, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 42,
                child: ElevatedButton.icon(
                  onPressed: () {
                    ref.read(jobRepositoryProvider).applyForJob({
                      'job_id': job.id,
                      'applicant_id': user?.uid ?? '',
                      'applicant_name': user?.displayName ?? 'Applicant',
                      'email': user?.email ?? '',
                      'message': 'I am interested in this position.',
                    }).then((_) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Application submitted!'), backgroundColor: Colors.green));
                    }).catchError((_) {});
                  },
                  icon: const Icon(Icons.send, size: 16),
                  label: const Text('Apply'),
                ),
              ),
              Text(_timeAgo(job.createdAt), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ]),
      ),
    );
  }

  Widget _chip(IconData icon, String label, ThemeData theme) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
      const SizedBox(width: 4),
      Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
    ]);
  }

  String _timeAgo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inDays > 30) return '${diff.inDays ~/ 30}mo ago';
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'just now';
  }
}