import 'package:axel_todos_app/core/error/failures.dart';
import 'package:axel_todos_app/core/usecases/usecase.dart';
import 'package:axel_todos_app/domain/entities/todo.dart';
import 'package:axel_todos_app/domain/repositories/todo_repository.dart';
import 'package:dartz/dartz.dart';

class UpdateTodo implements UseCase<Todo, Todo> {
  final TodoRepository repository;

  UpdateTodo(this.repository);

  @override
  Future<Either<Failure, Todo>> call(Todo params) async {
    return await repository.updateTodo(params);
  }
}
