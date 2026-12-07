import 'dart:async';

import 'package:basket_run/core/router/routes.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:basket_run/features/auth/presentation/bloc/auth_state.dart';
import 'package:basket_run/features/auth/presentation/pages/address_book_page.dart';
import 'package:basket_run/features/auth/presentation/pages/onboarding_page.dart';
import 'package:basket_run/features/auth/presentation/pages/otp_verify_page.dart';
import 'package:basket_run/features/auth/presentation/pages/phone_login_page.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_bloc.dart';
import 'package:basket_run/features/checkout/presentation/bloc/cart_state.dart';
import 'package:basket_run/features/checkout/presentation/pages/cart_page.dart';
import 'package:basket_run/features/checkout/presentation/pages/checkout_page.dart';
import 'package:basket_run/features/checkout/presentation/pages/slot_picker_page.dart';
import 'package:basket_run/features/lists/presentation/pages/list_detail_page.dart';
import 'package:basket_run/features/lists/presentation/pages/shopping_lists_page.dart';
import 'package:basket_run/features/profile/presentation/pages/profile_page.dart';
import 'package:basket_run/features/shopping/presentation/pages/barcode_scanner_page.dart';
import 'package:basket_run/features/shopping/presentation/pages/product_detail_page.dart';
import 'package:basket_run/features/shopping/presentation/pages/product_search_page.dart';
import 'package:basket_run/features/shopping/presentation/pages/shop_home_page.dart';
import 'package:basket_run/features/support/presentation/pages/support_bot_page.dart';
import 'package:basket_run/features/support/presentation/pages/support_hub_page.dart';
import 'package:basket_run/features/tracking/presentation/pages/orders_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

GoRouter createAppRouter({
  required AuthCubit authCubit,
  String initialLocation = AppRoutes.shop,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: _GoRouterRefreshStream(authCubit.stream),
    redirect: (context, state) {
      final authStatus = authCubit.state.status;
      final location = state.matchedLocation;

      if (authStatus == AuthStatus.unknown) {
        return null;
      }

      if (authStatus == AuthStatus.onboarding) {
        return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }

      final isLoginFlow =
          location == AppRoutes.login || location == AppRoutes.otp;

      if (authStatus == AuthStatus.unauthenticated) {
        return isLoginFlow ? null : AppRoutes.login;
      }

      if (authStatus == AuthStatus.authenticated &&
          (isLoginFlow || location == AppRoutes.onboarding)) {
        return AppRoutes.shop;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const PhoneLoginPage(),
      ),
      GoRoute(
        path: AppRoutes.otp,
        builder: (context, state) => OtpVerifyPage(
          phoneNumber: state.uri.queryParameters['phone'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.addresses,
        builder: (context, state) => const AddressBookPage(),
      ),
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) => ProductSearchPage(
          initialCategoryId: state.uri.queryParameters['categoryId'],
        ),
      ),
      GoRoute(
        path: AppRoutes.productDetail,
        builder: (context, state) => ProductDetailPage(
          productId: state.pathParameters['productId'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.barcode,
        builder: (context, state) => const BarcodeScannerPage(),
      ),
      GoRoute(
        path: AppRoutes.slotPicker,
        builder: (context, state) => const SlotPickerPage(),
      ),
      GoRoute(
        path: AppRoutes.listDetail,
        builder: (context, state) =>
            ListDetailPage(listId: state.pathParameters['listId'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.supportHub,
        builder: (context, state) => const SupportHubPage(),
      ),
      GoRoute(
        path: AppRoutes.supportChat,
        builder: (context, state) =>
            SupportBotPage(initialTopic: state.uri.queryParameters['topic']),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (context, state) => CheckoutPage(
          slotDate: state.uri.queryParameters['slotDate'] ?? 'Today',
          slotWindow:
              state.uri.queryParameters['slotWindow'] ?? '4:00 – 6:00 PM',
          slotFeeCents:
              int.tryParse(state.uri.queryParameters['feeCents'] ?? '0') ?? 0,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.shop,
                builder: (context, state) => const ShopHomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.lists,
                builder: (context, state) => const ShoppingListsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.basket,
                builder: (context, state) => const CartPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.orders,
                builder: (context, state) => const OrdersPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class _AppShellScaffold extends StatelessWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            selectedIcon: const Icon(Icons.storefront_rounded),
            label: l10n.navShop,
          ),
          NavigationDestination(
            icon: const Icon(Icons.checklist_rounded),
            selectedIcon: const Icon(Icons.checklist_rtl_rounded),
            label: l10n.navLists,
          ),
          NavigationDestination(
            icon: BlocSelector<CartBloc, CartState, int>(
              selector: (s) => s.summary.itemCount,
              builder: (context, count) => Badge(
                isLabelVisible: count > 0,
                label: Text('$count'),
                child: const Icon(Icons.shopping_basket_outlined),
              ),
            ),
            selectedIcon: BlocSelector<CartBloc, CartState, int>(
              selector: (s) => s.summary.itemCount,
              builder: (context, count) => Badge(
                isLabelVisible: count > 0,
                label: Text('$count'),
                child: const Icon(Icons.shopping_basket_rounded),
              ),
            ),
            label: l10n.navBasket,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long_rounded),
            label: l10n.navOrders,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}
