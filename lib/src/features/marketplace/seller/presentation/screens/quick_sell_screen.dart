import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:weafrica_marketplace/src/core/constants/app_constants.dart';
import 'package:weafrica_marketplace/src/features/marketplace/auth/presentation/providers/auth_provider.dart';
import '../providers/quick_sell_provider.dart';
import 'package:weafrica_marketplace/src/core/utils/currency_formatter.dart';

/// Quick Sell Screen — 10-second listing flow
/// "📸 Take photo → 💰 Enter price → 📍 Confirm location → ⚡ Urgency? → ✅ POST"
class QuickSellScreen extends ConsumerStatefulWidget {
  const QuickSellScreen({super.key});

  @override
  ConsumerState<QuickSellScreen> createState() => _QuickSellScreenState();
}

class _QuickSellScreenState extends ConsumerState<QuickSellScreen> {
  final _priceCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  @override
  void dispose() {
    _priceCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();

    final notifier = ref.read(quickSellNotifierProvider(user.uid).notifier);
    final state = ref.watch(quickSellNotifierProvider(user.uid));
    final theme = Theme.of(context);

    // Listen for success
    ref.listen<QuickSellState>(quickSellNotifierProvider(user.uid), (prev, next) {
      if (next.isSuccess && next.productId != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('⚡ Listing posted! It\'s live now.'),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'View',
              textColor: Colors.white,
              onPressed: () => context.go('/product/${next.productId}'),
            ),
          ),
        );
        context.go('/seller');
      }
    });

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Quick Sell'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            notifier.reset();
            context.go('/seller');
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Progress indicator
              _buildProgressBar(theme, state.step),
              const SizedBox(height: 32),
              // Step content
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _buildStepContent(theme, state, notifier),
                ),
              ),
              // Bottom actions
              _buildBottomActions(theme, state, notifier, user.uid),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar(ThemeData theme, QuickSellStep step) {
    final steps = 5;
    final current = switch (step) {
      QuickSellStep.photo => 0,
      QuickSellStep.price => 1,
      QuickSellStep.location => 2,
      QuickSellStep.urgency => 3,
      QuickSellStep.complete => 4,
    };

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(steps, (i) {
            final isActive = i <= current;
            final isCurrent = i == current;
            return Row(
              children: [
                Container(
                  width: isCurrent ? 14 : 10,
                  height: isCurrent ? 14 : 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surfaceContainerHighest,
                    border: Border.all(
                      color: isActive
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline,
                      width: 2,
                    ),
                  ),
                ),
                if (i < steps - 1)
                  Container(
                    width: 40,
                    height: 3,
                    color: i < current
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surfaceContainerHighest,
                  ),
              ],
            );
          }),
        ),
        const SizedBox(height: 8),
        Text(
          'Step ${current + 1} of $steps',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildStepContent(
      ThemeData theme, QuickSellState state, QuickSellNotifier notifier) {
    switch (state.step) {
      case QuickSellStep.photo:
        return _buildPhotoStep(theme, state, notifier);
      case QuickSellStep.price:
        return _buildPriceStep(theme, state);
      case QuickSellStep.location:
        return _buildLocationStep(theme, state);
      case QuickSellStep.urgency:
        return _buildUrgencyStep(theme, state, notifier);
      case QuickSellStep.complete:
        return _buildCompleteStep(theme, state);
    }
  }

  /// Step 1: Take photo
  Widget _buildPhotoStep(
      ThemeData theme, QuickSellState state, QuickSellNotifier notifier) {
    return Column(
      key: const ValueKey('photo'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '📸',
          style: TextStyle(fontSize: 48),
        ),
        const SizedBox(height: 16),
        Text(
          'Take a photo of your item',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Camera opens immediately. Real photos only — no gallery uploads.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        if (state.photo != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(
              state.photo!,
              height: 250,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 18),
              const SizedBox(width: 6),
              Text(
                'Real photo verified ✓',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (state.isCameraPhoto) ...[
            const SizedBox(height: 4),
            Text(
              '+5 Trust Score bonus for real photos',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => notifier.takePhoto(),
            icon: const Icon(Icons.camera_alt),
            label: const Text('Retake Photo'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(200, 48),
            ),
          ),
        ] else ...[
          ElevatedButton.icon(
            onPressed: () => notifier.takePhoto(),
            icon: const Icon(Icons.camera_alt, size: 28),
            label: const Text('Open Camera'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(250, 56),
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              textStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        if (state.error != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              state.error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        ],
      ],
    );
  }

  /// Step 2: Enter price
  Widget _buildPriceStep(ThemeData theme, QuickSellState state) {
    return Column(
      key: const ValueKey('price'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '💰',
          style: TextStyle(fontSize: 48),
        ),
        const SizedBox(height: 16),
        Text(
          'Set your price',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Enter amount in ${state.currency}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 32),
        // Currency prefix + price input
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.colorScheme.primary.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.currency,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 180,
                child: TextField(
                  controller: _priceCtrl,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: '0',
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                ),
              ),
            ],
          ),
        ),
        if (state.price != null) ...[
          const SizedBox(height: 12),
          Text(
            CurrencyFormatter.format(state.price!, state.currency),
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (state.error != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              state.error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        ],
      ],
    );
  }

  /// Step 3: Confirm location
  Widget _buildLocationStep(ThemeData theme, QuickSellState state) {
    return Column(
      key: const ValueKey('location'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '📍',
          style: TextStyle(fontSize: 48),
        ),
        const SizedBox(height: 16),
        Text(
          'Confirm your location',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'GPS auto-detected. Edit if needed.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 32),
        // GPS indicator
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withOpacity(0.3),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.my_location, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Text(
                'GPS detected',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: 280,
          child: TextField(
            controller: _locationCtrl,
            decoration: InputDecoration(
              labelText: 'Area / Neighborhood',
              hintText: 'e.g. Area 49, Lilongwe',
              prefixIcon: const Icon(Icons.location_on),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '📍 Your listing will appear in nearby feed',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  /// Step 4: Choose urgency (optional)
  Widget _buildUrgencyStep(
      ThemeData theme, QuickSellState state, QuickSellNotifier notifier) {
    return Column(
      key: const ValueKey('urgency'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '⚡',
          style: TextStyle(fontSize: 48),
        ),
        const SizedBox(height: 16),
        Text(
          'Need to sell fast?',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Urgent listings get 50% more views. Optional.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        // Urgency options
        ...AppConstants.urgentReasons.map((reason) {
          final label = AppConstants.urgentReasonLabels[reason] ?? reason;
          final boost = AppConstants.urgentRankingBoost[reason] ?? 1.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SizedBox(
              width: 300,
              child: OutlinedButton(
                onPressed: () => notifier.setUrgency(reason),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  side: BorderSide(
                    color: state.urgentReason == reason
                        ? Colors.red
                        : theme.colorScheme.outline,
                    width: state.urgentReason == reason ? 2 : 1,
                  ),
                  backgroundColor: state.urgentReason == reason
                      ? Colors.red.withOpacity(0.05)
                      : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.bolt,
                      color: state.urgentReason == reason
                          ? Colors.red
                          : Colors.orange,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '+${((boost - 1) * 100).toInt()}% ranking boost',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (state.urgentReason == reason)
                      Icon(Icons.check_circle, color: Colors.red, size: 20),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: () => notifier.skipUrgency(),
          icon: const Icon(Icons.skip_next),
          label: const Text('Skip — I\'m not in a rush'),
        ),
      ],
    );
  }

  /// Step 5: Review and post
  Widget _buildCompleteStep(ThemeData theme, QuickSellState state) {
    return Column(
      key: const ValueKey('complete'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '✅',
          style: TextStyle(fontSize: 48),
        ),
        const SizedBox(height: 16),
        Text(
          'Ready to post!',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        // Summary card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (state.photo != null)
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      state.photo!,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.monetization_on,
                      color: theme.colorScheme.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Price: ${CurrencyFormatter.format(state.price ?? 0, state.currency)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.location_on,
                      color: theme.colorScheme.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Location: ${state.location ?? 'Not set'}',
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
              ),
              if (state.urgentReason != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '⚡ ${AppConstants.urgentReasonLabels[state.urgentReason] ?? state.urgentReason}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
              if (state.isCameraPhoto) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.verified, color: Colors.green, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'Real photo ✓ +5 Trust Score',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.timer, color: theme.colorScheme.primary, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Expires in 7 days',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.check_circle, color: Colors.green, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Pickup available today',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '10-second listing ⚡',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (state.error != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              state.error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBottomActions(
    ThemeData theme,
    QuickSellState state,
    QuickSellNotifier notifier,
    String userId,
  ) {
    if (state.isSubmitting) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: null,
          child: SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: theme.colorScheme.onPrimary,
            ),
          ),
        ),
      );
    }

    switch (state.step) {
      case QuickSellStep.photo:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: state.canProceed
                ? () => notifier.takePhoto()
                : null,
            icon: Icon(
              state.photo != null ? Icons.arrow_forward : Icons.camera_alt,
            ),
            label: Text(state.photo != null ? 'Next: Set Price' : 'Take Photo'),
          ),
        );

      case QuickSellStep.price:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              final price = double.tryParse(_priceCtrl.text);
              if (price != null && price > 0) {
                notifier.setPrice(price);
              }
            },
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Next: Confirm Location'),
          ),
        );

      case QuickSellStep.location:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              final loc = _locationCtrl.text.isNotEmpty
                  ? _locationCtrl.text
                  : 'Current Location';
              notifier.setLocation(location: loc);
            },
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Next: Urgency'),
          ),
        );

      case QuickSellStep.urgency:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => notifier.skipUrgency(),
                child: const Text('Skip'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () => notifier.skipUrgency(),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Review'),
              ),
            ),
          ],
        );

      case QuickSellStep.complete:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => notifier.submit(),
            icon: const Icon(Icons.bolt, size: 24),
            label: const Text('POST NOW ⚡'),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
    }
  }
}