import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';

class OnboardingCreatorScreen extends ConsumerStatefulWidget {
  const OnboardingCreatorScreen({super.key});
  @override ConsumerState<OnboardingCreatorScreen> createState() => _OnboardingCreatorScreenState();
}

class _OnboardingCreatorScreenState extends ConsumerState<OnboardingCreatorScreen> {
  final _nameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  String _category = 'general';
  String _country = 'KE';
  bool _loading = false;
  @override void dispose() { _nameCtrl.dispose(); _bioCtrl.dispose(); super.dispose(); }

  static const _categories = ['general', 'fashion', 'electronics', 'food', 'crafts', 'beauty', 'fitness', 'gaming', 'music', 'art'];

  @override Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Create Content'), centerTitle: true),
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.videocam, size: 48, color: Colors.pink),
        const SizedBox(height: 16),
        Text('Sell through videos & live', style: t.textTheme.titleLarge, textAlign: TextAlign.center),
        Text('Set up your creator storefront', style: t.textTheme.bodySmall?.copyWith(color: Colors.grey), textAlign: TextAlign.center),
        const SizedBox(height: 24),
        TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Creator Name', hintText: 'Your Name or Brand', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(value: _category, decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder(), prefixIcon: Icon(Icons.category)), items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c.replaceFirstMapped(RegExp(r'\b\w'), (m) => m.group(0)!.toUpperCase())))).toList(), onChanged: (v) { if (v != null) setState(() => _category = v); }),
        const SizedBox(height: 12),
        TextField(controller: _bioCtrl, decoration: const InputDecoration(labelText: 'Short Bio', hintText: 'I sell handmade crafts from Malawi', border: OutlineInputBorder(), prefixIcon: Icon(Icons.edit)), maxLines: 2),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(value: _country, decoration: const InputDecoration(labelText: 'Country', border: OutlineInputBorder()), items: const [
          DropdownMenuItem(value: 'KE', child: Text('🇰🇪 Kenya')), DropdownMenuItem(value: 'MW', child: Text('🇲🇼 Malawi')),
          DropdownMenuItem(value: 'UG', child: Text('🇺🇬 Uganda')), DropdownMenuItem(value: 'TZ', child: Text('🇹🇿 Tanzania')),
        ], onChanged: (v) { if (v != null) setState(() => _country = v); }),
        const SizedBox(height: 24),
        FilledButton.icon(onPressed: _loading ? null : () async {
          setState(() => _loading = true);
          final repo = ref.read(authRepositoryProvider);
          await repo.activateRole('creator', profileData: {'category': _category, 'bio': _bioCtrl.text, 'country_code': _country});
          if (mounted) context.go('/home');
        }, icon: const Icon(Icons.check), label: const Text('Start Creating'), style: FilledButton.styleFrom(padding: const EdgeInsets.all(16))),
      ]))),
    );
  }
}