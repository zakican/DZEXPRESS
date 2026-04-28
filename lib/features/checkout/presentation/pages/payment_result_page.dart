import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/checkout_provider.dart';

class PaymentResultPage extends ConsumerStatefulWidget {
  final String? checkoutId;
  final String status;

  const PaymentResultPage({super.key, this.checkoutId, required this.status});

  @override
  ConsumerState<PaymentResultPage> createState() => _PaymentResultPageState();
}

class _PaymentResultPageState extends ConsumerState<PaymentResultPage> {
  @override
  void initState() {
    super.initState();
    final success = widget.status == 'paid';
    if (widget.checkoutId != null) {
      ref.read(checkoutControllerProvider.notifier).handlePaymentResult(
        checkoutId: widget.checkoutId!,
        success: success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final success = widget.status == 'paid';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: (success ? AppTheme.successGreen : AppTheme.errorRed).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    success ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    color: success ? AppTheme.successGreen : AppTheme.errorRed,
                    size: 72,
                  ),
                ).animate().scale(begin: const Offset(0, 0), duration: 500.ms, curve: Curves.elasticOut),
                const Gap(32),
                Text(
                  success ? l10n.paymentSuccessful : l10n.paymentFailed,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 300.ms),
                const Gap(12),
                Text(
                  success
                      ? 'سيتواصل معك البائع قريباً لتأكيد طلبك'
                      : 'لم تتم عملية الدفع. يرجى المحاولة مجدداً',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 400.ms),
                const Gap(40),
                if (success) ...[
                  ElevatedButton.icon(
                    onPressed: () => context.go('/orders'),
                    icon: const Icon(Icons.receipt_long_rounded),
                    label: Text(l10n.trackOrder),
                  ).animate().fadeIn(delay: 500.ms),
                  const Gap(12),
                ],
                OutlinedButton(
                  onPressed: () => context.go('/home'),
                  child: Text(l10n.continueShopping),
                ).animate().fadeIn(delay: 600.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
