import 'package:dartz/dartz.dart';
import 'package:axel_todos_app/core/error/failures.dart';
import 'package:axel_todos_app/core/usecases/usecase.dart';
import 'package:axel_todos_app/domain/entities/todo.dart';
import 'package:axel_todos_app/domain/repositories/todo_repository.dart';

class SearchTodos implements UseCase<List<Todo>, String> {
  final TodoRepository repository;

  SearchTodos(this.repository);

  @override
  Future<Either<Failure, List<Todo>>> call(String query) async {
    return await repository.searchTodos(query);
  }
}
