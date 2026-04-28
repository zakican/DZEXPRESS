import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../auth/data/models/user_model.dart';

part 'shop_model.freezed.dart';
part 'shop_model.g.dart';

enum ShopStatus { pendingReview, active, suspended, closed }

@freezed
class ShopModel with _$ShopModel {
  const factory ShopModel({
    required String id,
    required String ownerId,
    required String nameAr,
    String? nameFr,
    String? nameEn,
    String? descriptionAr,
    String? descriptionFr,
    String? descriptionEn,
    String? logoUrl,
    String? bannerUrl,
    required String category,
    String? subCategory,
    required WilayaCode wilaya,
    required String address,
    double? latitude,
    double? longitude,
    String? phone,
    String? whatsapp,
    String? email,
    @Default(ShopStatus.pendingReview) ShopStatus status,
    @Default(false) bool isVerified,
    @Default(0.0) double averageRating,
    @Default(0) int totalReviews,
    @Default(0) int totalSales,
    @Default(false) bool deliveryAvailable,
    String? deliveryWilayas,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ShopModel;

  factory ShopModel.fromJson(Map<String, dynamic> json) => _$ShopModelFromJson(json);

  const ShopModel._();

  bool get isActive => status == ShopStatus.active;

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

  List<WilayaCode> get deliveryWilayaList {
    if (deliveryWilayas == null || deliveryWilayas!.isEmpty) return [];
    return deliveryWilayas!.split(',')
        .map((e) => WilayaCode.values.firstWhere(
          (w) => w.name.toUpperCase() == e.trim().toUpperCase(),
          orElse: () => WilayaCode.w16,
        ))
        .toList();
  }
}
