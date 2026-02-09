import 'package:dartz/dartz.dart';
import 'package:axel_todos_app/core/error/failures.dart';
import 'package:axel_todos_app/core/usecases/usecase.dart';
import 'package:axel_todos_app/domain/entities/user.dart';
import 'package:axel_todos_app/domain/repositories/auth_repository.dart';

class RegisterUser implements UseCase<User, RegisterUserParams> {
  final AuthRepository repository;

  RegisterUser(this.repository);

  @override
  Future<Either<Failure, User>> call(RegisterUserParams params) async {
    return await repository.register(
      name: params.name,
      email: params.email,
      password: params.password,
      username: params.username,
      dob: params.dob,
      imagePath: params.imagePath,
    );
  }
}

class RegisterUserParams {
  final String name;
  final String email;
  final String password;
  final String username;
  final DateTime? dob;
  final String? imagePath;

  RegisterUserParams({
    required this.name,
    required this.email,
    required this.password,
    required this.username,
    this.dob,
    this.imagePath,
  });
}
