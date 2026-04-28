import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/dzd_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../checkout/data/models/order_model.dart';
import '../providers/checkout_provider.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final _addressController = TextEditingController();
  WilayaCode? _selectedWilaya;
  PaymentMethod _paymentMethod = PaymentMethod.edahabia;

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    final cart = ref.read(cartStateProvider);
    if (cart.isEmpty) return;
    if (_addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).fieldRequired),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    await ref.read(checkoutControllerProvider.notifier).initiatePayment(
      shopId: cart.first.shopId,
      shopApiKey: '', // loaded from shop model
      shopApiSecret: '',
      totalAmount: ref.read(cartStateProvider.notifier).subtotal,
      deliveryFee: 500, // example fixed fee
      items: cart,
      deliveryAddress: _addressController.text.trim(),
      deliveryWilaya: _selectedWilaya,
      paymentMethod: _paymentMethod,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cart = ref.watch(cartStateProvider);
    final checkoutState = ref.watch(checkoutControllerProvider);
    final isLoading = checkoutState.isLoading;
    final subtotal = ref.read(cartStateProvider.notifier).subtotal;
    const deliveryFee = 500.0;
    final total = subtotal + deliveryFee;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.checkout)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cart items
            Text(l10n.orderSummary, style: Theme.of(context).textTheme.titleMedium),
            const Gap(12),
            ...cart.map((item) => _CartItemTile(item: item, l10n: l10n)),
            const Divider(height: 32),

            // Delivery address
            Text(l10n.deliveryAddress, style: Theme.of(context).textTheme.titleMedium),
            const Gap(12),
            DropdownButtonFormField<WilayaCode>(
              value: _selectedWilaya,
              decoration: InputDecoration(
                labelText: l10n.wilaya,
                prefixIcon: const Icon(Icons.location_on_outlined),
              ),
              items: AppConstants.algerianWilayas.map((w) => DropdownMenuItem(
                value: WilayaCode.values.firstWhere(
                  (e) => e.name.toUpperCase() == (w['code'] as String).replaceAll('W', 'w'),
                  orElse: () => WilayaCode.w16,
                ),
                child: Text('${w['code']} - ${w['ar']}'),
              )).toList(),
              onChanged: (v) => setState(() => _selectedWilaya = v),
            ),
            const Gap(12),
            TextFormField(
              controller: _addressController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: l10n.deliveryAddress,
                prefixIcon: const Icon(Icons.home_outlined),
              ),
            ),
            const Divider(height: 32),

            // Payment method
            Text(l10n.paymentMethod, style: Theme.of(context).textTheme.titleMedium),
            const Gap(12),
            ...[
              (PaymentMethod.edahabia, l10n.edahabia, Icons.account_balance_wallet_outlined),
              (PaymentMethod.cib, l10n.cib, Icons.credit_card_outlined),
              (PaymentMethod.cashOnDelivery, l10n.cashOnDelivery, Icons.money_outlined),
            ].map((entry) => _PaymentMethodTile(
              method: entry.$1,
              label: entry.$2,
              icon: entry.$3,
              isSelected: _paymentMethod == entry.$1,
              onTap: () => setState(() => _paymentMethod = entry.$1),
            )),
            const Divider(height: 32),

            // Price breakdown
            _PriceRow(label: l10n.subtotal, amount: subtotal),
            const Gap(6),
            _PriceRow(label: l10n.deliveryFee, amount: deliveryFee),
            const Divider(height: 16),
            _PriceRow(label: l10n.total, amount: total, isTotal: true),
            const Gap(24),

            // Place order button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading || cart.isEmpty ? null : _placeOrder,
                child: isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(l10n.placeOrder),
              ),
            ),
            const Gap(24),
          ],
        ),
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final CartItemLocal item;
  final AppLocalizations l10n;

  const _CartItemTile({required this.item, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(item.imageUrl, width: 56, height: 56, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 56, height: 56,
                  color: AppTheme.primaryGreen.withOpacity(0.1),
                  child: const Icon(Icons.image_outlined, color: AppTheme.primaryGreen),
                )),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.productName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('${l10n.quantity}: ${item.quantity}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Text(DzdFormatter.format(item.totalPrice), style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryGreen)),
        ],
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final PaymentMethod method;
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.method, required this.label, required this.icon,
    required this.isSelected, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? AppTheme.primaryGreen : AppTheme.dividerLight,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? AppTheme.primaryGreen.withOpacity(0.05) : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppTheme.primaryGreen : AppTheme.textSecondary),
            const Gap(12),
            Text(label, style: TextStyle(
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? AppTheme.primaryGreen : null,
            )),
            const Spacer(),
            if (isSelected) const Icon(Icons.check_circle_rounded, color: AppTheme.primaryGreen),
          ],
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isTotal;

  const _PriceRow({required this.label, required this.amount, this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
            fontSize: isTotal ? 16 : 14,
            color: isTotal ? null : AppTheme.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          DzdFormatter.format(amount),
          style: TextStyle(
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
            fontSize: isTotal ? 18 : 14,
            color: isTotal ? AppTheme.primaryGreen : null,
          ),
        ),
      ],
    );
  }
}
