import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/constants/app_constants.dart';
import 'features/marketplace/auth/presentation/providers/auth_provider.dart';
import 'features/marketplace/admin/presentation/screens/admin_dashboard_screen.dart';
import 'features/marketplace/auth/presentation/screens/login_screen.dart';
import 'features/marketplace/auth/presentation/screens/signup_screen.dart';
import 'features/marketplace/auth/presentation/screens/role_selection_screen.dart';
import 'features/marketplace/auth/presentation/screens/onboarding_seller_screen.dart';
import 'features/marketplace/auth/presentation/screens/onboarding_employer_screen.dart';
import 'features/marketplace/auth/presentation/screens/onboarding_job_seeker_screen.dart';
import 'features/marketplace/auth/presentation/screens/onboarding_service_screen.dart';
import 'features/marketplace/auth/presentation/screens/onboarding_driver_screen.dart';
import 'features/marketplace/auth/presentation/screens/onboarding_creator_screen.dart';
import 'features/marketplace/auth/presentation/screens/profile_screen.dart';
import 'features/marketplace/auth/presentation/screens/settings_screen.dart';
import 'features/marketplace/auth/presentation/screens/trust/id_verification_screen.dart';
import 'features/marketplace/auth/presentation/screens/trust/business_verification_screen.dart';
import 'features/marketplace/auth/presentation/screens/trust/profile_photo_screen.dart';
import 'features/marketplace/auth/presentation/screens/settings_pages/privacy_security_screen.dart';
import 'features/marketplace/auth/presentation/screens/settings_pages/help_support_screen.dart';
import 'features/marketplace/auth/presentation/screens/settings_pages/about_weafrica_screen.dart';
import 'features/marketplace/auth/presentation/screens/settings_pages/terms_of_service_screen.dart';
import 'features/marketplace/auth/presentation/screens/settings_pages/privacy_policy_screen.dart';
import 'features/marketplace/auth/presentation/screens/settings_pages/delete_account_screen.dart';
import 'features/marketplace/auth/presentation/screens/settings_pages/location_settings_screen.dart';
import 'features/marketplace/boost/presentation/screens/boost_screen.dart';
import 'features/marketplace/boost/domain/entities/boost.dart';

import 'features/marketplace/buyer/presentation/screens/buyer_home_screen.dart';
import 'features/marketplace/seller/presentation/screens/seller_dashboard.dart';
import 'features/marketplace/seller/presentation/screens/add_product_screen.dart';
import 'features/marketplace/seller/presentation/screens/quick_sell_screen.dart';
import 'features/marketplace/product/presentation/screens/chat_screen.dart';
import 'features/marketplace/product/presentation/screens/product_detail_screen.dart';
import 'features/marketplace/product/presentation/screens/vehicles_screen.dart';
import 'features/marketplace/product/presentation/screens/property_screen.dart';
import 'features/marketplace/product/presentation/screens/services_screen.dart';
import 'features/marketplace/product/presentation/screens/phones_tablets_screen.dart';
import 'features/marketplace/product/presentation/screens/baby_kids_screen.dart';
import 'features/marketplace/product/presentation/screens/home_garden_screen.dart';
import 'features/marketplace/product/presentation/screens/health_beauty_screen.dart';
import 'features/marketplace/product/presentation/screens/construction_screen.dart';
import 'features/marketplace/product/presentation/screens/events_screen.dart';
import 'features/marketplace/product/presentation/screens/pets_screen.dart';
import 'features/marketplace/product/presentation/screens/drivers_delivery_screen.dart';
import 'features/marketplace/product/presentation/screens/education_training_screen.dart';
import 'features/marketplace/product/presentation/screens/tourism_travel_screen.dart';
import 'features/marketplace/product/presentation/screens/wholesale_marketplace_screen.dart';
import 'features/marketplace/product/presentation/screens/local_manufacturers_screen.dart';
import 'features/marketplace/product/presentation/screens/creators_influencers_screen.dart';
import 'features/marketplace/product/presentation/screens/freelancers_screen.dart';
import 'features/marketplace/product/presentation/screens/mining_industrial_screen.dart';

import 'features/marketplace/product/presentation/screens/ngos_community_screen.dart';
import 'features/marketplace/product/presentation/screens/repairs_technicians_screen.dart';
import 'features/marketplace/product/presentation/screens/financial_services_screen.dart';

