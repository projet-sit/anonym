import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'package:anonym_mobile/core/constants/app_constants.dart';
import 'package:anonym_mobile/core/network/api_client.dart';
import 'package:anonym_mobile/core/providers/app_providers.dart';
import 'package:anonym_mobile/core/theme/anonym_theme.dart';
import 'package:anonym_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:anonym_mobile/routing/app_router.dart';

final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

void main() {
  runApp(const ProviderScope(child: AnonymApp()));
}

class AnonymApp extends ConsumerWidget {
  const AnonymApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(authProvider);

    return MaterialApp.router(
      title: 'ANONYM',
      debugShowCheckedModeBanner: false,
      theme: AnonymThemeData.lightTheme(),
      darkTheme: AnonymThemeData.darkTheme(),
      themeMode: ThemeMode.light,
      routerConfig: appRouter,
      scaffoldMessengerKey: scaffoldMessengerKey,
      builder: (context, child) {
        return AnonymAppWrapper(child: child ?? const SizedBox.shrink());
      },
    );
  }
}

/// Enveloppe l'application et maintient la connexion WebSocket temps réel
/// (notifications) tant que l'utilisateur est authentifié.
class AnonymAppWrapper extends ConsumerStatefulWidget {
  final Widget child;
  const AnonymAppWrapper({super.key, required this.child});

  @override
  ConsumerState<AnonymAppWrapper> createState() => _AnonymAppWrapperState();
}

class _AnonymAppWrapperState extends ConsumerState<AnonymAppWrapper> {
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  String? _connectedToken;
  Timer? _pingTimer;

  @override
  void initState() {
    super.initState();
    ref.listenManual<AuthState>(authProvider, (previous, next) {
      _syncConnection(next.isAuthenticated);
    }, fireImmediately: true);
  }

  Future<void> _syncConnection(bool authenticated) async {
    if (!authenticated) {
      _disconnect();
      return;
    }
    final token = await ApiClient().getAccessToken();
    if (token == null || token.isEmpty) return;
    if (_connectedToken == token && _channel != null) return;
    _disconnect();
    _connectedToken = token;
    try {
      final channel = WebSocketChannel.connect(
        Uri.parse('${AppConstants.wsUrl}?token=$token'),
      );
      _channel = channel;
      _subscription = channel.stream.listen(
        (event) {
          if (!mounted) return;
          _onNotification(event);
        },
        onDone: () {
          _channel = null;
          _connectedToken = null;
        },
        onError: (_) {
          _channel = null;
          _connectedToken = null;
        },
      );
      _pingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
        try {
          channel.sink.add('ping');
        } catch (_) {
          // Connexion fermée : le prochain événement d'auth ou refresh reconnectera.
        }
      });
    } catch (_) {
      _connectedToken = null;
    }
  }

  void _onNotification(dynamic event) {
    if (event == null) return;
    final raw = event.toString();
    if (raw == 'pong' || raw == 'pong"') return;
    ref.invalidate(unreadNotificationsProvider);
    ref.invalidate(notificationsProvider);
    ref.invalidate(dashboardProvider);
    ref.invalidate(messagesProvider);
    scaffoldMessengerKey.currentState?.showSnackBar(
      const SnackBar(
        content: Text('Nouveau message anonyme reçu !'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _disconnect() {
    _pingTimer?.cancel();
    _pingTimer = null;
    _subscription?.cancel();
    _subscription = null;
    try {
      _channel?.sink.close();
    } catch (_) {
      // ignore
    }
    _channel = null;
    _connectedToken = null;
  }

  @override
  void dispose() {
    _disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
