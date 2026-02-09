import 'package:dartz/dartz.dart';
import 'package:axel_todos_app/core/error/failures.dart';
import 'package:axel_todos_app/core/usecases/usecase.dart';
import 'package:axel_todos_app/domain/entities/user.dart';
import 'package:axel_todos_app/domain/repositories/profile_repository.dart';

class GetProfile implements UseCase<User, String> {
  final ProfileRepository repository;

  GetProfile(this.repository);

  @override
  Future<Either<Failure, User>> call(String userId) async {
    return await repository.getProfile(userId);
  }
}
