import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/dzd_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/locale_provider.dart';
import '../../data/models/product_model.dart';
import '../providers/product_provider.dart';
import '../widgets/attribute_selector.dart';
import '../widgets/product_reviews_section.dart';
import '../widgets/related_products_section.dart';

class ProductDetailPage extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailPage({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  int _selectedImageIndex = 0;
  int _quantity = 1;
  final Map<String, String> _selectedAttributes = {};
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = ref.watch(localeProvider).languageCode;
    final productAsync = ref.watch(productDetailProvider(widget.productId));
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    final isTablet = ResponsiveBreakpoints.of(context).isTablet;

    return Scaffold(
      body: productAsync.when(
        loading: () => const _ProductDetailSkeleton(),
        error: (e, _) => _ErrorBody(onRetry: () => ref.invalidate(productDetailProvider(widget.productId))),
        data: (product) => isMobile || isTablet
            ? _MobileLayout(
                product: product,
                l10n: l10n,
                lang: lang,
                selectedImageIndex: _selectedImageIndex,
                quantity: _quantity,
                selectedAttributes: _selectedAttributes,
                onImageSelected: (i) => setState(() => _selectedImageIndex = i),
                onQuantityChanged: (q) => setState(() => _quantity = q),
                onAttributeSelected: (k, v) => setState(() => _selectedAttributes[k] = v),
                onAddToCart: () => _addToCart(product),
                onBuyNow: () => _buyNow(product),
              )
            : _DesktopLayout(
                product: product,
                l10n: l10n,
                lang: lang,
                selectedImageIndex: _selectedImageIndex,
                quantity: _quantity,
                selectedAttributes: _selectedAttributes,
                onImageSelected: (i) => setState(() => _selectedImageIndex = i),
                onQuantityChanged: (q) => setState(() => _quantity = q),
                onAttributeSelected: (k, v) => setState(() => _selectedAttributes[k] = v),
                onAddToCart: () => _addToCart(product),
                onBuyNow: () => _buyNow(product),
              ),
      ),
    );
  }

  void _addToCart(ProductModel product) {
    ref.read(cartActionsProvider.notifier).addItem(
      productId: product.id,
      quantity: _quantity,
      selectedAttributes: _selectedAttributes,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).addToCart),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.primaryGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _buyNow(ProductModel product) {
    _addToCart(product);
    context.go('/checkout');
  }
}

// ─────────────────────────────────────────────
//  Mobile / Tablet Layout
// ─────────────────────────────────────────────

class _MobileLayout extends StatelessWidget {
  final ProductModel product;
  final AppLocalizations l10n;
  final String lang;
  final int selectedImageIndex;
  final int quantity;
  final Map<String, String> selectedAttributes;
  final ValueChanged<int> onImageSelected;
  final ValueChanged<int> onQuantityChanged;
  final void Function(String, String) onAttributeSelected;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  const _MobileLayout({
    required this.product, required this.l10n, required this.lang,
    required this.selectedImageIndex, required this.quantity,
    required this.selectedAttributes, required this.onImageSelected,
    required this.onQuantityChanged, required this.onAttributeSelected,
    required this.onAddToCart, required this.onBuyNow,
  });

