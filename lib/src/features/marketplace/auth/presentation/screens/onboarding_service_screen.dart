import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';

/// Service provider onboarding — 30 seconds
class OnboardingServiceScreen extends ConsumerStatefulWidget {
  const OnboardingServiceScreen({super.key});
  @override ConsumerState<OnboardingServiceScreen> createState() => _OnboardingServiceScreenState();
}

class _OnboardingServiceScreenState extends ConsumerState<OnboardingServiceScreen> {
  final _nameCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  String _serviceType = 'plumber';
  String _country = 'KE';
  bool _loading = false;
  @override void dispose() { _nameCtrl.dispose(); _locationCtrl.dispose(); super.dispose(); }

  static const _serviceTypes = ['plumber', 'electrician', 'cleaner', 'mechanic', 'photographer', 'driver_service', 'builder', 'designer', 'tutor'];

  @override Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Offer Your Services'), centerTitle: true),
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.engineering, size: 48, color: Colors.teal),
        const SizedBox(height: 16),
        Text('What service do you offer?', style: t.textTheme.titleLarge, textAlign: TextAlign.center),
        Text('30 seconds — verify later', style: t.textTheme.bodySmall?.copyWith(color: Colors.grey), textAlign: TextAlign.center),
        const SizedBox(height: 24),
        TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Business Name', hintText: 'QuickFix Solutions', border: OutlineInputBorder(), prefixIcon: Icon(Icons.engineering))),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(value: _serviceType, decoration: const InputDecoration(labelText: 'Service Type', border: OutlineInputBorder(), prefixIcon: Icon(Icons.build)), items: _serviceTypes.map((s) => DropdownMenuItem(value: s, child: Text(s.replaceAll('_', ' ').replaceFirstMapped(RegExp(r'\b\w'), (m) => m.group(0)!.toUpperCase())))).toList(), onChanged: (v) { if (v != null) setState(() => _serviceType = v); }),
        const SizedBox(height: 12),
        TextField(controller: _locationCtrl, decoration: const InputDecoration(labelText: 'Location', hintText: 'Kampala', border: OutlineInputBorder(), prefixIcon: Icon(Icons.location_on))),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(value: _country, decoration: const InputDecoration(labelText: 'Country', border: OutlineInputBorder()), items: const [
          DropdownMenuItem(value: 'KE', child: Text('🇰🇪 Kenya')), DropdownMenuItem(value: 'MW', child: Text('🇲🇼 Malawi')),
          DropdownMenuItem(value: 'UG', child: Text('🇺🇬 Uganda')), DropdownMenuItem(value: 'TZ', child: Text('🇹🇿 Tanzania')),
          DropdownMenuItem(value: 'ZA', child: Text('🇿🇦 South Africa')), DropdownMenuItem(value: 'NG', child: Text('🇳🇬 Nigeria')),
        ], onChanged: (v) { if (v != null) setState(() => _country = v); }),
        const SizedBox(height: 24),
        FilledButton.icon(onPressed: _loading ? null : () async {
          setState(() => _loading = true);
          await ref.read(authRepositoryProvider).activateRole('service_provider', profileData: {'service_type': _serviceType, 'business_name': _nameCtrl.text, 'location': _locationCtrl.text, 'country_code': _country});
          if (mounted) context.go('/home');
        }, icon: const Icon(Icons.check), label: const Text('Start Offering Services'), style: FilledButton.styleFrom(padding: const EdgeInsets.all(16))),
      ]))),
    );
  }
}