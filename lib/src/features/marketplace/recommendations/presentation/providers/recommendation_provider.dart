import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weafrica_marketplace/src/core/network/supabase_database_datasource.dart';
import 'package:weafrica_marketplace/src/features/marketplace/product/domain/entities/product.dart';
import 'package:weafrica_marketplace/src/features/marketplace/product/presentation/providers/product_provider.dart';
import '../../data/recommendation_datasource.dart';
import '../../domain/entities/interest_profile.dart';
import '../../domain/entities/user_activity.dart';
import '../../domain/recommendation_service.dart';

// ── Datasource & Service ──────────────────────────────────────────

final recommendationDatasourceProvider = Provider<RecommendationDatasource>((ref) {
  final db = SupabaseDatabaseDataSource(dio: Dio());
  return SupabaseRecommendationDatasource(db);
});

final recommendationServiceProvider = Provider<RecommendationService>((ref) {
  final ds = ref.read(recommendationDatasourceProvider);
  return RecommendationService(ds);
});

// ── Recommendation State ──────────────────────────────────────────

class RecommendationState {
  final List<Product> trendingProducts;
  final List<Product> recommendedForYou;
  final List<Product> similarItems;
  final Map<String, List<Product>> crossCategoryRecs;
  final bool isLoading;
  final String? error;

  const RecommendationState({
    this.trendingProducts = const [],
    this.recommendedForYou = const [],
    this.similarItems = const [],
    this.crossCategoryRecs = const {},
    this.isLoading = false,
    this.error,
  });

  RecommendationState copyWith({
    List<Product>? trendingProducts,
    List<Product>? recommendedForYou,
    List<Product>? similarItems,
    Map<String, List<Product>>? crossCategoryRecs,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return RecommendationState(
      trendingProducts: trendingProducts ?? this.trendingProducts,
      recommendedForYou: recommendedForYou ?? this.recommendedForYou,
      similarItems: similarItems ?? this.similarItems,
      crossCategoryRecs: crossCategoryRecs ?? this.crossCategoryRecs,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

// ── Notifier ──────────────────────────────────────────────────────

class RecommendationNotifier extends StateNotifier<RecommendationState> {
  final RecommendationService _service;
  final Ref _ref;

  RecommendationNotifier(this._service, this._ref)
      : super(const RecommendationState());

  Future<List<Product>> _fetchProducts(List<String> ids) async {
    if (ids.isEmpty) return [];
    final repo = _ref.read(productRepositoryProvider);
    try {
      // Fetch each product by ID (repository doesn't have batch fetch yet)
      final results = await Future.wait(
        ids.map((id) => repo.getProductById(id)),
      );
      return results.whereType<Product>().toList();
    } catch (_) {
      return [];
    }
  }

  /// Load trending items for the homepage
  Future<void> loadTrending() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final trending = await _service.getRecommendations(
        userId: 'anonymous',
        section: RecommendationSection.homeFeed,
        targetType: 'product',
        productFetcher: _fetchProducts,
      );
      state = state.copyWith(trendingProducts: trending, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Load personalized recommendations for logged-in user
  Future<void> loadForYou(String userId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final recs = await _service.getRecommendations(
        userId: userId,
        section: RecommendationSection.homeFeed,
        targetType: 'product',
        productFetcher: _fetchProducts,
      );
      state = state.copyWith(recommendedForYou: recs, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Load similar items for a listing detail
  Future<void> loadSimilar(String targetId, String targetType) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final similar = await _service.getSimilarItems(
        targetId: targetId,
        targetType: targetType,
        productFetcher: _fetchProducts,
      );
      state = state.copyWith(similarItems: similar, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Load cross-category recommendations
  Future<void> loadCrossCategory(String userId, String sourceCategory) async {
    try {
      final cross = await _service.getCrossCategoryRecommendations(
        userId: userId,
        sourceCategory: sourceCategory,
        productFetcher: _fetchProducts,
      );
      state = state.copyWith(crossCategoryRecs: cross);
    } catch (_) {
      // Silently fail — cross-category recs are non-critical
    }
  }

  /// Track a user action
  Future<void> track({
    required String userId,
    required ActivityType activityType,
    required TargetType targetType,
    String? targetId,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      await _service.track(
        userId: userId,
        activityType: activityType,
        targetType: targetType,
        targetId: targetId,
        metadata: metadata,
      );
    } catch (_) {
      // Tracking failures should never break the UI
    }
  }
}

// ── Providers ─────────────────────────────────────────────────────

final recommendationProvider = StateNotifierProvider.autoDispose<
    RecommendationNotifier, RecommendationState>(
  (ref) {
    final service = ref.read(recommendationServiceProvider);
    return RecommendationNotifier(service, ref);
  },
);