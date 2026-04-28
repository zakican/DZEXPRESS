import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

enum UserRole { buyer, entrepreneur, admin }

enum WilayaCode {
  w01, w02, w03, w04, w05, w06, w07, w08, w09, w10,
  w11, w12, w13, w14, w15, w16, w17, w18, w19, w20,
  w21, w22, w23, w24, w25, w26, w27, w28, w29, w30,
  w31, w32, w33, w34, w35, w36, w37, w38, w39, w40,
  w41, w42, w43, w44, w45, w46, w47, w48,
}

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    required String firebaseUid,
    required String email,
    String? phone,
    required String firstName,
    required String lastName,
    String? avatarUrl,
    @Default(UserRole.buyer) UserRole role,
    @Default('ar') String preferredLanguage,
    WilayaCode? wilaya,
    String? address,
    @Default(false) bool isVerified,
    @Default(true) bool isActive,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  const UserModel._();

  bool get isEntrepreneur => role == UserRole.entrepreneur;
  bool get isAdmin => role == UserRole.admin;
  String get fullName => '$firstName $lastName';
}
