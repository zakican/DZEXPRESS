import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_model.freezed.dart';
part 'product_model.g.dart';

enum ProductStatus { draft, active, outOfStock, archived }
enum ProductType { physical, service, digital }

@freezed
class ProductModel with _$ProductModel {
  const factory ProductModel({
    required String id,
    required String shopId,
    required String nameAr,
    String? nameFr,
    String? nameEn,
    String? descriptionAr,
    String? descriptionFr,
    String? descriptionEn,
    required double price,
    double? discountPrice,
    @Default('DZD') String currency,
    @Default(ProductType.physical) ProductType type,
    @Default(ProductStatus.draft) ProductStatus status,
    @Default(0) int stockQuantity,
    String? sku,
    required String mainImageUrl,
    @Default([]) List<String> imageUrls,
    @Default([]) List<ProductAttributeModel> attributes,
    @Default(0.0) double averageRating,
    @Default(0) int totalReviews,
    @Default(0) int totalSold,
    @Default(0) int viewCount,
    String? tags,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ProductModel;

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  const ProductModel._();

  bool get isAvailable => status == ProductStatus.active && (stockQuantity > 0 || type == ProductType.service);
  bool get hasDiscount => discountPrice != null && discountPrice! < price;
  double get effectivePrice => discountPrice ?? price;

  int get discountPercent {
    if (!hasDiscount) return 0;
    return (((price - discountPrice!) / price) * 100).round();
  }

  String localName(String languageCode) => switch (languageCode) {
    'fr' => nameFr ?? nameAr,
    'en' => nameEn ?? nameAr,
    _ => nameAr,
  };

  String? localDescription(String languageCode) => switch (languageCode) {
    'fr' => descriptionFr ?? descriptionAr,
    'en' => descriptionEn ?? descriptionAr,
    _ => descriptionAr,
  };

  List<String> get tagList =>
      tags?.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList() ?? [];
}

@freezed
class ProductAttributeModel with _$ProductAttributeModel {
  const factory ProductAttributeModel({
    required String id,
    required String nameAr,
    String? nameFr,
    String? nameEn,
    required String attributeType,
    @Default(false) bool isRequired,
    @Default([]) List<ProductAttributeValueModel> values,
  }) = _ProductAttributeModel;

  factory ProductAttributeModel.fromJson(Map<String, dynamic> json) =>
      _$ProductAttributeModelFromJson(json);

  const ProductAttributeModel._();

  String localName(String languageCode) => switch (languageCode) {
    'fr' => nameFr ?? nameAr,
    'en' => nameEn ?? nameAr,
    _ => nameAr,
  };
}

@freezed
class ProductAttributeValueModel with _$ProductAttributeValueModel {
  const factory ProductAttributeValueModel({
    required String id,
    required String attributeId,
    required String valueAr,
    String? valueFr,
    String? valueEn,
    @Default(0.0) double priceModifier,
    @Default(0) int stockQuantity,
  }) = _ProductAttributeValueModel;

  factory ProductAttributeValueModel.fromJson(Map<String, dynamic> json) =>
      _$ProductAttributeValueModelFromJson(json);

  const ProductAttributeValueModel._();

  String localValue(String languageCode) => switch (languageCode) {
    'fr' => valueFr ?? valueAr,
    'en' => valueEn ?? valueAr,
    _ => valueAr,
  };
}
