import 'package:dartz/dartz.dart';
import 'package:axel_todos_app/core/error/failures.dart';
import 'package:axel_todos_app/domain/entities/user.dart';

abstract class ProfileRepository {
  Future<Either<Failure, User>> updateProfile(User user);
  Future<Either<Failure, User>> getProfile(String userId);
}
