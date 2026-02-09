import 'package:dartz/dartz.dart';
import 'package:axel_todos_app/core/error/failures.dart';
import 'package:axel_todos_app/domain/entities/todo.dart';

abstract class TodoRepository {
  Future<Either<Failure, List<Todo>>> getTodos(int page, int limit);
  Future<Either<Failure, List<Todo>>> searchTodos(String query);
  Future<Either<Failure, Todo>> toggleFavorite(Todo todo);
  Future<Either<Failure, List<Todo>>> getFavoriteTodos();
  Future<Either<Failure, Todo>> updateTodo(Todo todo);
  Future<Either<Failure, void>> clearCache();
}
