import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';

class OnboardingDriverScreen extends ConsumerStatefulWidget {
  const OnboardingDriverScreen({super.key});
  @override ConsumerState<OnboardingDriverScreen> createState() => _OnboardingDriverScreenState();
}

class _OnboardingDriverScreenState extends ConsumerState<OnboardingDriverScreen> {
  final _nameCtrl = TextEditingController();
  String _vehicle = 'motorcycle';
  String _country = 'KE';
  bool _loading = false;
  @override void dispose() { _nameCtrl.dispose(); super.dispose(); }

  @override Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Become a Driver'), centerTitle: true),
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.local_shipping, size: 48, color: Colors.brown),
        const SizedBox(height: 16),
        Text('Deliver with WeAfrica', style: t.textTheme.titleLarge, textAlign: TextAlign.center),
        Text('Upload documents later for verification', style: t.textTheme.bodySmall?.copyWith(color: Colors.grey), textAlign: TextAlign.center),
        const SizedBox(height: 24),
        TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Full Name', hintText: 'John Doe', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(value: _vehicle, decoration: const InputDecoration(labelText: 'Vehicle Type', border: OutlineInputBorder(), prefixIcon: Icon(Icons.directions_car)), items: const [
          DropdownMenuItem(value: 'motorcycle', child: Text('🏍️ Motorcycle')),
          DropdownMenuItem(value: 'car', child: Text('🚗 Car')),
          DropdownMenuItem(value: 'van', child: Text('🚐 Van')),
          DropdownMenuItem(value: 'truck', child: Text('🚛 Truck')),
          DropdownMenuItem(value: 'bicycle', child: Text('🚲 Bicycle')),
        ], onChanged: (v) { if (v != null) setState(() => _vehicle = v); }),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(value: _country, decoration: const InputDecoration(labelText: 'Country', border: OutlineInputBorder()), items: const [
          DropdownMenuItem(value: 'KE', child: Text('🇰🇪 Kenya')), DropdownMenuItem(value: 'MW', child: Text('🇲🇼 Malawi')),
          DropdownMenuItem(value: 'UG', child: Text('🇺🇬 Uganda')), DropdownMenuItem(value: 'TZ', child: Text('🇹🇿 Tanzania')),
        ], onChanged: (v) { if (v != null) setState(() => _country = v); }),
        const SizedBox(height: 24),
        FilledButton.icon(onPressed: _loading ? null : () async {
          setState(() => _loading = true);
          final repo = ref.read(authRepositoryProvider);
          await repo.activateRole('driver', profileData: {'vehicle_type': _vehicle, 'display_name': _nameCtrl.text, 'country_code': _country});
          await repo.updateProfile(countryCode: _country);
          if (mounted) context.go('/home');
        }, icon: const Icon(Icons.check), label: const Text('Start Driving'), style: FilledButton.styleFrom(padding: const EdgeInsets.all(16))),
      ]))),
    );
  }
}