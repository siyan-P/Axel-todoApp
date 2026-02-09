part of 'todo_bloc.dart';

sealed class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object> get props => [];
}

final class TodoFetch extends TodoEvent {}

final class TodoRefresh extends TodoEvent {}

final class TodoSearch extends TodoEvent {
  final String query;
  const TodoSearch(this.query);

  @override
  List<Object> get props => [query];
}

final class TodoUpdate extends TodoEvent {
  final Todo todo;

  const TodoUpdate(this.todo);

  @override
  List<Object> get props => [todo];
}

final class TodoToggleFavorite extends TodoEvent {
  final Todo todo;
  const TodoToggleFavorite(this.todo);

  @override
  List<Object> get props => [todo];
}
