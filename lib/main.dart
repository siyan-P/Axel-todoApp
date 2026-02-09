import 'package:axel_todos_app/presentation/blocs/app/app_bloc.dart';
import 'package:axel_todos_app/presentation/blocs/theme/theme_bloc.dart';
import 'package:axel_todos_app/presentation/blocs/auth/auth_bloc.dart';
import 'package:axel_todos_app/presentation/blocs/todo/todo_bloc.dart';
import 'package:axel_todos_app/presentation/blocs/profile/profile_bloc.dart';
import 'package:axel_todos_app/presentation/blocs/settings/settings_bloc.dart';
import 'package:axel_todos_app/core/theme/app_theme.dart';
import 'package:axel_todos_app/init_dependencies.dart';
import 'package:axel_todos_app/presentation/routes/app_router.dart';
import 'package:axel_todos_app/core/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<ThemeBloc>()),
        BlocProvider(
          create: (_) => serviceLocator<AppBloc>()..add(AppStarted()),
        ),
        BlocProvider(create: (_) => serviceLocator<AuthBloc>()),
        BlocProvider(create: (_) => serviceLocator<TodoBloc>()),
        BlocProvider(create: (_) => serviceLocator<ProfileBloc>()),
        BlocProvider(create: (_) => serviceLocator<SettingsBloc>()),
      ],
      child: Builder(
        builder: (context) {
          return MultiBlocListener(
            listeners: [
              BlocListener<AppBloc, AppState>(
                listener: (context, state) {
                  if (state is AppAuthenticated) {
                    Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil(Routes.home, (route) => false);
                  } else if (state is AppUnauthenticated) {
                    Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil(Routes.login, (route) => false);
                  }
                },
              ),
              BlocListener<AuthBloc, AuthState>(
                listener: (context, state) {
                  if (state is AuthSuccess) {
                    Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil(Routes.home, (route) => false);
                  } else if (state is AuthInitial) {
                    // Optionally handle logout redirect if state resets to Initial
                    // But usually we trigger login screen on explicit logout event or AppUnauthenticated
                  }
                },
              ),
            ],
            child: BlocBuilder<ThemeBloc, ThemeState>(
              builder: (context, state) {
                final themeMode = (state is ThemeLoaded)
                    ? state.themeData
                    : AppTheme.lightThemeMode;
                return MaterialApp(
                  title: 'Axel Todos',
                  debugShowCheckedModeBanner: false,
                  theme: themeMode,
                  initialRoute: Routes.initial,
                  onGenerateRoute: AppRouter.onGenerateRoute,
                );
              },
            ),
          );
        },
      ),
    );
  }
}
