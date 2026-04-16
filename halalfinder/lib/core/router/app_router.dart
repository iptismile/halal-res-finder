import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/onboarding_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/main_shell_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/map/presentation/pages/map_page.dart';
import '../../features/restaurants/presentation/pages/restaurant_detail_page.dart';
import '../../features/restaurants/presentation/pages/restaurant_list_page.dart';
import '../../features/restaurants/presentation/pages/submit_restaurant_page.dart';
import '../../features/favorites/presentation/pages/favorites_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/search/presentation/pages/search_page.dart';
import '../../features/scanner/presentation/pages/barcode_scanner_page.dart';
import '../../features/reviews/presentation/pages/add_review_page.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) =>
            MainShellPage(child: child, location: state.uri.toString()),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/map',
            builder: (context, state) => const MapPage(),
          ),
          GoRoute(
            path: '/favorites',
            builder: (context, state) => const FavoritesPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchPage(),
      ),
      GoRoute(
        path: '/restaurants',
        builder: (context, state) => const RestaurantListPage(),
      ),
      GoRoute(
        path: '/restaurant/:id',
        builder: (context, state) =>
            RestaurantDetailPage(restaurantId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/submit-restaurant',
        builder: (context, state) => const SubmitRestaurantPage(),
      ),
      GoRoute(
        path: '/scanner',
        builder: (context, state) => const BarcodeScannerPage(),
      ),
      GoRoute(
        path: '/add-review/:restaurantId',
        builder: (context, state) =>
            AddReviewPage(restaurantId: state.pathParameters['restaurantId']!),
      ),
    ],
  );
}
