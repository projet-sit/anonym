// Configuration de navigation avec GoRouter
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:anonym_mobile/core/constants/app_constants.dart';
import 'package:anonym_mobile/features/auth/presentation/pages/splash_page.dart';
import 'package:anonym_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:anonym_mobile/features/auth/presentation/pages/register_page.dart';
import 'package:anonym_mobile/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:anonym_mobile/features/home/presentation/pages/home_page.dart';
import 'package:anonym_mobile/features/messages/presentation/pages/messages_page.dart';
import 'package:anonym_mobile/features/sharing/presentation/pages/share_page.dart';
import 'package:anonym_mobile/features/profile/presentation/pages/profile_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppConstants.splash,
  routes: [
    // Splash (redirige selon l'état d'authentification)
    GoRoute(path: AppConstants.splash, builder: (_, __) => const SplashPage()),

    // Auth
    GoRoute(path: AppConstants.login, builder: (_, __) => const LoginPage()),
    GoRoute(path: AppConstants.register, builder: (_, __) => const RegisterPage()),
    GoRoute(path: AppConstants.forgotPassword, builder: (_, __) => const ForgotPasswordPage()),

    // Shell avec navigation basse
    ShellRoute(
      builder: (context, state, child) => _MainShell(child: child),
      routes: [
        GoRoute(path: AppConstants.home, builder: (_, __) => const HomePage()),
        GoRoute(path: AppConstants.messages, builder: (_, __) => const MessagesPage()),
        GoRoute(
          path: AppConstants.share,
          builder: (_, state) => SharePage(
            initialMessageId: state.uri.queryParameters['messageId'],
          ),
        ),
        GoRoute(path: AppConstants.profile, builder: (_, __) => const ProfilePage()),
      ],
    ),
  ],
);

class _MainShell extends StatelessWidget {
  final Widget child;
  const _MainShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex(context),
        onTap: (index) => _onItemTapped(context, index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Messages'),
          BottomNavigationBarItem(icon: Icon(Icons.share), label: 'Partager'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    switch (location) {
      case AppConstants.messages:
        return 1;
      case AppConstants.share:
        return 2;
      case AppConstants.profile:
        return 3;
      default:
        return 0;
    }
  }

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(AppConstants.home);
      case 1:
        context.go(AppConstants.messages);
      case 2:
        context.go(AppConstants.share);
      case 3:
        context.go(AppConstants.profile);
    }
  }
}
