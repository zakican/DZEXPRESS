import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/product_provider.dart';

class ProductReviewsSection extends ConsumerWidget {
  final String productId;
  final AppLocalizations l10n;

  const ProductReviewsSection({super.key, required this.productId, required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(productReviewsProvider(productId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.productReviews, style: Theme.of(context).textTheme.titleMedium),
        const Gap(12),
        reviewsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const SizedBox.shrink(),
          data: (reviews) {
            if (reviews.isEmpty) {
              return Center(
                child: Text(l10n.noResults, style: const TextStyle(color: AppTheme.textSecondary)),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: reviews.length.clamp(0, 5),
              separatorBuilder: (_, __) => const Divider(height: 24),
              itemBuilder: (ctx, i) => _ReviewTile(review: reviews[i], l10n: l10n),
            );
          },
        ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final dynamic review;
  final AppLocalizations l10n;
  const _ReviewTile({required this.review, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundImage: review.reviewerAvatarUrl != null
                  ? CachedNetworkImageProvider(review.reviewerAvatarUrl as String)
                  : null,
              backgroundColor: AppTheme.primaryGreen.withOpacity(0.1),
              child: review.reviewerAvatarUrl == null
                  ? Text(review.reviewerName[0], style: const TextStyle(color: AppTheme.primaryGreen))
                  : null,
            ),
            const Gap(10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(review.reviewerName as String, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  Row(children: [
                    ...List.generate(5, (i) => Icon(
                      i < (review.rating as int) ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: AppTheme.accentGold, size: 14,
                    )),
                    if (review.isVerifiedPurchase == true) ...[
                      const Gap(6),
                      Text(l10n.verifiedPurchase, style: const TextStyle(color: AppTheme.primaryGreen, fontSize: 11)),
                    ],
                  ]),
                ],
              ),
            ),
          ],
        ),
        if (review.comment != null) ...[
          const Gap(8),
          Text(review.comment as String, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.6)),
        ],
        if (review.ownerReply != null) ...[
          const Gap(8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.06),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(review.ownerReply as String, style: const TextStyle(fontSize: 12, color: AppTheme.primaryGreen)),
          ),
        ],
      ],
    );
  }
}
