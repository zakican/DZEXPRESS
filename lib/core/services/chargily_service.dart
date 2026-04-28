import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../constants/app_constants.dart';

part 'chargily_service.g.dart';

// ─────────────────────────────────────────────
//  Chargily Pay V2 — Dart Service
// ─────────────────────────────────────────────

enum ChargilyEnvironment { test, production }

class ChargilyConfig {
  final String apiKey;
  final String apiSecret;
  final ChargilyEnvironment environment;

  const ChargilyConfig({
    required this.apiKey,
    required this.apiSecret,
    this.environment = ChargilyEnvironment.production,
  });

  String get baseUrl => environment == ChargilyEnvironment.production
      ? AppConstants.chargilyBaseUrl
      : AppConstants.chargilyTestBaseUrl;
}

// ── DTOs ──────────────────────────────────────

class ChargilyCustomer {
  final String name;
  final String email;
  final String? phone;
  final Map<String, String>? address;

  const ChargilyCustomer({
    required this.name,
    required this.email,
    this.phone,
    this.address,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    if (phone != null) 'phone': phone,
    if (address != null) 'address': address,
  };
}

class ChargilyItem {
  final String name;
  final double price;
  final int quantity;

  const ChargilyItem({
    required this.name,
    required this.price,
    required this.quantity,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'price': price,
    'quantity': quantity,
  };
}

class ChargilyCheckoutRequest {
  final String amount;
  final String currency;
  final String locale;
  final String description;
  final String successUrl;
  final String failureUrl;
  final String? webhookEndpoint;
  final ChargilyCustomer? customer;
  final List<ChargilyItem>? items;
  final Map<String, dynamic>? metadata;

  const ChargilyCheckoutRequest({
    required this.amount,
    required this.currency,
    required this.successUrl,
    required this.failureUrl,
    this.description = '',
    this.locale = 'ar',
    this.webhookEndpoint,
    this.customer,
    this.items,
    this.metadata,
  });

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'currency': currency,
    'locale': locale,
    'description': description,
    'success_url': successUrl,
    'failure_url': failureUrl,
    if (webhookEndpoint != null) 'webhook_endpoint': webhookEndpoint,
    if (customer != null) 'customer': customer!.toJson(),
    if (items != null) 'items': items!.map((i) => i.toJson()).toList(),
    if (metadata != null) 'metadata': metadata,
  };
}

class ChargilyCheckoutResponse {
  final String id;
  final String checkoutUrl;
  final String status;
  final double amount;
  final String currency;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;

  const ChargilyCheckoutResponse({
    required this.id,
    required this.checkoutUrl,
    required this.status,
    required this.amount,
    required this.currency,
    this.metadata,
    required this.createdAt,
  });

  factory ChargilyCheckoutResponse.fromJson(Map<String, dynamic> json) =>
      ChargilyCheckoutResponse(
        id: json['id'] as String,
        checkoutUrl: json['checkout_url'] as String,
        status: json['status'] as String,
        amount: (json['amount'] as num).toDouble(),
        currency: json['currency'] as String,
        metadata: json['metadata'] as Map<String, dynamic>?,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          (json['created_at'] as int) * 1000,
        ),
      );
}

class ChargilyWebhookPayload {
  final String id;
  final String type;
  final Map<String, dynamic> data;

  const ChargilyWebhookPayload({
    required this.id,
    required this.type,
    required this.data,
  });

  factory ChargilyWebhookPayload.fromJson(Map<String, dynamic> json) =>
      ChargilyWebhookPayload(
        id: json['id'] as String,
        type: json['type'] as String,
        data: json['data'] as Map<String, dynamic>,
      );

  bool get isPaymentSuccess => type == 'checkout.paid';
  bool get isPaymentFailed => type == 'checkout.failed';

  String? get checkoutId => data['id'] as String?;
  double? get paidAmount => (data['paid_amount'] as num?)?.toDouble();
  String? get invoiceId => data['invoice_id'] as String?;
}

// ── Service ───────────────────────────────────

class ChargilyService {
  final Dio _dio;
  final ChargilyConfig _config;

  ChargilyService(this._config)
      : _dio = Dio(
          BaseOptions(
            baseUrl: _config.baseUrl,
            headers: {
              'Authorization': 'Bearer ${_config.apiKey}',
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
          ),
        ) {
    _dio.interceptors.add(LogInterceptor(responseBody: true));
  }

  /// Step 1: Create a checkout session.
  /// Returns a checkout URL to redirect the user to the Chargily payment page.
  Future<ChargilyCheckoutResponse> createCheckout(
    ChargilyCheckoutRequest request,
  ) async {
    try {
      final response = await _dio.post(
        '/checkouts',
        data: request.toJson(),
      );
      return ChargilyCheckoutResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Retrieve an existing checkout by its ID.
  Future<ChargilyCheckoutResponse> getCheckout(String checkoutId) async {
    try {
      final response = await _dio.get('/checkouts/$checkoutId');
      return ChargilyCheckoutResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Retrieve the balance of the merchant account.
  Future<Map<String, dynamic>> getBalance() async {
    try {
      final response = await _dio.get('/balance');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ── Webhook Verification ──────────────────────

  /// Step 2 (server-side / Cloud Function):
  /// Verify that an incoming webhook request is genuinely from Chargily.
  /// Uses HMAC-SHA256 signature check.
  ///
  /// [payload]   — raw request body as a String
  /// [signature] — value of the `Signature` header from the request
  static bool verifyWebhookSignature({
    required String payload,
    required String signature,
    required String apiSecret,
  }) {
    final key = utf8.encode(apiSecret);
    final bytes = utf8.encode(payload);
    final hmac = Hmac(sha256, key);
    final digest = hmac.convert(bytes);
    final computed = digest.toString();
    return computed == signature;
  }

  // ── Error Handling ────────────────────────────

  ChargilyException _handleDioError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      final message = data is Map ? (data['message'] ?? 'Unknown error') : 'API error';
      return ChargilyException(
        message: message.toString(),
        statusCode: e.response!.statusCode,
      );
    }
    return ChargilyException(
      message: e.message ?? 'Network error',
      statusCode: null,
    );
  }
}

class ChargilyException implements Exception {
  final String message;
  final int? statusCode;
  const ChargilyException({required this.message, this.statusCode});

  @override
  String toString() => 'ChargilyException[$statusCode]: $message';
}

// ── Riverpod Provider ─────────────────────────

@riverpod
ChargilyService chargilyService(Ref ref) {
  // In production, load apiKey/secret from secure storage or remote config.
  // For shop-specific payments, inject the shop's own Chargily credentials.
  return ChargilyService(
    const ChargilyConfig(
      apiKey: String.fromEnvironment('CHARGILY_API_KEY'),
      apiSecret: String.fromEnvironment('CHARGILY_API_SECRET'),
      environment: ChargilyEnvironment.production,
    ),
  );
}

/// Factory that creates a ChargilyService scoped to a specific shop's credentials.
ChargilyService chargilyServiceForShop({
  required String apiKey,
  required String apiSecret,
  ChargilyEnvironment env = ChargilyEnvironment.production,
}) =>
    ChargilyService(
      ChargilyConfig(apiKey: apiKey, apiSecret: apiSecret, environment: env),
    );
