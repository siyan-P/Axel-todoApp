part of 'app_bloc.dart';

// Needs User entity, but since it's a part file, imports are in app_bloc.dart
// Wait, user entity is imported in app_bloc.dart, so it should be available here?
// No, part files share imports. app_bloc.dart imports User. So it's fine.

sealed class AppState extends Equatable {
  const AppState();

  @override
  List<Object> get props => [];
}

final class AppInitial extends AppState {}

final class AppAuthenticated extends AppState {
  final User user;

  const AppAuthenticated(this.user);

  @override
  List<Object> get props => [user];
}

final class AppUnauthenticated extends AppState {}
