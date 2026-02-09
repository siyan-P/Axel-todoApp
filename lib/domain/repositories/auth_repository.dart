import 'package:dartz/dartz.dart';
import 'package:axel_todos_app/core/error/failures.dart';
import 'package:axel_todos_app/domain/entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, User>> login({
    required String emailOrUsername,
    required String password,
    bool rememberMe = false,
  });
  Future<Either<Failure, User>> register({
    required String name,
    required String email,
    required String password,
    required String username,
    required DateTime? dob,
    required String? imagePath,
  });
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, User>> getCurrentUser();
}
