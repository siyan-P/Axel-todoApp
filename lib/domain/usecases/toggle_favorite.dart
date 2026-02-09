import 'package:dartz/dartz.dart';
import 'package:axel_todos_app/core/error/failures.dart';
import 'package:axel_todos_app/core/usecases/usecase.dart';
import 'package:axel_todos_app/domain/entities/todo.dart';
import 'package:axel_todos_app/domain/repositories/todo_repository.dart';

class ToggleFavorite implements UseCase<Todo, Todo> {
  final TodoRepository repository;

  ToggleFavorite(this.repository);

  @override
  Future<Either<Failure, Todo>> call(Todo todo) async {
    return await repository.toggleFavorite(todo);
  }
}
