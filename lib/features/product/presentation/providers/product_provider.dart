import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../shop/data/models/shop_model.dart';
import '../../data/models/product_model.dart';

part 'product_provider.g.dart';

// ── Product Detail ────────────────────────────

@riverpod
Future<ProductModel> productDetail(Ref ref, String productId) async {
  // TODO: Replace with actual Data Connect query call
  // final connector = ref.read(dataConnectProvider);
  // final result = await connector.query.getProductById(GetProductByIdVariables(id: productId)).execute();
  // return ProductModel.fromDataConnect(result.data.product!);
  await Future.delayed(const Duration(milliseconds: 800));
  throw UnimplementedError('Wire up Data Connect GetProductById query');
}

// ── Product Reviews ───────────────────────────

@riverpod
Future<List<dynamic>> productReviews(Ref ref, String productId) async {
  // TODO: Wire up Data Connect GetReviewsByProduct query
  await Future.delayed(const Duration(milliseconds: 500));
  return [];
}

// ── Related Products ──────────────────────────

@riverpod
Future<List<ProductModel>> relatedProducts(
  Ref ref,
  ({String shopId, String excludeId}) args,
) async {
  // TODO: Wire up Data Connect ListProductsByShop query
  await Future.delayed(const Duration(milliseconds: 500));
  return [];
}

// ── Shop Summary (for product detail card) ────

@riverpod
Future<ShopModel> shopSummary(Ref ref, String shopId) async {
  // TODO: Wire up Data Connect GetShopById query
  await Future.delayed(const Duration(milliseconds: 300));
  throw UnimplementedError('Wire up Data Connect GetShopById query');
}

// ── Cart Actions ──────────────────────────────

@riverpod
class CartActions extends _$CartActions {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> addItem({
    required String productId,
    required int quantity,
    required Map<String, String> selectedAttributes,
  }) async {
    state = const AsyncLoading();
    try {
      // TODO: Wire up CreateOrGetCart + AddCartItem mutations
      await Future.delayed(const Duration(milliseconds: 200));
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> removeItem(String cartItemId) async {
    // TODO: Wire up DeleteCartItem mutation
  }

  Future<void> updateQuantity(String cartItemId, int quantity) async {
    // TODO: Wire up UpdateCartItemQuantity mutation
  }
}
