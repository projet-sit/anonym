/// Modèles de données de l'API ANONYM.
library;

DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString())?.toLocal();
}

class UserProfile {
  final String id;
  final String username;
  final String email;
  final String? displayName;
  final String? avatarUrl;
  final String? biography;
  final String? publicLink;
  final DateTime? createdAt;

  const UserProfile({
    required this.id,
    required this.username,
    required this.email,
    this.displayName,
    this.avatarUrl,
    this.biography,
    this.publicLink,
    this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id']?.toString() ?? '',
        username: json['username']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        displayName: json['displayName']?.toString(),
        avatarUrl: json['avatarUrl']?.toString(),
        biography: json['biography']?.toString(),
        publicLink: json['publicLink']?.toString(),
        createdAt: _parseDate(json['createdAt']),
      );

  String get name => (displayName != null && displayName!.trim().isNotEmpty)
      ? displayName!.trim()
      : username;
}

class AnonymousLink {
  final String publicToken;
  final String linkUrl;
  final bool isActive;

  const AnonymousLink({
    required this.publicToken,
    required this.linkUrl,
    required this.isActive,
  });

  factory AnonymousLink.fromJson(Map<String, dynamic> json) => AnonymousLink(
        publicToken: json['publicToken']?.toString() ?? '',
        linkUrl: json['linkUrl']?.toString() ?? '',
        isActive: json['isActive'] == true,
      );
}

class AnonymMessage {
  final String id;
  final String content;
  final String? senderSignature;
  final bool isRead;
  final DateTime? createdAt;
  final DateTime? readAt;

  const AnonymMessage({
    required this.id,
    required this.content,
    this.senderSignature,
    this.isRead = false,
    this.createdAt,
    this.readAt,
  });

  factory AnonymMessage.fromJson(Map<String, dynamic> json) => AnonymMessage(
        id: json['id']?.toString() ?? '',
        content: json['content']?.toString() ?? '',
        senderSignature: json['senderSignature']?.toString(),
        isRead: json['isRead'] == true,
        createdAt: _parseDate(json['createdAt']),
        readAt: _parseDate(json['readAt']),
      );
}

class MessagePage {
  final List<AnonymMessage> content;
  final int totalPages;
  final int totalElements;
  final int currentPage;

  const MessagePage({
    required this.content,
    required this.totalPages,
    required this.totalElements,
    required this.currentPage,
  });

  factory MessagePage.fromJson(Map<String, dynamic> json) => MessagePage(
        content: (json['content'] as List? ?? const [])
            .whereType<Map>()
            .map((m) => AnonymMessage.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
        totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
        totalElements: (json['totalElements'] as num?)?.toInt() ?? 0,
        currentPage: (json['currentPage'] as num?)?.toInt() ?? 0,
      );
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final bool isRead;
  final String type;
  final DateTime? createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.isRead = false,
    this.type = 'MESSAGE',
    this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        body: json['body']?.toString() ?? '',
        isRead: json['isRead'] == true,
        type: json['type']?.toString() ?? 'MESSAGE',
        createdAt: _parseDate(json['createdAt']),
      );
}

class SubscriptionPlan {
  final String id;
  final String name;
  final double price;
  final String currency;
  final List<String> features;

  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.features,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) => SubscriptionPlan(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        currency: json['currency']?.toString() ?? 'XOF',
        features: (json['features'] as List? ?? const [])
            .map((e) => e.toString())
            .toList(),
      );
}

class CurrentSubscription {
  final String plan;
  final String status;
  final DateTime? expiresAt;

  const CurrentSubscription({required this.plan, required this.status, this.expiresAt});

  factory CurrentSubscription.fromJson(Map<String, dynamic> json) => CurrentSubscription(
        plan: json['plan']?.toString() ?? 'free',
        status: json['status']?.toString() ?? 'active',
        expiresAt: _parseDate(json['expiresAt']),
      );
}

class DashboardData {
  final UserProfile profile;
  final AnonymousLink link;
  final List<AnonymMessage> recentMessages;
  final int totalMessages;
  final int unreadCount;
  final int unreadNotifications;

  const DashboardData({
    required this.profile,
    required this.link,
    required this.recentMessages,
    required this.totalMessages,
    required this.unreadCount,
    required this.unreadNotifications,
  });
}
