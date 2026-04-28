import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../auth/data/models/user_model.dart';

part 'order_model.freezed.dart';
part 'order_model.g.dart';

enum OrderStatus { pendingPayment, paymentConfirmed, processing, shipped, delivered, cancelled, refunded }
enum PaymentStatus { pending, paid, failed, refunded }
enum PaymentMethod { edahabia, cib, cashOnDelivery }

@freezed
class OrderModel with _$OrderModel {
  const factory OrderModel({
    required String id,
    required String orderNumber,
    required String buyerId,
    required String shopId,
    @Default(OrderStatus.pendingPayment) OrderStatus status,
    @Default(PaymentStatus.pending) PaymentStatus paymentStatus,
    PaymentMethod? paymentMethod,
    String? chargilyCheckoutId,
    String? chargilyInvoiceId,
    required double subtotal,
    @Default(0.0) double deliveryFee,
    @Default(0.0) double discount,
    required double total,
    @Default('DZD') String currency,
    String? deliveryAddress,
    WilayaCode? deliveryWilaya,
    String? notes,
    String? cancelReason,
    DateTime? paidAt,
    DateTime? deliveredAt,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default([]) List<OrderItemModel> items,
  }) = _OrderModel;

  factory OrderModel.fromJson(Map<String, dynamic> json) => _$OrderModelFromJson(json);

  const OrderModel._();

  bool get isPaid => paymentStatus == PaymentStatus.paid;
  bool get isCancellable => status == OrderStatus.pendingPayment || status == OrderStatus.paymentConfirmed;
  bool get isDelivered => status == OrderStatus.delivered;
  bool get canReview => isDelivered;
}

@freezed
class OrderItemModel with _$OrderItemModel {
  const factory OrderItemModel({
    required String id,
    required String orderId,
    required String productId,
    required int quantity,
    required double unitPrice,
    required double totalPrice,
    String? selectedAttributes,
    String? productNameAr,
    String? productMainImage,
  }) = _OrderItemModel;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => _$OrderItemModelFromJson(json);
}
