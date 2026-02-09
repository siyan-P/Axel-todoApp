import 'package:axel_todos_app/core/error/exceptions.dart';
import 'package:axel_todos_app/core/error/failures.dart';
import 'package:axel_todos_app/data/datasources/local/profile_local_data_source.dart';
import 'package:axel_todos_app/data/models/user_model.dart';
import 'package:axel_todos_app/domain/entities/user.dart';
import 'package:axel_todos_app/domain/repositories/profile_repository.dart';
import 'package:dartz/dartz.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileLocalDataSource localDataSource;

  ProfileRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, User>> getProfile(String userId) async {
    try {
      final user = await localDataSource.getProfile(userId);
      return Right(user);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> updateProfile(User user) async {
    try {
      final userModel = UserModel(
        id: user.id,
        email: user.email,
        name: user.name,
        username: user.username,
        dob: user.dob,
        bio: user.bio,
        phone: user.phone,
        imagePath: user.imagePath,
      );
      final updatedUser = await localDataSource.updateProfile(userModel);
      return Right(updatedUser);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
