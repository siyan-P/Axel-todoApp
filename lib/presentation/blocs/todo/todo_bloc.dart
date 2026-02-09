import 'package:axel_todos_app/domain/entities/todo.dart';
import 'package:axel_todos_app/domain/usecases/get_todos.dart';
import 'package:axel_todos_app/domain/usecases/search_todos.dart';
import 'package:axel_todos_app/domain/usecases/toggle_favorite.dart';
import 'package:axel_todos_app/domain/usecases/update_todo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:rxdart/rxdart.dart';

part 'todo_event.dart';
part 'todo_state.dart';

const _throttleDuration = Duration(milliseconds: 100);

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final GetTodos _getTodos;
  final SearchTodos _searchTodos;
  final ToggleFavorite _toggleFavorite;
  final UpdateTodo _updateTodo;

  int _page = 1;
  static const int _limit = 20;

  TodoBloc({
    required GetTodos getTodos,
    required SearchTodos searchTodos,
    required ToggleFavorite toggleFavorite,
    required UpdateTodo updateTodo,
  }) : _getTodos = getTodos,
       _searchTodos = searchTodos,
       _toggleFavorite = toggleFavorite,
       _updateTodo = updateTodo,
       super(const TodoState()) {
    on<TodoFetch>(
      _onTodoFetch,
      transformer: (events, mapper) =>
          events.throttleTime(_throttleDuration).flatMap(mapper),
    );
    on<TodoRefresh>(_onTodoRefresh);
    on<TodoSearch>(_onTodoSearch);
    on<TodoUpdate>(_onTodoUpdate);
    on<TodoToggleFavorite>(_onTodoToggleFavorite);
  }

  Future<void> _onTodoFetch(TodoFetch event, Emitter<TodoState> emit) async {
    if (state.hasReachedMax) return;

    if (state.status == TodoStatus.initial) {
      final result = await _getTodos(
        GetTodosParams(page: _page, limit: _limit),
      );
      result.fold(
        (failure) => emit(
          state.copyWith(
            status: TodoStatus.failure,
            errorMessage: failure.message,
          ),
        ),
        (todos) {
          _page++;
          emit(
            state.copyWith(
              status: TodoStatus.success,
              todos: todos,
              hasReachedMax: todos.length < _limit,
            ),
          );
        },
      );
      return;
    }

    // Pagination
    final result = await _getTodos(GetTodosParams(page: _page, limit: _limit));
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: TodoStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (todos) {
        if (todos.isEmpty) {
          emit(state.copyWith(hasReachedMax: true));
        } else {
          _page++;
          emit(
            state.copyWith(
              status: TodoStatus.success,
              todos: List.of(state.todos)..addAll(todos),
              hasReachedMax: todos.length < _limit,
            ),
          );
        }
      },
    );
  }

  Future<void> _onTodoRefresh(
    TodoRefresh event,
    Emitter<TodoState> emit,
  ) async {
    _page = 1;
    emit(
      state.copyWith(
        status: TodoStatus.loading,
        hasReachedMax: false,
        todos: [],
      ),
    );
    add(TodoFetch());
  }

  Future<void> _onTodoSearch(TodoSearch event, Emitter<TodoState> emit) async {
    if (event.query.isEmpty) {
      add(TodoRefresh());
      return;
    }

    emit(state.copyWith(status: TodoStatus.loading, searchQuery: event.query));
    final result = await _searchTodos(event.query);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: TodoStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (todos) => emit(
        state.copyWith(
          status: TodoStatus.success,
          todos: todos,
          hasReachedMax: true,
        ),
      ),
    );
  }

  Future<void> _onTodoUpdate(TodoUpdate event, Emitter<TodoState> emit) async {
    // Optimistic update
    final updatedTodos = state.todos.map((todo) {
      return todo.id == event.todo.id ? event.todo : todo;
    }).toList();

    emit(state.copyWith(todos: updatedTodos));

    final result = await _updateTodo(event.todo);
    result.fold(
      (failure) {
        // Revert on failure
        final revertedTodos = state.todos.map((todo) {
          return todo.id == event.todo.id
              ? todo.copyWith(completed: !event.todo.completed)
              : todo;
        }).toList();
        emit(
          state.copyWith(
            todos: revertedTodos,
            errorMessage: "Failed to update todo",
          ),
        );
      },
      (_) {}, // Success, already updated
    );
  }

  Future<void> _onTodoToggleFavorite(
    TodoToggleFavorite event,
    Emitter<TodoState> emit,
  ) async {
    // Optimistic update
    final updatedTodos = state.todos.map((todo) {
      return todo.id == event.todo.id
          ? todo.copyWith(isFavorite: !todo.isFavorite)
          : todo;
    }).toList();

    emit(state.copyWith(todos: updatedTodos));

    final result = await _toggleFavorite(event.todo);
    result.fold(
      (failure) {
        // Revert on failure
        final revertedTodos = state.todos.map((todo) {
          return todo.id == event.todo.id
              ? todo.copyWith(isFavorite: !todo.isFavorite) // Toggle back
              : todo;
        }).toList();
        emit(
          state.copyWith(
            todos: revertedTodos,
            errorMessage: "Failed to update favorite",
          ),
        );
      },
      (_) {}, // Success, already updated
    );
  }
}
