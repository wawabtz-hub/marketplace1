import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Community moderation state (user flagging)
class CommunityModerationState {
  final List<Map<String, dynamic>> flaggedProducts;
  final int helpfulFlags;
  final int incorrectFlags;
  final bool isSubmitting;
  final String? error;

  const CommunityModerationState({
    this.flaggedProducts = const [],
    this.helpfulFlags = 0,
    this.incorrectFlags = 0,
    this.isSubmitting = false,
    this.error,
  });

  CommunityModerationState copyWith({
    List<Map<String, dynamic>>? flaggedProducts,
    int? helpfulFlags,
    int? incorrectFlags,
    bool? isSubmitting,
    String? error,
    bool clearError = false,
  }) {
    return CommunityModerationState(
      flaggedProducts: flaggedProducts ?? this.flaggedProducts,
      helpfulFlags: helpfulFlags ?? this.helpfulFlags,
      incorrectFlags: incorrectFlags ?? this.incorrectFlags,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: clearError ? null : (error ?? this.error),
    );
  }

  int get communityReputation => 
    helpfulFlags > 0 ? ((helpfulFlags / (helpfulFlags + incorrectFlags)) * 100).round() : 0;

  bool get hasTrustedFlaggerBadge => communityReputation >= 90 && helpfulFlags >= 10;
}

class CommunityModerationNotifier extends StateNotifier<CommunityModerationState> {
  CommunityModerationNotifier() : super(const CommunityModerationState());

  Future<void> flagProduct({
    required String productId,
    required String reason,
    String? description,
  }) async {
    state = state.copyWith(isSubmitting: true, error: null, clearError: true);
    try {
      // TODO: Submit to Supabase
      final flagged = List<Map<String, dynamic>>.from(state.flaggedProducts);
      flagged.add({
        'productId': productId,
        'reason': reason,
        'description': description,
        'timestamp': DateTime.now().toIso8601String(),
        'status': 'pending',
      });
      state = state.copyWith(
        flaggedProducts: flagged,
        helpfulFlags: state.helpfulFlags + 1,
        isSubmitting: false,
      );
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: e.toString());
    }
  }

  List<String> getFlagReasons() => const [
    'fake_scam',
    'already_sold',
    'wrong_category',
    'stock_photo',
    'prohibited',
    'spam',
  ];

  String getFlagLabel(String reason) {
    const labels = {
      'fake_scam': 'Fake / scam',
      'already_sold': 'Already sold',
      'wrong_category': 'Wrong category',
      'stock_photo': 'Stock photo (not real)',
      'prohibited': 'Prohibited item',
      'spam': 'Spam',
    };
    return labels[reason] ?? reason;
  }

  String getThresholdAction(int flagCount) {
    if (flagCount >= 10) return 'Auto-deleted, seller warning';
    if (flagCount >= 5) return 'Auto-hidden pending review';
    if (flagCount >= 3) return 'Flagged for admin review';
    return '';
  }
}

final communityModerationProvider =
    StateNotifierProvider<CommunityModerationNotifier, CommunityModerationState>(
  (ref) => CommunityModerationNotifier(),
);