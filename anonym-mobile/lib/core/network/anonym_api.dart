/// Service d'accès à l'API ANONYM.
import 'package:dio/dio.dart';

import 'package:anonym_mobile/core/network/api_client.dart';
import 'package:anonym_mobile/data/models.dart';

class PaymentResult {
  final bool ok;
  final String message;
  final int? statusCode;
  const PaymentResult({required this.ok, required this.message, this.statusCode});
}

class AnonymApi {
  final Dio _dio = ApiClient().dio;

  // ---------- Profil & lien ----------
  Future<UserProfile> getProfile() async {
    final r = await _dio.get('/users/me');
    return UserProfile.fromJson(Map<String, dynamic>.from(r.data as Map));
  }

  Future<UserProfile> updateProfile({
    String? displayName,
    String? biography,
    String? avatarUrl,
  }) async {
    final r = await _dio.put('/users/me', data: {
      'displayName': displayName,
      'biography': biography,
      'avatarUrl': avatarUrl,
    });
    return UserProfile.fromJson(Map<String, dynamic>.from(r.data as Map));
  }

  Future<AnonymousLink> getLink() async {
    final r = await _dio.get('/anonymous-links/me');
    return AnonymousLink.fromJson(Map<String, dynamic>.from(r.data as Map));
  }

  Future<AnonymousLink> setLinkActive(bool active) async {
    final r = await _dio.patch('/anonymous-links/status', data: {'active': active});
    return AnonymousLink.fromJson(Map<String, dynamic>.from(r.data as Map));
  }

  // ---------- Messages ----------
  Future<MessagePage> getMessages({
    int page = 0,
    int size = 20,
    bool unreadOnly = false,
    bool readOnly = false,
  }) async {
    final r = await _dio.get('/messages', queryParameters: {
      'page': page,
      'size': size,
      if (unreadOnly) 'unreadOnly': true,
      if (readOnly) 'readOnly': true,
    });
    return MessagePage.fromJson(Map<String, dynamic>.from(r.data as Map));
  }

  Future<void> markRead(String messageId) async {
    await _dio.patch('/messages/$messageId/read');
  }

  Future<void> deleteMessage(String messageId) async {
    await _dio.delete('/messages/$messageId');
  }

  Future<void> reportMessage(String messageId, String reason) async {
    await _dio.post('/messages/$messageId/report', queryParameters: {'reason': reason});
  }

  // ---------- Notifications ----------
  Future<int> getUnreadNotificationCount() async {
    final r = await _dio.get('/notifications/unread-count');
    final data = r.data;
    if (data is num) return data.toInt();
    return int.tryParse(data?.toString() ?? '') ?? 0;
  }

  Future<List<AppNotification>> getNotifications() async {
    final r = await _dio.get('/notifications', queryParameters: {'size': 30});
    final list = r.data as List? ?? const [];
    return list
        .whereType<Map>()
        .map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> markNotificationRead(String id) async {
    await _dio.patch('/notifications/$id/read');
  }

  // ---------- Abonnements & paiements ----------
  Future<CurrentSubscription> getMySubscription() async {
    final r = await _dio.get('/subscriptions/me');
    return CurrentSubscription.fromJson(Map<String, dynamic>.from(r.data as Map));
  }

  Future<List<SubscriptionPlan>> getPlans() async {
    final r = await _dio.get('/subscriptions/plans');
    final list = r.data as List? ?? const [];
    return list
        .whereType<Map>()
        .map((e) => SubscriptionPlan.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Initie un paiement Mobile Money. Le backend répond 503 tant que le
  /// fournisseur n'est pas configuré : aucun paiement factice n'est simulé.
  Future<PaymentResult> initiatePayment({
    required String provider,
    required String phoneNumber,
    required double amount,
  }) async {
    try {
      final r = await _dio.post('/payments/initiate', data: {
        'provider': provider,
        'phoneNumber': phoneNumber,
        'amount': amount,
      });
      final data = r.data is Map ? Map<String, dynamic>.from(r.data as Map) : <String, dynamic>{};
      return PaymentResult(
        ok: true,
        message: data['message']?.toString() ?? 'Paiement initié.',
        statusCode: r.statusCode,
      );
    } on DioException catch (e) {
      return PaymentResult(
        ok: false,
        message: ApiClient.errorMessage(e),
        statusCode: e.response?.statusCode,
      );
    }
  }
}
