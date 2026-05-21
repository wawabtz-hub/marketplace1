import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';

class OnboardingJobSeekerScreen extends ConsumerStatefulWidget {
  const OnboardingJobSeekerScreen({super.key});
  @override ConsumerState<OnboardingJobSeekerScreen> createState() => _OnboardingJobSeekerScreenState();
}

class _OnboardingJobSeekerScreenState extends ConsumerState<OnboardingJobSeekerScreen> {
  final _headlineCtrl = TextEditingController();
  final _skillsCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  String _country = 'KE';
  bool _loading = false;
  @override void dispose() { _headlineCtrl.dispose(); _skillsCtrl.dispose(); _locationCtrl.dispose(); super.dispose(); }

  @override Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Find Your Next Job'), centerTitle: true),
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.work, size: 48, color: Colors.orange),
        const SizedBox(height: 16),
        Text('Create your profile', style: t.textTheme.titleLarge, textAlign: TextAlign.center),
        Text('30 seconds — upload CV later', style: t.textTheme.bodySmall?.copyWith(color: Colors.grey), textAlign: TextAlign.center),
        const SizedBox(height: 24),
        TextField(controller: _headlineCtrl, decoration: const InputDecoration(labelText: 'Professional Headline', hintText: 'Experienced Software Developer', border: OutlineInputBorder(), prefixIcon: Icon(Icons.edit))),
        const SizedBox(height: 12),
        TextField(controller: _skillsCtrl, decoration: const InputDecoration(labelText: 'Skills', hintText: 'Flutter, Python, Marketing...', border: OutlineInputBorder(), prefixIcon: Icon(Icons.psychology))),
        const SizedBox(height: 12),
        TextField(controller: _locationCtrl, decoration: const InputDecoration(labelText: 'Location', hintText: 'Nairobi', border: OutlineInputBorder(), prefixIcon: Icon(Icons.location_on))),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(value: _country, decoration: const InputDecoration(labelText: 'Country', border: OutlineInputBorder()), items: const [
          DropdownMenuItem(value: 'KE', child: Text('🇰🇪 Kenya')), DropdownMenuItem(value: 'MW', child: Text('🇲🇼 Malawi')),
          DropdownMenuItem(value: 'UG', child: Text('🇺🇬 Uganda')), DropdownMenuItem(value: 'TZ', child: Text('🇹🇿 Tanzania')),
          DropdownMenuItem(value: 'ZA', child: Text('🇿🇦 South Africa')), DropdownMenuItem(value: 'NG', child: Text('🇳🇬 Nigeria')),
        ], onChanged: (v) { if (v != null) setState(() => _country = v); }),
        const SizedBox(height: 24),
        FilledButton.icon(onPressed: _loading ? null : () async {
          setState(() => _loading = true);
          final repo = ref.read(authRepositoryProvider);
          await repo.activateRole('job_seeker', profileData: {
            'display_name': _headlineCtrl.text,
            'headline': _headlineCtrl.text,
            'skills': _skillsCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
            'location': _locationCtrl.text,
            'country_code': _country,
          });
          await repo.updateProfile(countryCode: _country);
          if (mounted) context.go('/jobs');
        }, icon: const Icon(Icons.check), label: const Text('Browse Jobs'), style: FilledButton.styleFrom(padding: const EdgeInsets.all(16))),
      ]))),
    );
  }
}