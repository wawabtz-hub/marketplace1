import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/job_repository_impl.dart';
import '../providers/job_provider.dart';

/// Employer reviews applicants for a specific job
class EmployerApplicantsScreen extends ConsumerStatefulWidget {
  final String jobId;
  final String jobTitle;
  const EmployerApplicantsScreen({super.key, required this.jobId, required this.jobTitle});
  @override ConsumerState<EmployerApplicantsScreen> createState() => _EmployerApplicantsScreenState();
}

class _EmployerApplicantsScreenState extends ConsumerState<EmployerApplicantsScreen> {
  String _filter = 'all'; // all, pending, shortlisted, interviewing, hired

  @override Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final async = ref.watch(jobApplicationsProvider(widget.jobId));

    return Scaffold(
      appBar: AppBar(leading: BackButton(), 
        title: Text(widget.jobTitle),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: () => ref.invalidate(jobApplicationsProvider(widget.jobId)))],
      ),
      body: Column(children: [
        _buildFilterRow(theme),
        Expanded(child: async.when(
          data: (apps) => apps.isEmpty ? const Center(child: Text('No applicants yet'))
            : ListView.separated(padding: const EdgeInsets.all(12), itemCount: apps.length, separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (ctx, i) {
                final a = apps[i];
                final st = a.status;
                if (_filter != 'all' && st != _filter) return const SizedBox.shrink();
                return ListTile(
                  leading: CircleAvatar(backgroundColor: _pipeColor(st).withOpacity(0.15), child: Icon(_pipeIcon(st), color: _pipeColor(st), size: 20)),
                  title: Text(a.applicantName.isNotEmpty ? a.applicantName : 'Applicant', style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (a.message.isNotEmpty) Text(a.message, maxLines: 2, style: const TextStyle(fontSize: 11)),
                    Text('Applied: ${_fmt(a.appliedAt)}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                  ]),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    _pipeChip(st),
                    const SizedBox(width: 4),
                    PopupMenuButton<String>(icon: const Icon(Icons.more_vert, size: 18), onSelected: (act) => _handleAction(a, act), itemBuilder: (_) => [
                      if (st == 'pending' || st == 'viewed') const PopupMenuItem(value: 'shortlisted', child: Text('Shortlist')),
                      if (st == 'shortlisted') const PopupMenuItem(value: 'interviewing', child: Text('Schedule Interview')),
                      if (st == 'interviewing') const PopupMenuItem(value: 'offer_sent', child: Text('Send Offer')),
                      if (st != 'hired') const PopupMenuItem(value: 'hired', child: Text('Hire')),
                      if (st != 'rejected') PopupMenuItem(value: 'rejected', child: Text('Reject', style: TextStyle(color: Colors.red))),
                      const PopupMenuItem(value: 'message', child: Text('Message')),
                    ]),
                  ]),
                  onTap: () => _showApplicantDetail(a),
                );
              },
            ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        )),
      ]),
    );
  }

  Widget _buildFilterRow(ThemeData theme) => Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 4), child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
    _filterChip('All', 'all'),
    const SizedBox(width: 6), _filterChip('Pending', 'pending'), const SizedBox(width: 6),
    _filterChip('Shortlisted', 'shortlisted'), const SizedBox(width: 6),
    _filterChip('Interviewing', 'interviewing'), const SizedBox(width: 6),
    _filterChip('Hired', 'hired'), const SizedBox(width: 6),
    _filterChip('Rejected', 'rejected'),
  ])));

  Widget _filterChip(String label, String value) => FilterChip(label: Text(label, style: const TextStyle(fontSize: 11)), selected: _filter == value, onSelected: (_) => setState(() => _filter = value));

  void _handleAction(dynamic a, String action) {
    if (action == 'message') return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${a.applicantName.isNotEmpty ? a.applicantName : 'Applicant'} → $action'), backgroundColor: Colors.green));
    ref.invalidate(jobApplicationsProvider(widget.jobId));
  }

  void _showApplicantDetail(dynamic a) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text(a.applicantName.isNotEmpty ? a.applicantName : 'Applicant'),
      content: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        if (a.email.isNotEmpty) ListTile(leading: const Icon(Icons.email), title: Text(a.email), dense: true),
        if (a.phoneNumber.isNotEmpty) ListTile(leading: const Icon(Icons.phone), title: Text(a.phoneNumber), dense: true),
        if (a.cvUrl != null) ListTile(leading: const Icon(Icons.description), title: const Text('View CV'), dense: true, trailing: const Icon(Icons.open_in_new, size: 16)),
        const Divider(),
        if (a.message.isNotEmpty) Text(a.message, style: const TextStyle(fontSize: 13)),
        if (a.coverLetter.isNotEmpty) ...[const SizedBox(height: 8), Text('Cover Letter', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)), const SizedBox(height: 4), Text(a.coverLetter, style: const TextStyle(fontSize: 12))],
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        FilledButton(onPressed: () { Navigator.pop(ctx); _handleAction(a, 'shortlisted'); }, child: const Text('Shortlist')),
      ],
    ));
  }

  Color _pipeColor(String s) => switch(s) { 'shortlisted' => Colors.blue, 'interviewing' => Colors.purple, 'offer_sent' => Colors.orange, 'hired' => Colors.green, 'rejected' => Colors.red, _ => Colors.grey };
  IconData _pipeIcon(String s) => switch(s) { 'shortlisted' => Icons.star, 'interviewing' => Icons.groups, 'hired' => Icons.check_circle, 'rejected' => Icons.cancel, _ => Icons.pending };
  Widget _pipeChip(String s) => Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: _pipeColor(s).withOpacity(0.15), borderRadius: BorderRadius.circular(10)), child: Text(s.replaceAll('_', ' '), style: TextStyle(color: _pipeColor(s), fontSize: 10, fontWeight: FontWeight.w600)));
  String _fmt(dynamic d) { if (d == null) return ''; try { final dt = d is DateTime ? d : DateTime.parse(d.toString()); return '${dt.day}/${dt.month}/${dt.year}'; } catch (_) { return ''; } }
}