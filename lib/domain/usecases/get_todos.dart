import 'package:dartz/dartz.dart';
import 'package:axel_todos_app/core/error/failures.dart';
import 'package:axel_todos_app/core/usecases/usecase.dart';
import 'package:axel_todos_app/domain/entities/todo.dart';
import 'package:axel_todos_app/domain/repositories/todo_repository.dart';

class GetTodos implements UseCase<List<Todo>, GetTodosParams> {
  final TodoRepository repository;

  GetTodos(this.repository);

  @override
  Future<Either<Failure, List<Todo>>> call(GetTodosParams params) async {
    return await repository.getTodos(params.page, params.limit);
  }
}

class GetTodosParams {
  final int page;
  final int limit;

  GetTodosParams({this.page = 1, this.limit = 20});
}
