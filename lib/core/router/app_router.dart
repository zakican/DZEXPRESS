import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/onboarding_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/checkout/presentation/pages/checkout_page.dart';
import '../../features/checkout/presentation/pages/payment_result_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/messaging/presentation/pages/conversation_page.dart';
import '../../features/messaging/presentation/pages/inbox_page.dart';
import '../../features/orders/presentation/pages/order_detail_page.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/product/presentation/pages/product_detail_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/shop/presentation/pages/create_shop_page.dart';
import '../../features/shop/presentation/pages/shop_dashboard_page.dart';
import '../../features/shop/presentation/pages/shop_detail_page.dart';
import '../../features/shop/presentation/pages/shops_listing_page.dart';
import '../widgets/main_scaffold.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/home',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation.startsWith('/auth');
      final isOnboarding = state.matchedLocation == '/onboarding';

      if (!isLoggedIn && !isAuthRoute && !isOnboarding) {
        return '/auth/login';
      }
      if (isLoggedIn && isAuthRoute) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/onboarding', builder: (ctx, _) => const OnboardingPage()),
      GoRoute(
        path: '/auth',
        redirect: (_, __) => '/auth/login',
        routes: [
          GoRoute(path: 'login', builder: (ctx, _) => const LoginPage()),
          GoRoute(path: 'register', builder: (ctx, _) => const RegisterPage()),
        ],
      ),
      ShellRoute(
        builder: (ctx, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(path: '/home', builder: (ctx, _) => const HomePage()),
          GoRoute(
            path: '/shops',
            builder: (ctx, _) => const ShopsListingPage(),
            routes: [
              GoRoute(
                path: ':shopId',
                builder: (ctx, state) => ShopDetailPage(shopId: state.pathParameters['shopId']!),
              ),
            ],
          ),
          GoRoute(
            path: '/products/:productId',
            builder: (ctx, state) => ProductDetailPage(productId: state.pathParameters['productId']!),
          ),
          GoRoute(path: '/orders', builder: (ctx, _) => const OrdersPage()),
          GoRoute(
            path: '/orders/:orderId',
            builder: (ctx, state) => OrderDetailPage(orderId: state.pathParameters['orderId']!),
          ),
          GoRoute(path: '/checkout', builder: (ctx, _) => const CheckoutPage()),
          GoRoute(
            path: '/checkout/result',
            builder: (ctx, state) => PaymentResultPage(
              checkoutId: state.uri.queryParameters['checkout_id'],
              status: state.uri.queryParameters['status'] ?? 'failed',
            ),
          ),
          GoRoute(path: '/inbox', builder: (ctx, _) => const InboxPage()),
          GoRoute(
            path: '/inbox/:conversationId',
            builder: (ctx, state) => ConversationPage(
              conversationId: state.pathParameters['conversationId']!,
            ),
          ),
          GoRoute(path: '/profile', builder: (ctx, _) => const ProfilePage()),
          GoRoute(path: '/shop/create', builder: (ctx, _) => const CreateShopPage()),
          GoRoute(
            path: '/shop/dashboard',
            builder: (ctx, _) => const ShopDashboardPage(),
          ),
        ],
      ),
    ],
    errorBuilder: (ctx, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.error}')),
    ),
  );
}
