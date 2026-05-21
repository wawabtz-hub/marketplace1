import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/constants/app_constants.dart';
import 'features/marketplace/admin/presentation/providers/admin_auth_provider.dart';
import 'features/marketplace/admin/presentation/screens/admin_dashboard_screen.dart';
import 'features/marketplace/admin/presentation/screens/admin_login_screen.dart';
import 'theme.dart';

/// Web-only admin panel router
final adminRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ValueNotifier<bool>(ref.read(adminAuthenticatedProvider));
  ref.listen(adminAuthenticatedProvider, (_, next) {
    authNotifier.value = next;
  });

  return GoRouter(
    initialLocation: '/admin-login',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final isAuthenticated = authNotifier.value;
      final location = state.matchedLocation;

      if (location == '/admin' && !isAuthenticated) return '/admin-login';
      if (location == '/admin-login' && isAuthenticated) return '/admin';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (_, __) => '/admin-login',
      ),
      GoRoute(
        path: '/admin-login',
        name: 'adminLogin',
        builder: (_, __) => const AdminLoginScreen(),
      ),
      GoRoute(
        path: '/admin',
        name: 'admin',
        builder: (_, __) => const AdminDashboardScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Not Found')),
      body: Center(child: Text('Page not found: ${state.matchedLocation}')),
    ),
  );
});

class WeAfricaAdminApp extends ConsumerWidget {
  const WeAfricaAdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(adminRouterProvider);

    return MaterialApp.router(
      title: '${AppConstants.appName} Admin',
      debugShowCheckedModeBanner: false,
      theme: WeAfricaTheme.lightTheme,
      darkTheme: WeAfricaTheme.darkTheme,
      routerConfig: router,
    );
  }
}