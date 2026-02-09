import 'package:dartz/dartz.dart';
import 'package:axel_todos_app/core/error/exceptions.dart';
import 'package:axel_todos_app/core/error/failures.dart';
import 'package:axel_todos_app/data/datasources/local/auth_local_data_source.dart';
import 'package:axel_todos_app/domain/entities/user.dart';
import 'package:axel_todos_app/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl(this.localDataSource);

  @override
  @override
  Future<Either<Failure, User>> login({
    required String emailOrUsername,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final user = await localDataSource.login(
        emailOrUsername,
        password,
        rememberMe: rememberMe,
      );
      return Right(user);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> register({
    required String name,
    required String email,
    required String password,
    required String username,
    required DateTime? dob,
    required String? imagePath,
  }) async {
    try {
      final user = await localDataSource.register(
        name: name,
        email: email,
        password: password,
        username: username,
        dob: dob,
        imagePath: imagePath,
      );
      return Right(user);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await localDataSource.logout();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    try {
      final user = await localDataSource.getCurrentUser();
      if (user != null) {
        return Right(user);
      } else {
        return const Left(CacheFailure('No user logged in'));
      }
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