import 'features/marketplace/product/presentation/screens/electronics_screen.dart';
import 'features/marketplace/product/presentation/screens/fashion_screen.dart';
import 'features/marketplace/product/presentation/screens/b2b_screen.dart';
import 'features/marketplace/product/presentation/screens/agriculture_screen.dart';
import 'features/marketplace/cart/presentation/screens/cart_screen.dart';
import 'features/marketplace/checkout/presentation/screens/checkout_screen.dart';
import 'features/marketplace/checkout/presentation/screens/payment_screen.dart';
import 'features/marketplace/wallet/presentation/screens/wallet_screen.dart';
import 'features/marketplace/wallet/presentation/screens/seller_earnings_screen.dart';
import 'features/marketplace/wallet/presentation/screens/payment_methods_screen.dart';
import 'features/marketplace/wallet/presentation/screens/premium_trusted_screen.dart';
import 'features/marketplace/wallet/presentation/screens/withdraw_screen.dart';
import 'features/marketplace/orders/presentation/screens/orders_screen.dart';
import 'features/marketplace/saved/presentation/screens/saved_items_screen.dart';
import 'features/marketplace/reviews/presentation/screens/reviews_screen.dart';
import 'features/marketplace/notifications/presentation/screens/notifications_screen.dart';
import 'features/marketplace/jobs/presentation/screens/browse_jobs_screen.dart';
import 'features/marketplace/jobs/presentation/screens/employer_dashboard_screen.dart';
import 'features/marketplace/jobs/presentation/screens/post_job_screen.dart';
import 'features/marketplace/product/presentation/providers/language_provider.dart';
import 'theme.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  ref.watch(languageProvider); // keep locale alive

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isAuthenticated = authState.valueOrNull != null;
      final user = authState.valueOrNull;
      final location = state.matchedLocation;

      // Public routes (no auth required)
      const publicRoutes = [
        '/login',
        '/signup',
        '/language',
        '/terms-of-service',
        '/privacy-policy',
        '/delete-account',
        '/about-weafrica',
        '/help-support',
      ];
      if (publicRoutes.contains(location)) return null;

      // Quick sell accessible from anywhere (redirects if not auth, handled by screen)
      if (location == '/seller/quick-sell') return null;

      if (!isAuthenticated) return '/login';

      // Redirect role-based users from root only.
      // Admin must be checked before seller because admin canSell is true.
      if (location == '/') {
        if (user?.role.isAdmin ?? false) return '/admin';
        if (user?.role.canSell ?? false) return '/seller';
      }

      return null;
    },
    routes: [
      // ─── Auth ───
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (_, __) => const SignupScreen(),
      ),
      // ─── Profile ───
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (_, __) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (_, __) => const SettingsScreen(),
      ),

      GoRoute(
        path: '/id-verification',
        name: 'idVerification',
        builder: (_, __) => const IdVerificationScreen(),
      ),
      GoRoute(
        path: '/business-verification',
        name: 'businessVerification',
        builder: (_, __) => const BusinessVerificationScreen(),
      ),
      GoRoute(
        path: '/profile-photo',
        name: 'profilePhoto',
        builder: (_, __) => const ProfilePhotoScreen(),
      ),

      // ─── Role Selection ───
      GoRoute(
        path: '/role-selection',
        name: 'role-selection',
        builder: (_, __) => const RoleSelectionScreen(),
      ),
      // ─── Onboarding Wizards ───
      GoRoute(
        path: '/onboarding/seller',
        builder: (_, __) => const OnboardingSellerScreen(),
      ),
      GoRoute(
        path: '/onboarding/employer',
        builder: (_, __) => const OnboardingEmployerScreen(),
      ),
      GoRoute(
        path: '/onboarding/job-seeker',
        builder: (_, __) => const OnboardingJobSeekerScreen(),
      ),
      GoRoute(
        path: '/onboarding/service',
        builder: (_, __) => const OnboardingServiceScreen(),
      ),
      GoRoute(
        path: '/onboarding/driver',
        builder: (_, __) => const OnboardingDriverScreen(),
      ),
      GoRoute(
        path: '/onboarding/creator',
        builder: (_, __) => const OnboardingCreatorScreen(),
      ),

      // ─── Admin ───
      GoRoute(
        path: '/admin',
        name: 'admin',
        builder: (_, __) => const AdminDashboardScreen(),
      ),

      // ─── Buyer home ───
      GoRoute(
        path: '/',
        name: 'home',
        builder: (_, __) => const BuyerHomeScreen(),
      ),

      // ─── Language selection ───
      GoRoute(
        path: '/language',
        name: 'language',
        builder: (context, state) => Scaffold(
          appBar: AppBar(title: const Text('Select Language')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: AppConstants.supportedLanguages.entries
                .map(
                  (e) => ListTile(
                    title: Text(e.value),
                    subtitle: Text(e.key),
                    trailing: ref.read(languageProvider).languageCode == e.key
                        ? const Icon(Icons.check, color: Colors.green)
                        : null,
                    onTap: () {
                      ref.read(languageProvider.notifier).setLanguage(e.key);
                      context.pop();
                    },
                  ),
                )
                .toList(),
          ),
        ),
      ),

      // ─── Seller ───
      GoRoute(
        path: '/seller',
        name: 'seller',
        builder: (_, __) => const SellerDashboardScreen(),
      ),
      GoRoute(
        path: '/seller/add-product',
        name: 'addProduct',
        builder: (_, __) => const AddProductScreen(),
      ),
      GoRoute(
        path: '/seller/quick-sell',
        name: 'quickSell',
        builder: (_, __) => const QuickSellScreen(),
      ),


      // ─── Vehicles ───
      GoRoute(
        path: '/vehicles',
        name: 'vehicles',
        builder: (_, __) => const VehiclesScreen(),
      ),


      // ─── Property ───
      GoRoute(
        path: '/property',
        name: 'property',
        builder: (_, __) => const PropertyScreen(),
      ),


      // ─── Services ───
      GoRoute(
        path: '/services',
        name: 'services',
        builder: (_, __) => const ServicesScreen(),
      ),


      // ─── B2B ───
      GoRoute(
        path: '/b2b',
        name: 'b2b',
        builder: (_, __) => const B2BScreen(),
      ),

      // ─── Agriculture ───
      GoRoute(
        path: '/agriculture',
        name: 'agriculture',
        builder: (_, __) => const AgricultureScreen(),
      ),


      // ─── Electronics ───
      GoRoute(
        path: '/electronics',
        name: 'electronics',
        builder: (_, __) => const ElectronicsScreen(),
      ),

      // ─── Fashion ───
      GoRoute(
        path: '/fashion',
        name: 'fashion',
        builder: (_, __) => const FashionScreen(),
      ),


      GoRoute(
        path: '/phones-tablets',
        name: 'phones-tablets',
        builder: (_, __) => const PhonesTabletsScreen(),
      ),
      GoRoute(
        path: '/baby-kids',
        name: 'baby-kids',
        builder: (_, __) => const BabyKidsScreen(),
      ),
      GoRoute(
        path: '/home-garden',
        name: 'home-garden',
        builder: (_, __) => const HomeGardenScreen(),
      ),
      GoRoute(
        path: '/health-beauty',
        name: 'health-beauty',
        builder: (_, __) => const HealthBeautyScreen(),
      ),
      GoRoute(
        path: '/construction',
        name: 'construction',
        builder: (_, __) => const ConstructionScreen(),
      ),
      GoRoute(
        path: '/events',
        name: 'events',
        builder: (_, __) => const EventsScreen(),
      ),


      GoRoute(
        path: '/pets',
        name: 'pets',
        builder: (_, __) => const PetsScreen(),
      ),
      GoRoute(
        path: '/drivers-delivery',
        name: 'drivers-delivery',
        builder: (_, __) => const DriversDeliveryScreen(),
      ),
      GoRoute(
        path: '/education-training',
        name: 'education-training',
        builder: (_, __) => const EducationTrainingScreen(),
      ),
      GoRoute(
        path: '/tourism-travel',
        name: 'tourism-travel',
        builder: (_, __) => const TourismTravelScreen(),
      ),
      GoRoute(
        path: '/wholesale-marketplace',
        name: 'wholesale-marketplace',
        builder: (_, __) => const WholesaleMarketplaceScreen(),
      ),
      GoRoute(
        path: '/local-manufacturers',
        name: 'local-manufacturers',
        builder: (_, __) => const LocalManufacturersScreen(),
      ),
      GoRoute(
        path: '/creators-influencers',
        name: 'creators-influencers',
        builder: (_, __) => const CreatorsInfluencersScreen(),
      ),


      GoRoute(
        path: '/freelancers',
        name: 'freelancers',
        builder: (_, __) => const FreelancersScreen(),
      ),
      GoRoute(
        path: '/mining-industrial',
        name: 'mining-industrial',
        builder: (_, __) => const MiningIndustrialScreen(),
      ),


      GoRoute(
        path: '/ngos-community',
        name: 'ngos-community',
        builder: (_, __) => const NgosCommunityScreen(),
      ),
      GoRoute(
        path: '/repairs-technicians',
        name: 'repairs-technicians',
        builder: (_, __) => const RepairsTechniciansScreen(),
      ),
      GoRoute(
        path: '/financial-services',
        name: 'financial-services',
        builder: (_, __) => const FinancialServicesScreen(),
      ),

      // ─── Product detail ───
      GoRoute(
        path: '/product/:id',
        name: 'productDetail',
        builder: (context, state) =>
            ProductDetailScreen(productId: state.pathParameters['id'] ?? ''),
      ),

      // ─── Chat ───
      GoRoute(
        path: '/chats',
        name: 'chats',
        builder: (_, __) => const ChatListScreen(),
      ),
      GoRoute(
        path: '/chat/:id',
        name: 'chat',
        builder: (context, state) =>
            ChatScreen(chatId: state.pathParameters['id'] ?? ''),
      ),

      // ─── Cart & Checkout ───
      GoRoute(
        path: '/cart',
        name: 'cart',
        builder: (_, __) => const CartScreen(),
      ),
      GoRoute(
        path: '/checkout',
        name: 'checkout',
        builder: (_, __) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/checkout/payment',
        name: 'payment',
        builder: (context, state) {
          final p = state.uri.queryParameters;
          return PaymentScreen(
            orderId: p['orderId'] ?? '',
            amount: double.tryParse(p['amount'] ?? '0') ?? 0,
            currency: p['currency'] ?? 'MWK',
            sellerId: p['sellerId'],
          );
        },
      ),

      // ─── Notifications ───
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (_, __) => const NotificationsScreen(),
      ),

      // ─── Jobs ───
      GoRoute(
        path: '/jobs',
        name: 'jobs',
        builder: (_, __) => const BrowseJobsScreen(),
      ),
      GoRoute(
        path: '/employer',
        name: 'employer',
        builder: (_, __) => const EmployerDashboardScreen(),
      ),
      GoRoute(
        path: '/employer/post-job',
        name: 'postJob',
        builder: (_, __) => const PostJobScreen(),
      ),


      GoRoute(
        path: '/privacy-security',
        name: 'privacySecurity',
        builder: (_, __) => const PrivacySecurityScreen(),
      ),
      GoRoute(
        path: '/help-support',
        name: 'helpSupport',
        builder: (_, __) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: '/about-weafrica',
        name: 'aboutWeAfrica',
        builder: (_, __) => const AboutWeAfricaScreen(),
      ),
      GoRoute(
        path: '/terms-of-service',
        name: 'termsOfService',
        builder: (_, __) => const TermsOfServiceScreen(),
      ),
      GoRoute(
        path: '/privacy-policy',
        name: 'privacyPolicy',
        builder: (_, __) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: '/delete-account',
        name: 'deleteAccount',
        builder: (_, __) => const DeleteAccountScreen(),
      ),
      GoRoute(
        path: '/location-settings',
        name: 'locationSettings',
        builder: (_, __) => const LocationSettingsScreen(),
      ),

      // ─── Profile Action Pages ───
      GoRoute(
        path: '/orders',
        name: 'orders',
        builder: (_, __) => const OrdersScreen(),
      ),
      GoRoute(
        path: '/wallet',
        name: 'wallet',
        builder: (_, __) => const WalletScreen(),
      ),
      GoRoute(
        path: '/saved-items',
        name: 'savedItems',
        builder: (_, __) => const SavedItemsScreen(),
      ),
      GoRoute(
        path: '/reviews',
        name: 'reviews',
        builder: (_, __) => const ReviewsScreen(),
      ),
      GoRoute(
        path: '/seller-earnings',
        name: 'sellerEarnings',
        builder: (_, __) => const SellerEarningsScreen(),
      ),
      GoRoute(
        path: '/payment-methods',
        name: 'paymentMethods',
        builder: (_, __) => const PaymentMethodsScreen(),
      ),
      GoRoute(
        path: '/withdraw',
        name: 'withdraw',
        builder: (_, __) => const WithdrawScreen(),
      ),

      GoRoute(
        path: '/premium-trusted',
        name: 'premiumTrusted',
        builder: (_, __) => const PremiumTrustedScreen(),
      ),
      GoRoute(
        path: '/boost/:type/:id/:name',
        name: 'boost',
        builder: (context, state) => BoostScreen(
          targetType: BoostTargetType.values.firstWhere(
            (e) => e.name == state.pathParameters['type'],
            orElse: () => BoostTargetType.product,
          ),
          targetId: state.pathParameters['id'] ?? '',
          targetName: state.pathParameters['name'] ?? '',
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});

class WeAfricaApp extends ConsumerWidget {
  const WeAfricaApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: WeAfricaTheme.lightTheme,
      darkTheme: WeAfricaTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);
