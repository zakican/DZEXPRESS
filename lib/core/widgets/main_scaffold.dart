import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../../l10n/app_localizations.dart';
import '../../features/auth/presentation/providers/locale_provider.dart';

class MainScaffold extends ConsumerWidget {
  final Widget child;
  const MainScaffold({super.key, required this.child});

  int _locationToIndex(String location) {
    if (location.startsWith('/shops')) return 1;
    if (location.startsWith('/orders')) return 3;
    if (location.startsWith('/inbox')) return 2;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  String _indexToLocation(int index) {
    switch (index) {
      case 1: return '/shops';
      case 2: return '/inbox';
      case 3: return '/orders';
      case 4: return '/profile';
      default: return '/home';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isWide = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final isRtl = ref.watch(isRtlProvider);
    final location = GoRouterState.of(context).matchedLocation;
    final selectedIndex = _locationToIndex(location);

    final navItems = [
      (icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: l10n.home),
      (icon: Icons.storefront_outlined, activeIcon: Icons.storefront_rounded, label: l10n.shops),
      (icon: Icons.chat_bubble_outline_rounded, activeIcon: Icons.chat_bubble_rounded, label: l10n.inbox),
      (icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long_rounded, label: l10n.orders),
      (icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: l10n.profile),
    ];

    if (isWide) {
      return Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: selectedIndex,
                onDestinationSelected: (i) => context.go(_indexToLocation(i)),
                labelType: NavigationRailLabelType.all,
                extended: ResponsiveBreakpoints.of(context).largerThan(DESKTOP),
                destinations: navItems.map((item) => NavigationRailDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.activeIcon),
                  label: Text(item.label),
                )).toList(),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: child),
            ],
          ),
        ),
      );
    }

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: child,
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (i) => context.go(_indexToLocation(i)),
          destinations: navItems.map((item) => NavigationDestination(
            icon: Icon(item.icon),
            selectedIcon: Icon(item.activeIcon),
            label: item.label,
          )).toList(),
        ),
      ),
    );
  }
}
