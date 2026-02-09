part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthLoginRequested extends AuthEvent {
  final String emailOrUsername;
  final String password;
  final bool rememberMe;

  const AuthLoginRequested({
    required this.emailOrUsername,
    required this.password,
    this.rememberMe = false,
  });

  @override
  List<Object?> get props => [emailOrUsername, password, rememberMe];
}

class AuthRegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String username;
  final DateTime? dob;
  final String? imagePath;

  const AuthRegisterRequested({
    required this.name,
    required this.email,
    required this.password,
    required this.username,
    this.dob,
    this.imagePath,
  });

  @override
  List<Object?> get props => [name, email, password, username, dob, imagePath];
}

class AuthLogoutRequested extends AuthEvent {}