  @override
  Widget build(BuildContext context) {
    final allImages = [product.mainImageUrl, ...product.imageUrls];

    return CustomScrollView(
      slivers: [
        // Hero image app bar
        SliverAppBar(
          expandedHeight: 360,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: allImages[selectedImageIndex],
                  fit: BoxFit.cover,
                  placeholder: (_, __) => _shimmerBox(),
                  errorWidget: (_, __, ___) => _placeholderImage(),
                ),
                // Thumbnail strip at the bottom
                Positioned(
                  bottom: 12,
                  left: 0, right: 0,
                  child: _ImageThumbnailStrip(
                    images: allImages,
                    selectedIndex: selectedImageIndex,
                    onSelected: onImageSelected,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            IconButton(icon: const Icon(Icons.share_outlined), onPressed: () {}),
            IconButton(icon: const Icon(Icons.favorite_border_rounded), onPressed: () {}),
          ],
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProductHeader(product: product, l10n: l10n, lang: lang),
                const Gap(16),
                _PriceSection(product: product, l10n: l10n),
                const Gap(16),
                if (product.attributes.isNotEmpty) ...[
                  AttributeSelector(
                    attributes: product.attributes,
                    selectedAttributes: selectedAttributes,
                    lang: lang,
                    onSelected: onAttributeSelected,
                  ),
                  const Gap(16),
                ],
                _QuantitySelector(
                  quantity: quantity,
                  maxQuantity: product.stockQuantity,
                  onChanged: onQuantityChanged,
                  l10n: l10n,
                ),
                const Gap(16),
                _ShopCard(shopId: product.shopId, lang: lang, l10n: l10n),
                const Gap(24),
                _DescriptionSection(product: product, lang: lang, l10n: l10n),
                const Gap(24),
                ProductReviewsSection(productId: product.id, l10n: l10n),
                const Gap(24),
                RelatedProductsSection(shopId: product.shopId, currentProductId: product.id, l10n: l10n, lang: lang),
                const Gap(100), // bottom padding for FAB
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  Desktop Layout (side-by-side)
// ─────────────────────────────────────────────

class _DesktopLayout extends StatelessWidget {
  final ProductModel product;
  final AppLocalizations l10n;
  final String lang;
  final int selectedImageIndex;
  final int quantity;
  final Map<String, String> selectedAttributes;
  final ValueChanged<int> onImageSelected;
  final ValueChanged<int> onQuantityChanged;
  final void Function(String, String) onAttributeSelected;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  const _DesktopLayout({
    required this.product, required this.l10n, required this.lang,
    required this.selectedImageIndex, required this.quantity,
    required this.selectedAttributes, required this.onImageSelected,
    required this.onQuantityChanged, required this.onAttributeSelected,
    required this.onAddToCart, required this.onBuyNow,
  });

  @override
  Widget build(BuildContext context) {
    final allImages = [product.mainImageUrl, ...product.imageUrls];

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        actions: [
          IconButton(icon: const Icon(Icons.share_outlined), onPressed: () {}),
          IconButton(icon: const Icon(Icons.favorite_border_rounded), onPressed: () {}),
        ],
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left — image gallery
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: CachedNetworkImage(
                        imageUrl: allImages[selectedImageIndex],
                        fit: BoxFit.cover,
                        placeholder: (_, __) => _shimmerBox(),
                        errorWidget: (_, __, ___) => _placeholderImage(),
                      ),
                    ),
                  ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.95, 0.95)),
                  const Gap(16),
                  _ImageThumbnailStrip(
                    images: allImages,
                    selectedIndex: selectedImageIndex,
                    onSelected: onImageSelected,
                    size: 72,
                  ),
                ],
              ),
            ),
          ),

          // Right — product info
          Expanded(
            flex: 6,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(0, 32, 40, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProductHeader(product: product, l10n: l10n, lang: lang),
                  const Gap(20),
                  _PriceSection(product: product, l10n: l10n),
                  const Gap(20),
                  if (product.attributes.isNotEmpty) ...[
                    AttributeSelector(
                      attributes: product.attributes,
                      selectedAttributes: selectedAttributes,
                      lang: lang,
                      onSelected: onAttributeSelected,
                    ),
                    const Gap(20),
                  ],
                  _QuantitySelector(
                    quantity: quantity,
                    maxQuantity: product.stockQuantity,
                    onChanged: onQuantityChanged,
                    l10n: l10n,
                  ),
                  const Gap(24),
                  _ActionButtons(
                    product: product,
                    l10n: l10n,
                    onAddToCart: onAddToCart,
                    onBuyNow: onBuyNow,
                  ),
                  const Gap(32),
                  _ShopCard(shopId: product.shopId, lang: lang, l10n: l10n),
                  const Gap(32),
                  _DescriptionSection(product: product, lang: lang, l10n: l10n),
                  const Gap(32),
                  ProductReviewsSection(productId: product.id, l10n: l10n),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Sub-Widgets
// ─────────────────────────────────────────────

class _ImageThumbnailStrip extends StatelessWidget {
  final List<String> images;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final double size;

  const _ImageThumbnailStrip({
    required this.images,
    required this.selectedIndex,
    required this.onSelected,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        shrinkWrap: true,
        itemCount: images.length,
        separatorBuilder: (_, __) => const Gap(8),
        itemBuilder: (ctx, i) => GestureDetector(
          onTap: () => onSelected(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: i == selectedIndex ? AppTheme.primaryGreen : Colors.transparent,
                width: 2.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: images[i],
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductHeader extends StatelessWidget {
  final ProductModel product;
  final AppLocalizations l10n;
  final String lang;

  const _ProductHeader({required this.product, required this.l10n, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tags / type chip
        if (product.type == ProductType.service)
          Chip(
            label: Text(l10n.services, style: const TextStyle(fontSize: 11)),
            backgroundColor: AppTheme.accentGold.withOpacity(0.15),
            labelStyle: const TextStyle(color: AppTheme.accentGold),
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
        const Gap(6),
        Text(
          product.localName(lang),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(height: 1.3),
        ),
        const Gap(8),
        Row(
          children: [
            // Star rating
            ...List.generate(5, (i) => Icon(
              i < product.averageRating.floor() ? Icons.star_rounded : Icons.star_outline_rounded,
              color: AppTheme.accentGold,
              size: 18,
            )),
            const Gap(6),
            Text(
              product.averageRating.toStringAsFixed(1),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const Gap(4),
            Text(
              '(${product.totalReviews} ${l10n.reviews})',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            const Spacer(),
            Text(
              '${product.totalSold} ${l10n.totalSales}',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }
}

class _PriceSection extends StatelessWidget {
  final ProductModel product;
  final AppLocalizations l10n;

  const _PriceSection({required this.product, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final (current, original) = DzdFormatter.withDiscount(product.price, product.discountPrice);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          current,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: AppTheme.primaryGreen,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (original != null) ...[
          const Gap(12),
          Text(
            original,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          const Gap(8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.errorRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '-${product.discountPercent}%',
              style: const TextStyle(color: AppTheme.errorRed, fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
        ],
        const Spacer(),
        if (product.isAvailable)
          Chip(
            avatar: const Icon(Icons.check_circle_rounded, size: 14, color: AppTheme.successGreen),
            label: Text(l10n.inStock, style: const TextStyle(fontSize: 12, color: AppTheme.successGreen)),
            backgroundColor: AppTheme.successGreen.withOpacity(0.1),
            side: BorderSide.none,
            visualDensity: VisualDensity.compact,
          )
        else
          Chip(
            label: Text(l10n.outOfStock, style: const TextStyle(fontSize: 12, color: AppTheme.errorRed)),
            backgroundColor: AppTheme.errorRed.withOpacity(0.1),
            side: BorderSide.none,
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  final int quantity;
  final int maxQuantity;
  final ValueChanged<int> onChanged;
  final AppLocalizations l10n;

  const _QuantitySelector({
    required this.quantity,
    required this.maxQuantity,
    required this.onChanged,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(l10n.quantity, style: const TextStyle(fontWeight: FontWeight.w600)),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: quantity > 1 ? () => onChanged(quantity - 1) : null,
                icon: const Icon(Icons.remove_rounded),
                iconSize: 20,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '$quantity',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                onPressed: quantity < maxQuantity ? () => onChanged(quantity + 1) : null,
                icon: const Icon(Icons.add_rounded),
                iconSize: 20,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final ProductModel product;
  final AppLocalizations l10n;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  const _ActionButtons({
    required this.product, required this.l10n,
    required this.onAddToCart, required this.onBuyNow,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: product.isAvailable ? onAddToCart : null,
            icon: const Icon(Icons.shopping_cart_outlined),
            label: Text(l10n.addToCart),
          ),
        ),
        const Gap(12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: product.isAvailable ? onBuyNow : null,
            icon: const Icon(Icons.flash_on_rounded),
            label: Text(l10n.buyNow),
          ),
        ),
      ],
    );
  }
}

class _ShopCard extends ConsumerWidget {
  final String shopId;
  final String lang;
  final AppLocalizations l10n;

  const _ShopCard({required this.shopId, required this.lang, required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shopAsync = ref.watch(shopSummaryProvider(shopId));
    return shopAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (shop) => InkWell(
        onTap: () => context.go('/shops/$shopId'),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.dividerLight),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: shop.logoUrl ?? '',
                  width: 52, height: 52, fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    width: 52, height: 52,
                    color: AppTheme.primaryGreen.withOpacity(0.1),
                    child: const Icon(Icons.storefront_rounded, color: AppTheme.primaryGreen),
                  ),
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text(shop.localName(lang), style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (shop.isVerified) ...[
                        const Gap(4),
                        const Icon(Icons.verified_rounded, color: AppTheme.primaryGreen, size: 16),
                      ],
                    ]),
                    Text(
                      '⭐ ${shop.averageRating.toStringAsFixed(1)} · ${shop.totalReviews} ${l10n.reviews}',
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _DescriptionSection extends StatelessWidget {
  final ProductModel product;
  final String lang;
  final AppLocalizations l10n;

  const _DescriptionSection({required this.product, required this.lang, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final desc = product.localDescription(lang);
    if (desc == null || desc.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.productDescription, style: Theme.of(context).textTheme.titleMedium),
        const Gap(10),
        Text(desc, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.7)),
        if (product.tagList.isNotEmpty) ...[
          const Gap(12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: product.tagList.map((tag) => Chip(
              label: Text('#$tag', style: const TextStyle(fontSize: 12)),
              visualDensity: VisualDensity.compact,
            )).toList(),
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  Skeleton / Error
// ─────────────────────────────────────────────

class _ProductDetailSkeleton extends StatelessWidget {
  const _ProductDetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade50,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 300, color: Colors.white),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                _shimmerRect(height: 28, width: double.infinity),
                const Gap(10),
                _shimmerRect(height: 20, width: 200),
                const Gap(16),
                _shimmerRect(height: 36, width: 160),
                const Gap(16),
                _shimmerRect(height: 56, width: double.infinity),
                const Gap(12),
                _shimmerRect(height: 56, width: double.infinity),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shimmerRect({required double height, required double width}) =>
      Container(
        height: height,
        width: width,
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
      );
}

class _ErrorBody extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorBody({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, size: 64, color: AppTheme.textSecondary),
          const Gap(16),
          Text(AppLocalizations.of(context).error),
          const Gap(16),
          ElevatedButton(onPressed: onRetry, child: Text(AppLocalizations.of(context).retry)),
        ],
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────

Widget _shimmerBox() => Container(color: Colors.grey.shade200);

Widget _placeholderImage() => Container(
  color: AppTheme.primaryGreen.withOpacity(0.08),
  child: const Icon(Icons.image_outlined, color: AppTheme.primaryGreen, size: 64),
);
