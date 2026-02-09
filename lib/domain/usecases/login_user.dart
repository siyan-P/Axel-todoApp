import 'package:dartz/dartz.dart';
import 'package:axel_todos_app/core/error/failures.dart';
import 'package:axel_todos_app/core/usecases/usecase.dart';
import 'package:axel_todos_app/domain/entities/user.dart';
import 'package:axel_todos_app/domain/repositories/auth_repository.dart';

class LoginUser implements UseCase<User, LoginUserParams> {
  final AuthRepository repository;

  LoginUser(this.repository);

  @override
  Future<Either<Failure, User>> call(LoginUserParams params) async {
    return await repository.login(
      emailOrUsername: params.emailOrUsername,
      password: params.password,
      rememberMe: params.rememberMe,
    );
  }
}

class LoginUserParams {
  final String emailOrUsername;
  final String password;
  final bool rememberMe;

  LoginUserParams({
    required this.emailOrUsername,
    required this.password,
    this.rememberMe = false,
  });
}
