import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/chargily_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../checkout/data/models/order_model.dart';

part 'checkout_provider.g.dart';

// ── Cart state (lightweight in-memory) ───────

@riverpod
class CartState extends _$CartState {
  @override
  List<CartItemLocal> build() => [];

  void addItem(CartItemLocal item) {
    final existingIndex = state.indexWhere((i) => i.productId == item.productId && i.attributeKey == item.attributeKey);
    if (existingIndex >= 0) {
      final updated = state[existingIndex].copyWith(quantity: state[existingIndex].quantity + item.quantity);
      state = [...state..[existingIndex] = updated];
    } else {
      state = [...state, item];
    }
  }

  void removeItem(String productId) {
    state = state.where((i) => i.productId != productId).toList();
  }

  void updateQuantity(String productId, int quantity) {
    state = state.map((i) => i.productId == productId ? i.copyWith(quantity: quantity) : i).toList();
  }

  void clear() => state = [];

  double get subtotal => state.fold(0, (sum, item) => sum + item.totalPrice);
}

class CartItemLocal {
  final String productId;
  final String productName;
  final String imageUrl;
  final double unitPrice;
  final int quantity;
  final String? attributeKey;
  final String shopId;

  const CartItemLocal({
    required this.productId,
    required this.productName,
    required this.imageUrl,
    required this.unitPrice,
    required this.quantity,
    required this.shopId,
    this.attributeKey,
  });

  CartItemLocal copyWith({int? quantity}) => CartItemLocal(
    productId: productId, productName: productName, imageUrl: imageUrl,
    unitPrice: unitPrice, quantity: quantity ?? this.quantity,
    shopId: shopId, attributeKey: attributeKey,
  );

  double get totalPrice => unitPrice * quantity;
}

// ── Checkout flow ─────────────────────────���────

@riverpod
class CheckoutController extends _$CheckoutController {
  @override
  AsyncValue<CheckoutState> build() => const AsyncData(CheckoutState());

  Future<void> initiatePayment({
    required String shopId,
    required String shopApiKey,
    required String shopApiSecret,
    required double totalAmount,
    required double deliveryFee,
    required List<CartItemLocal> items,
    required String deliveryAddress,
    required WilayaCode? deliveryWilaya,
    required PaymentMethod paymentMethod,
    String? notes,
  }) async {
    state = const AsyncLoading();
    try {
      final user = ref.read(appUserProvider);
      if (user == null) throw Exception('User not authenticated');

      final orderNumber = 'DZX-${DateTime.now().millisecondsSinceEpoch}';
      final subtotal = items.fold<double>(0, (s, i) => s + i.totalPrice);
      final total = subtotal + deliveryFee;

      // 1. Create order record in Data Connect (status: PENDING_PAYMENT)
      // final orderId = await _createOrderInDB(...)

      // 2. Create Chargily checkout session
      final chargilyService = chargilyServiceForShop(
        apiKey: shopApiKey,
        apiSecret: shopApiSecret,
      );

      final appBaseUrl = 'https://dzexpress.app'; // TODO: configure per env
      final checkout = await chargilyService.createCheckout(
        ChargilyCheckoutRequest(
          amount: total.toStringAsFixed(2),
          currency: 'dzd',
          locale: 'ar',
          description: 'طلب رقم $orderNumber',
          successUrl: '$appBaseUrl${AppConstants.chargilyPaymentSuccessPath}?order=$orderNumber',
          failureUrl: '$appBaseUrl${AppConstants.chargilyPaymentFailurePath}?order=$orderNumber',
          webhookEndpoint: '$appBaseUrl${AppConstants.chargilyWebhookPath}',
          customer: ChargilyCustomer(
            name: user.fullName,
            email: user.email,
            phone: user.phone,
          ),
          items: items.map((i) => ChargilyItem(
            name: i.productName,
            price: i.unitPrice,
            quantity: i.quantity,
          )).toList(),
          metadata: {'order_number': orderNumber, 'shop_id': shopId},
        ),
      );

      // 3. Update order with chargilyCheckoutId
      // await _updateOrderCheckoutId(orderId, checkout.id)

      // 4. Open Chargily payment URL
      final url = Uri.parse(checkout.checkoutUrl);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }

      state = AsyncData(CheckoutState(
        checkoutId: checkout.id,
        orderNumber: orderNumber,
        checkoutUrl: checkout.checkoutUrl,
        status: CheckoutFlowStatus.awaitingPayment,
      ));
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  void handlePaymentResult({required String checkoutId, required bool success}) {
    state = AsyncData(CheckoutState(
      checkoutId: checkoutId,
      status: success ? CheckoutFlowStatus.success : CheckoutFlowStatus.failed,
    ));
    if (success) ref.read(cartStateProvider.notifier).clear();
  }
}

enum CheckoutFlowStatus { idle, awaitingPayment, success, failed }

class CheckoutState {
  final String? checkoutId;
  final String? orderNumber;
  final String? checkoutUrl;
  final CheckoutFlowStatus status;

  const CheckoutState({
    this.checkoutId,
    this.orderNumber,
    this.checkoutUrl,
    this.status = CheckoutFlowStatus.idle,
  });
}
