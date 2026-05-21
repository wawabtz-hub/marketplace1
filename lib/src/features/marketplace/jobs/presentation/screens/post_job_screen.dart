import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:weafrica_marketplace/src/shared_widgets/loading_button.dart';
import 'package:weafrica_marketplace/src/features/marketplace/auth/presentation/providers/auth_provider.dart';
import '../providers/job_provider.dart';

class PostJobScreen extends ConsumerStatefulWidget {
  const PostJobScreen({super.key});

  @override
  ConsumerState<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends ConsumerState<PostJobScreen> {
  final _companyCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _salaryCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _requirementsCtrl = TextEditingController();
  String _jobType = 'full-time';
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _companyCtrl.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _salaryCtrl.dispose();
    _locationCtrl.dispose();
    _requirementsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(leading: BackButton(), title: const Text('Post a Job')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
            controller: _companyCtrl,
            decoration: InputDecoration(labelText: 'Company/Business Name *', hintText: 'e.g. WeAfrica Technologies', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleCtrl,
            decoration: InputDecoration(labelText: 'Job Title *', hintText: 'e.g. Senior Flutter Developer', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descCtrl, maxLines: 4,
            decoration: InputDecoration(labelText: 'Job Description', hintText: 'Describe the role, responsibilities...', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _salaryCtrl,
                decoration: InputDecoration(labelText: 'Salary', hintText: 'MWK 30,000 - 50,000', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _locationCtrl,
                decoration: InputDecoration(labelText: 'Location', hintText: 'Lilongwe', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _jobType,
            decoration: InputDecoration(labelText: 'Job Type', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            items: const [
              DropdownMenuItem(value: 'full-time', child: Text('Full Time')),
              DropdownMenuItem(value: 'part-time', child: Text('Part Time')),
              DropdownMenuItem(value: 'contract', child: Text('Contract')),
              DropdownMenuItem(value: 'freelance', child: Text('Freelance')),
              DropdownMenuItem(value: 'internship', child: Text('Internship')),
            ],
            onChanged: (v) => setState(() => _jobType = v ?? 'full-time'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _requirementsCtrl, maxLines: 3,
            decoration: InputDecoration(labelText: 'Requirements', hintText: 'Skills, experience, education...', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
          ),
          const SizedBox(height: 24),
          if (_error != null)
            Container(
              padding: const EdgeInsets.all(12), margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(color: theme.colorScheme.errorContainer, borderRadius: BorderRadius.circular(12)),
              child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ),
          LoadingButton(
            isLoading: _isSubmitting,
            onPressed: () => _submit(user?.uid ?? '', user?.displayName ?? ''),
            label: 'Post Job',
            icon: Icons.work,
          ),
        ]),
      ),
    );
  }

  Future<void> _submit(String employerId, String employerName) async {
    if (_companyCtrl.text.isEmpty || _titleCtrl.text.isEmpty) {
      setState(() => _error = 'Company name and job title are required');
      return;
    }

    setState(() { _isSubmitting = true; _error = null; });

    try {
      await ref.read(jobRepositoryProvider).createJobPost({
        'employer_id': employerId,
        'company_name': _companyCtrl.text.trim(),
        'title': _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'salary': _salaryCtrl.text.trim(),
        'location': _locationCtrl.text.trim(),
        'job_type': _jobType,
        'requirements': _requirementsCtrl.text.trim(),
        'status': 'active',
        'currency': 'MWK',
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job posted!'), backgroundColor: Colors.green));
        context.go('/employer');
      }
    } catch (e) {
      setState(() { _isSubmitting = false; _error = 'Failed to post job: $e'; });
    }
  }
}