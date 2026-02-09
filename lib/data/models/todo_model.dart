import 'package:axel_todos_app/domain/entities/todo.dart';

class TodoModel extends Todo {
  const TodoModel({
    required super.id,
    required super.userId,
    required super.title,
    required super.completed,
    super.isFavorite,
  });

  factory TodoModel.fromJson(Map<String, dynamic> json) {
    return TodoModel(
      id: json['id'] as int,
      userId: json['userId'] as int,
      title: json['title'] as String,
      completed: json['completed'] as bool,
      // isFavorite is not from API, so defaults to false or passed separately if mixing sources
      isFavorite: false,
    );
  }

  // For Local DB
  factory TodoModel.fromLocalJson(Map<String, dynamic> json) {
    return TodoModel(
      id: json['id'] as int,
      userId: json['userId'] as int,
      title: json['title'] as String,
      completed: (json['completed'] as int) == 1,
      isFavorite: (json['isFavorite'] as int) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'userId': userId, 'title': title, 'completed': completed};
  }

  Map<String, dynamic> toLocalJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'completed': completed ? 1 : 0,
      'isFavorite': isFavorite ? 1 : 0,
    };
  }

  TodoModel copyWithModel({
    int? id,
    int? userId,
    String? title,
    bool? completed,
    bool? isFavorite,
  }) {
    return TodoModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
