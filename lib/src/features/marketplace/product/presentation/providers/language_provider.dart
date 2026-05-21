import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weafrica_marketplace/src/core/constants/app_constants.dart';

/// Language provider for multi-language support
final languageProvider = StateNotifierProvider<LanguageNotifier, Locale>((ref) {
  return LanguageNotifier();
});

class LanguageNotifier extends StateNotifier<Locale> {
  LanguageNotifier() : super(const Locale('en'));

  void setLanguage(String code) {
    state = Locale(code);
  }

  String get currentCode => state.languageCode;

  String get currentName =>
      AppConstants.supportedLanguages[state.languageCode] ?? 'English';

  bool get isEnglish => state.languageCode == 'en';
  bool get isChichewa => state.languageCode == 'ny';
  bool get isSwahili => state.languageCode == 'sw';
}

/// Translations map — all UI strings in supported languages
class AppTranslations {
  const AppTranslations._();

  static final Map<String, Map<String, String>> _strings = {
    'en': {
      'app_tagline': 'Fastest local marketplace in Africa',
      'sell': 'Sell',
      'buy': 'Buy',
      'nearby': 'Nearby',
      'urgent': 'Urgent',
      'available_now': 'Available now',
      'trust_score': 'Trust Score',
      'quick_sell': 'Quick Sell',
      'chat': 'Chat',
      'home': 'Home',
      'explore': 'Explore',
      'cart': 'Cart',
      'profile': 'Profile',
      'search': 'Search',
      'voice_search': 'Voice search',
      'take_photo': 'Take Photo',
      'set_price': 'Set Price',
      'confirm_location': 'Confirm Location',
      'urgency': 'Urgency',
      'post': 'Post',
      'skip': 'Skip',
      'next': 'Next',
      'back': 'Back',
      'voice_note': 'Voice note',
      'hold_to_record': 'Hold to record',
      'price_offer': 'Price Offer',
      'accept': 'Accept',
      'location_shared': 'Location shared',
      'online': 'Online',
      'offline': 'Offline',
      'just_sold': 'Just Sold',
      'trending': 'Trending',
      'filter': 'Filter',
      'see_all': 'See all',
      'post_now': 'POST NOW',
      'draft_saved': 'Draft saved offline',
      'lightweight_mode': 'Lightweight mode',
      'data_saved': 'Data saved',
      'messages': 'Messages',
      'notifications': 'Notifications',
      'safe_meetup': 'Safe meetup',
      'delivery_risk': 'Delivery risk',
      'high': 'High',
      'medium': 'Medium',
      'low': 'Low',
      'pickup_only': 'Pickup only',
      'seller_online': 'Seller online',
      'lowest_price': 'Lowest price',
      'in_area': 'in area',
    },
    'ny': {
      'app_tagline': 'Msika wothamanga kwambiri ku Africa',
      'sell': 'Gulitsani',
      'buy': 'Gulani',
      'nearby': 'Pafupi',
      'urgent': 'Mwachangu',
      'available_now': 'Kupezeka tsopano',
      'trust_score': 'Chizindikiro Chodalirika',
      'quick_sell': 'Gulitsani Mwachangu',
      'chat': 'Chezani',
      'home': 'Kunyumba',
      'explore': 'Fufuzani',
      'cart': 'Ngolo',
      'profile': 'Mbiri',
      'search': 'Fufuzani',
      'voice_search': 'Fufuzani ndi mawu',
      'take_photo': 'Jambulani',
      'set_price': 'Lembani mtengo',
      'confirm_location': 'Tsimikizani malo',
      'urgency': 'Mwachangu',
      'post': 'Tumizani',
      'skip': 'Dutsani',
      'next': 'Patsogolo',
      'back': 'Mmbuyo',
      'voice_note': 'Mawu',
      'hold_to_record': 'Gwirani kuti mujambule',
      'price_offer': 'Mtengo wopereka',
      'accept': 'Vomerezani',
      'location_shared': 'Malo agawidwa',
      'online': 'Pano',
      'offline': 'Palibe',
      'just_sold': 'Zangogulitsidwa',
      'trending': 'Zotchuka',
      'filter': 'Sefani',
      'see_all': 'Onani zonse',
      'post_now': 'TUMIZANI TSOPANO',
      'draft_saved': 'Zasungidwa popanda intaneti',
      'lightweight_mode': 'Mawonekedwe ochepera',
      'data_saved': 'Data yasungidwa',
      'messages': 'Mauthenga',
      'notifications': 'Zidziwitso',
      'safe_meetup': 'Malo otetezeka',
      'delivery_risk': 'Chiwopsezo chobweletsa',
      'high': 'Chokwera',
      'medium': 'Chapakati',
      'low': 'Chochepa',
      'pickup_only': 'Mungotenga',
      'seller_online': 'Wogulitsa alipo',
      'lowest_price': 'Mtengo wotsika',
      'in_area': 'mderali',
    },
  };

  static String tr(String key, {String language = 'en'}) {
    final lang = _strings[language] ?? _strings['en']!;
    return lang[key] ?? _strings['en']![key] ?? key;
  }
}

/// Provider for current translations
final appTranslationsProvider = Provider<Map<String, String>>((ref) {
  final locale = ref.watch(languageProvider);
  return AppTranslations._strings[locale.languageCode] ??
      AppTranslations._strings['en']!;
});