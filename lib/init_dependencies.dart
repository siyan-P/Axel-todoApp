import 'package:axel_todos_app/core/database/app_database.dart';
import 'package:axel_todos_app/data/datasources/local/auth_local_data_source.dart';
import 'package:axel_todos_app/data/datasources/local/profile_local_data_source.dart';
import 'package:axel_todos_app/data/datasources/local/todo_local_data_source.dart';
import 'package:axel_todos_app/data/datasources/remote/todo_remote_data_source.dart';
import 'package:axel_todos_app/data/repositories/auth_repository_impl.dart';
import 'package:axel_todos_app/data/repositories/profile_repository_impl.dart';
import 'package:axel_todos_app/data/repositories/todo_repository_impl.dart';
import 'package:axel_todos_app/domain/repositories/auth_repository.dart';
import 'package:axel_todos_app/domain/repositories/profile_repository.dart';
import 'package:axel_todos_app/domain/repositories/todo_repository.dart';
import 'package:axel_todos_app/domain/usecases/clear_cache.dart';
import 'package:axel_todos_app/domain/usecases/get_current_user.dart';
import 'package:axel_todos_app/domain/usecases/get_profile.dart';
import 'package:axel_todos_app/domain/usecases/get_todos.dart';
import 'package:axel_todos_app/domain/usecases/login_user.dart';
import 'package:axel_todos_app/domain/usecases/logout_user.dart';
import 'package:axel_todos_app/domain/usecases/register_user.dart';
import 'package:axel_todos_app/domain/usecases/search_todos.dart';
import 'package:axel_todos_app/domain/usecases/toggle_favorite.dart';
import 'package:axel_todos_app/domain/usecases/update_todo.dart';
import 'package:axel_todos_app/domain/usecases/update_profile.dart';
import 'package:axel_todos_app/presentation/blocs/app/app_bloc.dart';
import 'package:axel_todos_app/presentation/blocs/auth/auth_bloc.dart';
import 'package:axel_todos_app/presentation/blocs/profile/profile_bloc.dart';
import 'package:axel_todos_app/presentation/blocs/settings/settings_bloc.dart';
import 'package:axel_todos_app/presentation/blocs/theme/theme_bloc.dart';
import 'package:axel_todos_app/presentation/blocs/todo/todo_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

final serviceLocator = GetIt.instance;

Future<void> initDependencies() async {
  _initCore();
  _initAuth();
  _initTodos();
  _initProfile();
  _initSettings();

  final sharedPreferences = await SharedPreferences.getInstance();
  serviceLocator.registerLazySingleton(() => sharedPreferences);
  serviceLocator.registerLazySingleton(() => http.Client());
}

void _initCore() {
  serviceLocator.registerLazySingleton(() => AppDatabase());
  serviceLocator.registerFactory(() => ThemeBloc());
}

void _initAuth() {
  serviceLocator.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(
      appDatabase: serviceLocator(),
      sharedPreferences: serviceLocator(),
    ),
  );
  serviceLocator.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(serviceLocator()),
  );
  serviceLocator.registerLazySingleton(() => RegisterUser(serviceLocator()));
  serviceLocator.registerLazySingleton(() => LoginUser(serviceLocator()));
  serviceLocator.registerLazySingleton(() => LogoutUser(serviceLocator()));
  serviceLocator.registerLazySingleton(() => GetCurrentUser(serviceLocator()));

  serviceLocator.registerFactory(
    () => AuthBloc(
      loginUser: serviceLocator(),
      registerUser: serviceLocator(),
      logoutUser: serviceLocator(),
    ),
  );

  serviceLocator.registerLazySingleton(
    () => AppBloc(getCurrentUser: serviceLocator()),
  );
}

void _initTodos() {
  serviceLocator.registerLazySingleton<TodoRemoteDataSource>(
    () => TodoRemoteDataSourceImpl(client: serviceLocator()),
  );
  serviceLocator.registerLazySingleton<TodoLocalDataSource>(
    () => TodoLocalDataSourceImpl(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<TodoRepository>(
    () => TodoRepositoryImpl(
      remoteDataSource: serviceLocator(),
      localDataSource: serviceLocator(),
    ),
  );
  serviceLocator.registerLazySingleton(() => GetTodos(serviceLocator()));
  serviceLocator.registerLazySingleton(() => SearchTodos(serviceLocator()));
  serviceLocator.registerLazySingleton(() => ToggleFavorite(serviceLocator()));
  serviceLocator.registerLazySingleton(() => UpdateTodo(serviceLocator()));
  serviceLocator.registerLazySingleton(() => ClearCache(serviceLocator()));

  serviceLocator.registerFactory(
    () => TodoBloc(
      getTodos: serviceLocator(),
      searchTodos: serviceLocator(),
      toggleFavorite: serviceLocator(),
      updateTodo: serviceLocator(),
    ),
  );
}

void _initProfile() {
  serviceLocator.registerLazySingleton<ProfileLocalDataSource>(
    () => ProfileLocalDataSourceImpl(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(serviceLocator()),
  );

  serviceLocator.registerLazySingleton(() => GetProfile(serviceLocator()));
  serviceLocator.registerLazySingleton(() => UpdateProfile(serviceLocator()));

  serviceLocator.registerFactory(
    () => ProfileBloc(
      getProfile: serviceLocator(),
      updateProfile: serviceLocator(),
    ),
  );
}

void _initSettings() {
  serviceLocator.registerFactory(
    () => SettingsBloc(clearCache: serviceLocator()),
  );
}
