import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Market insights state for seller heat map
class MarketInsightsState {
  final List<Map<String, dynamic>> hotZones;
  final List<Map<String, dynamic>> trendingCategories;
  final Map<String, dynamic>? productInsight;
  final bool isLoading;
  final String? error;

  const MarketInsightsState({
    this.hotZones = const [],
    this.trendingCategories = const [],
    this.productInsight,
    this.isLoading = false,
    this.error,
  });

  MarketInsightsState copyWith({
    List<Map<String, dynamic>>? hotZones,
    List<Map<String, dynamic>>? trendingCategories,
    Map<String, dynamic>? productInsight,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return MarketInsightsState(
      hotZones: hotZones ?? this.hotZones,
      trendingCategories: trendingCategories ?? this.trendingCategories,
      productInsight: productInsight ?? this.productInsight,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class MarketInsightsNotifier extends StateNotifier<MarketInsightsState> {
  MarketInsightsNotifier() : super(const MarketInsightsState());

  void loadInsights({String country = 'MW', String area = 'Area 49'}) {
    state = state.copyWith(isLoading: true);

    // Mock hot zones
    final hotZones = [
      {
        'area': 'Area 49',
        'category': 'Phones & Tablets',
        'count': 23,
        'emoji': '📱',
      },
      {
        'area': 'Area 25',
        'category': 'Furniture',
        'count': 12,
        'emoji': '🪑',
      },
      {
        'area': 'City Centre',
        'category': 'Vehicles',
        'count': 8,
        'emoji': '🚗',
      },
    ];

    // Mock trending categories
    final trending = [
      {
        'category': 'Phones & Tablets',
        'demand_change': 23.0,
        'best_time': '6-8 PM',
        'avg_price': 380000,
        'price_change': -5.0,
        'view_multiplier': 3.0,
      },
      {
        'category': 'Furniture',
        'demand_change': 12.0,
        'best_time': '10 AM-2 PM',
        'avg_price': 180000,
        'price_change': 2.0,
        'view_multiplier': 1.5,
      },
      {
        'category': 'Vehicles',
        'demand_change': -8.0,
        'best_time': 'Weekends',
        'avg_price': 2500000,
        'price_change': -3.0,
        'view_multiplier': 1.0,
      },
    ];

    // Product-specific insight for an iPhone 12
    final productInsight = {
      'name': 'iPhone 12',
      'your_price': 350000,
      'market_avg': 340000,
      'market_lowest': 310000,
      'nearby_demand': 45,
      'suggestion': 'Lower to MWK 340k for faster sale',
      'search_terms': ['iPhone'],
    };

    state = state.copyWith(
      hotZones: hotZones,
      trendingCategories: trending,
      productInsight: productInsight,
      isLoading: false,
    );
  }
}

final marketInsightsProvider =
    StateNotifierProvider<MarketInsightsNotifier, MarketInsightsState>(
  (ref) => MarketInsightsNotifier(),
);