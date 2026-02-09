import 'package:axel_todos_app/core/routes/routes.dart';
import 'package:axel_todos_app/presentation/screens/auth/login_screen.dart';
import 'package:axel_todos_app/presentation/screens/auth/register_screen.dart';
import 'package:axel_todos_app/presentation/screens/settings/settings_screen.dart';
import 'package:axel_todos_app/presentation/screens/home/home_screen.dart';
import 'package:axel_todos_app/presentation/screens/profile/profile_screen.dart';
import 'package:axel_todos_app/presentation/screens/splash/splash_screen.dart';
import 'package:flutter/material.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.initial:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case Routes.login:
        return _buildFadeRoute(const LoginScreen(), settings);
      case Routes.register:
        return _buildFadeRoute(const RegisterScreen(), settings);
      case Routes.home:
        return _buildFadeRoute(const HomeScreen(), settings);
      case Routes.settings:
        return _buildSlideRoute(const SettingsScreen(), settings);
      case Routes.profile:
        return _buildSlideRoute(const ProfileScreen(), settings);
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }

  static PageRouteBuilder _buildFadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  static PageRouteBuilder _buildSlideRoute(
    Widget page,
    RouteSettings settings,
  ) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        );
      },
    );
  }
}
