import 'dart:convert';
import 'package:axel_todos_app/core/error/exceptions.dart';
import 'package:axel_todos_app/data/models/todo_model.dart';
import 'package:http/http.dart' as http;

abstract class TodoRemoteDataSource {
  Future<List<TodoModel>> getTodos(int page, int limit);
  Future<List<TodoModel>> searchTodos(String query);
  Future<TodoModel> updateTodo(TodoModel todo);
}

class TodoRemoteDataSourceImpl implements TodoRemoteDataSource {
  final http.Client client;

  TodoRemoteDataSourceImpl({required this.client});

  @override
  Future<List<TodoModel>> getTodos(int page, int limit) async {
    print('inside api call 0');
    try {
      final response = await client.get(
        Uri.parse(
          'https://jsonplaceholder.typicode.com/todos?_page=$page&_limit=$limit',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
        },
      );

      if (response.statusCode == 200) {
        print('inside api call 1');
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((e) => TodoModel.fromJson(e)).toList();
      } else {
        print('inside api call 2: Status ${response.statusCode}');
        print('Response body: ${response.body}');
        throw ServerException('Failed to load todos: ${response.statusCode}');
      }
    } on ServerException {
      rethrow;
    } catch (e) {
      print('inside api call 3 ${e.toString()}');
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<TodoModel>> searchTodos(String query) async {
    try {
      final response = await client.get(
        Uri.parse('https://jsonplaceholder.typicode.com/todos?q=$query'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
        },
      );

      if (response.statusCode == 200) {
        print('inside api call ${response.body}');
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((e) => TodoModel.fromJson(e)).toList();
      } else {
        throw ServerException('Failed to search todos: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<TodoModel> updateTodo(TodoModel todo) async {
    try {
      final response = await client.put(
        Uri.parse('https://jsonplaceholder.typicode.com/todos/${todo.id}'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
        },
        body: jsonEncode(todo.toJson()),
      );

      if (response.statusCode == 200) {
        return TodoModel.fromJson(json.decode(response.body));
      } else {
        throw ServerException('Failed to update todo: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
