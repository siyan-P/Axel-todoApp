import 'package:dartz/dartz.dart';
import 'package:axel_todos_app/core/error/failures.dart';
import 'package:axel_todos_app/core/usecases/usecase.dart';
import 'package:axel_todos_app/domain/repositories/todo_repository.dart';

class ClearCache implements UseCase<void, NoParams> {
  final TodoRepository repository;

  ClearCache(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.clearCache();
  }
}
