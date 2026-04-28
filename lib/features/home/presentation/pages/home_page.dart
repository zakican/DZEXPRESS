import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/locale_provider.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Search app bar
          SliverAppBar(
            floating: true,
            snap: true,
            title: Text('DZExpress', style: Theme.of(context).textTheme.titleLarge),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(64),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        const Icon(Icons.search_rounded, color: AppTheme.textSecondary),
                        const SizedBox(width: 8),
                        Text(l10n.search, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Categories horizontal scroll
          SliverToBoxAdapter(
            child: SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const Gap(12),
                itemBuilder: (ctx, i) => _CategoryChip(
                  icon: _categories[i].$2,
                  label: _categories[i].$1,
                  color: _categories[i].$3,
                  onTap: () => context.go('/shops?category=${_categories[i].$1}'),
                ),
              ),
            ),
          ),

          // Featured shops banner
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(title: l10n.featuredShops, onSeeAll: () => context.go('/shops')),
                  const Gap(12),
                  SizedBox(
                    height: 200,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 5,
                      separatorBuilder: (_, __) => const Gap(12),
                      itemBuilder: (ctx, i) => _ShopBannerCard(index: i),
                    ),
                  ),
                  const Gap(24),
                  _SectionHeader(title: l10n.newArrivals, onSeeAll: () {}),
                  const Gap(12),
                ],
              ),
            ),
          ),

          // Products grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => _ProductCard(index: i),
                childCount: 10,
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isMobile ? 2 : ResponsiveBreakpoints.of(context).isTablet ? 3 : 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: Gap(24)),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;

  const _SectionHeader({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const Spacer(),
        TextButton(
          onPressed: onSeeAll,
          child: Text(AppLocalizations.of(context).seeAll),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CategoryChip({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const Gap(4),
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500), maxLines: 1),
        ],
      ),
    );
  }
}

class _ShopBannerCard extends StatelessWidget {
  final int index;
  const _ShopBannerCard({required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryGreen.withOpacity(0.8),
            AppTheme.primaryGreen.withOpacity(0.4),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: 12, left: 12, right: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('اسم المتجر', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontFamily: 'Cairo', fontSize: 16)),
                const Text('الجزائر العاصمة', style: TextStyle(color: Colors.white70, fontSize: 12)),
                const Gap(4),
                Row(children: const [
                  Icon(Icons.star_rounded, color: AppTheme.accentGold, size: 14),
                  Gap(2),
                  Text('4.8', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                ]),
              ],
            ),
          ),
        ],
      ),
    ).animate(delay: Duration(milliseconds: index * 100)).fadeIn().slideX(begin: 0.1);
  }
}

class _ProductCard extends StatelessWidget {
  final int index;
  const _ProductCard({required this.index});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Container(
                color: AppTheme.primaryGreen.withOpacity(0.08),
                child: const Center(child: Icon(Icons.image_outlined, color: AppTheme.primaryGreen, size: 40)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('اسم المنتج', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, fontFamily: 'Cairo'), maxLines: 1, overflow: TextOverflow.ellipsis),
                const Gap(2),
                const Text('2.500,00 DZD', style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.w700, fontSize: 13)),
                const Gap(4),
                Row(children: const [
                  Icon(Icons.star_rounded, color: AppTheme.accentGold, size: 12),
                  Gap(2),
                  Text('4.5', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                ]),
              ],
            ),
          ),
        ],
      ),
    ).animate(delay: Duration(milliseconds: index * 60)).fadeIn().scale(begin: const Offset(0.95, 0.95));
  }
}

// Category data
const _categories = [
  ('handmade', Icons.diamond_outlined, AppTheme.accentGold),
  ('clothing', Icons.checkroom_outlined, AppTheme.primaryRed),
  ('food', Icons.restaurant_outlined, Color(0xFFFF6B35)),
  ('electronics', Icons.devices_outlined, Color(0xFF6366F1)),
  ('home', Icons.home_outlined, Color(0xFF14B8A6)),
  ('beauty', Icons.spa_outlined, Color(0xFFEC4899)),
  ('services', Icons.build_outlined, AppTheme.primaryGreen),
  ('other', Icons.category_outlined, AppTheme.textSecondary),
];
