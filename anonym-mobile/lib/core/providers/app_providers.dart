/// Providers Riverpod de l'application ANONYM (données réelles via API).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:anonym_mobile/core/network/anonym_api.dart';
import 'package:anonym_mobile/core/network/api_client.dart';
import 'package:anonym_mobile/data/models.dart';

final apiProvider = Provider<AnonymApi>((ref) => AnonymApi());

// ---------- Profil / lien ----------
final profileProvider = FutureProvider.autoDispose<UserProfile>((ref) async {
  return ref.watch(apiProvider).getProfile();
});

final linkProvider = FutureProvider.autoDispose<AnonymousLink>((ref) async {
  return ref.watch(apiProvider).getLink();
});

// ---------- Tableau de bord ----------
final dashboardProvider = FutureProvider.autoDispose<DashboardData>((ref) async {
  final api = ref.watch(apiProvider);
  final results = await Future.wait([
    api.getProfile(),
    api.getLink(),
    api.getMessages(page: 0, size: 3),
    api.getMessages(page: 0, size: 1, unreadOnly: true),
    api.getUnreadNotificationCount(),
  ]);
  return DashboardData(
    profile: results[0] as UserProfile,
    link: results[1] as AnonymousLink,
    recentMessages: (results[2] as MessagePage).content,
    totalMessages: (results[2] as MessagePage).totalElements,
    unreadCount: (results[3] as MessagePage).totalElements,
    unreadNotifications: results[4] as int,
  );
});

// ---------- Notifications ----------
final notificationsProvider = FutureProvider.autoDispose<List<AppNotification>>((ref) async {
  return ref.watch(apiProvider).getNotifications();
});

final unreadNotificationsProvider = FutureProvider.autoDispose<int>((ref) async {
  return ref.watch(apiProvider).getUnreadNotificationCount();
});

// ---------- Abonnements ----------
final plansProvider = FutureProvider.autoDispose<List<SubscriptionPlan>>((ref) async {
  return ref.watch(apiProvider).getPlans();
});

final subscriptionProvider = FutureProvider.autoDispose<CurrentSubscription>((ref) async {
  return ref.watch(apiProvider).getMySubscription();
});

// ---------- Boîte de réception ----------
enum MessageFilter { all, unread, read }

class MessagesState {
  final List<AnonymMessage> items;
  final int totalElements;
  final int totalPages;
  final int currentPage;
  final MessageFilter filter;
  final bool isLoading;
  final bool isLoadingMore;
  final bool initialized;
  final String? error;

  const MessagesState({
    this.items = const [],
    this.totalElements = 0,
    this.totalPages = 0,
    this.currentPage = 0,
    this.filter = MessageFilter.all,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.initialized = false,
    this.error,
  });

  bool get hasMore => currentPage + 1 < totalPages;

  MessagesState copyWith({
    List<AnonymMessage>? items,
    int? totalElements,
    int? totalPages,
    int? currentPage,
    MessageFilter? filter,
    bool? isLoading,
    bool? isLoadingMore,
    bool? initialized,
    String? error,
    bool clearError = false,
  }) {
    return MessagesState(
      items: items ?? this.items,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      filter: filter ?? this.filter,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      initialized: initialized ?? this.initialized,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class MessagesNotifier extends StateNotifier<MessagesState> {
  static const int _pageSize = 10;
  final AnonymApi _api;

  MessagesNotifier(this._api) : super(const MessagesState());

  Future<void> load({bool refresh = false}) async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final page = await _api.getMessages(
        page: 0,
        size: _pageSize,
        unreadOnly: state.filter == MessageFilter.unread,
        readOnly: state.filter == MessageFilter.read,
      );
      state = state.copyWith(
        items: page.content,
        totalElements: page.totalElements,
        totalPages: page.totalPages,
        currentPage: page.currentPage,
        isLoading: false,
        initialized: true,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        initialized: true,
        error: ApiClient.errorMessage(e),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.currentPage + 1;
      final page = await _api.getMessages(
        page: nextPage,
        size: _pageSize,
        unreadOnly: state.filter == MessageFilter.unread,
        readOnly: state.filter == MessageFilter.read,
      );
      state = state.copyWith(
        items: [...state.items, ...page.content],
        totalElements: page.totalElements,
        totalPages: page.totalPages,
        currentPage: page.currentPage,
        isLoadingMore: false,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: ApiClient.errorMessage(e));
    }
  }

  Future<void> setFilter(MessageFilter filter) async {
    if (state.filter == filter) return;
    state = state.copyWith(filter: filter, items: const [], initialized: false);
    await load();
  }

  void _replaceItem(AnonymMessage updated) {
    state = state.copyWith(
      items: state.items.map((m) => m.id == updated.id ? updated : m).toList(),
    );
  }

  Future<void> markRead(AnonymMessage message) async {
    if (message.isRead) return;
    try {
      await _api.markRead(message.id);
      if (state.filter == MessageFilter.unread) {
        state = state.copyWith(
          items: state.items.where((m) => m.id != message.id).toList(),
          totalElements: state.totalElements > 0 ? state.totalElements - 1 : 0,
        );
      } else {
        _replaceItem(AnonymMessage(
          id: message.id,
          content: message.content,
          senderSignature: message.senderSignature,
          isRead: true,
          createdAt: message.createdAt,
          readAt: DateTime.now(),
        ));
      }
    } catch (_) {
      rethrow;
    }
  }

  Future<void> delete(AnonymMessage message) async {
    await _api.deleteMessage(message.id);
    state = state.copyWith(
      items: state.items.where((m) => m.id != message.id).toList(),
      totalElements: state.totalElements > 0 ? state.totalElements - 1 : 0,
    );
  }

  Future<void> report(AnonymMessage message, String reason) async {
    await _api.reportMessage(message.id, reason);
  }
}

final messagesProvider =
    StateNotifierProvider.autoDispose<MessagesNotifier, MessagesState>((ref) {
  return MessagesNotifier(ref.watch(apiProvider));
});
