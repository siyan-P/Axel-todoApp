part of 'todo_bloc.dart';

enum TodoStatus { initial, loading, success, failure }

final class TodoState extends Equatable {
  final TodoStatus status;
  final List<Todo> todos;
  final bool hasReachedMax;
  final String? errorMessage;
  final String searchQuery;

  const TodoState({
    this.status = TodoStatus.initial,
    this.todos = const <Todo>[],
    this.hasReachedMax = false,
    this.errorMessage,
    this.searchQuery = '',
  });

  TodoState copyWith({
    TodoStatus? status,
    List<Todo>? todos,
    bool? hasReachedMax,
    String? errorMessage,
    String? searchQuery,
  }) {
    return TodoState(
      status: status ?? this.status,
      todos: todos ?? this.todos,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      errorMessage: errorMessage ?? this.errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
    status,
    todos,
    hasReachedMax,
    errorMessage,
    searchQuery,
  ];
}
