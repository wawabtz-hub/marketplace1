import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:weafrica_marketplace/src/features/marketplace/auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/boost.dart';
import '../providers/boost_provider.dart';
import 'package:weafrica_marketplace/src/shared_widgets/loading_button.dart';

class BoostScreen extends ConsumerStatefulWidget {
  final BoostTargetType targetType;
  final String targetId;
  final String targetName;

  const BoostScreen({
    super.key,
    required this.targetType,
    required this.targetId,
    required this.targetName,
  });

  @override
  ConsumerState<BoostScreen> createState() => _BoostScreenState();
}

class _BoostScreenState extends ConsumerState<BoostScreen> {
  final _phoneCtrl = TextEditingController();
  String? _error;
  bool _showPhoneField = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final boostState = ref.watch(boostNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Boost Listing'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Header
          Icon(Icons.trending_up, size: 48, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            'Boost "${widget.targetName}"',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Get more visibility for your ${widget.targetType.displayName}',
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Boost packages
          ...BoostPackage.values.map((pkg) => _packageCard(theme, pkg, boostState)),

          const SizedBox(height: 16),

          // Phone input (shown after package selection)
          if (_showPhoneField) ...[
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Mobile Money Phone Number',
                hintText: '+265 88 123 4567',
                prefixIcon: const Icon(Icons.phone_android),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                helperText: user?.phoneNumber.isNotEmpty == true
                    ? 'Using: ${user?.phoneNumber}'
                    : null,
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Error
          if (_error != null || boostState.error != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _error ?? boostState.error ?? '',
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),

          // Pay button
          if (boostState.selectedPackage != null)
            LoadingButton(
              isLoading: boostState.isProcessing,
              onPressed: () => _purchase(boostState.selectedPackage!, user?.uid ?? ''),
              label: 'Boost for ${boostState.selectedPackage!.displayAmount}',
              icon: Icons.bolt,
            ),

          // Success state
          if (boostState.isComplete) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 32),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Boost activated! Your listing is now featured.',
                      style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.pop(),
              child: const Text('Back to Listing'),
            ),
          ],

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _packageCard(ThemeData theme, BoostPackage pkg, BoostState boostState) {
    final isSelected = boostState.selectedPackage == pkg;
    final isProcessing = boostState.isProcessing;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? theme.colorScheme.primary : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: isProcessing ? null : () => _selectPackage(pkg),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Package icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme.colorScheme.primaryContainer
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  pkg == BoostPackage.mega
                      ? Icons.whatshot
                      : pkg == BoostPackage.premium
                          ? Icons.star
                          : pkg == BoostPackage.popular
                              ? Icons.trending_up
                              : Icons.bolt,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : Colors.grey.shade700,
                ),
              ),
              const SizedBox(width: 16),
              // Package info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          pkg.label,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 8),
                          Icon(Icons.check_circle,
                              color: theme.colorScheme.primary, size: 18),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(pkg.description,
                        style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
                    const SizedBox(height: 2),
                    Text(
                      '${pkg.displayDuration} • ${pkg.displayAmount}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              // Radio indicator
              Icon(
                isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: isSelected ? theme.colorScheme.primary : Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectPackage(BoostPackage pkg) {
    ref.read(boostNotifierProvider.notifier).selectPackage(pkg);
    setState(() {
      _showPhoneField = true;
      _error = null;
    });
  }

  Future<void> _purchase(BoostPackage pkg, String userId) async {
    final phone = _phoneCtrl.text.trim();
    final user = ref.read(currentUserProvider);
    final effectivePhone = phone.isNotEmpty ? phone : (user?.phoneNumber ?? '');

    if (effectivePhone.isEmpty && userId.isEmpty) {
      setState(() => _error = 'Please enter your mobile money number');
      return;
    }

    setState(() => _error = null);

    await ref.read(boostNotifierProvider.notifier).purchaseBoost(
          userId: userId,
          targetType: widget.targetType,
          targetId: widget.targetId,
          pkg: pkg,
          phoneNumber: effectivePhone,
        );

    // Refresh active boosts
    ref.invalidate(activeBoostsProvider);
    ref.invalidate(boostedTargetsProvider);
  }
}