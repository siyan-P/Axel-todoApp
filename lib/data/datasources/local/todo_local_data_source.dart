import 'package:axel_todos_app/core/database/app_database.dart';
import 'package:axel_todos_app/core/error/exceptions.dart';
import 'package:axel_todos_app/data/models/todo_model.dart';

abstract class TodoLocalDataSource {
  Future<void> cacheTodos(List<TodoModel> todos);
  Future<List<TodoModel>> getCachedTodos();
  Future<void> updateTodo(TodoModel todo);
  Future<List<TodoModel>> getFavoriteTodos();
  Future<TodoModel?> getTodoById(int id);
  Future<void> clearTodos();
}

class TodoLocalDataSourceImpl implements TodoLocalDataSource {
  final AppDatabase appDatabase;

  TodoLocalDataSourceImpl(this.appDatabase);

  @override
  Future<void> cacheTodos(List<TodoModel> todos) async {
    try {
      final db = await appDatabase.database;
      final batch = db.batch();

      for (var todo in todos) {
        // We only want to update the cache. passing conflictAlgorithm replace might wipe isFavorite if we are not careful.
        // Strategy:
        // 1. Check if exists.
        // 2. If exists, update title/completed but KEEP isFavorite.
        // 3. If not, insert.
        // OR simpler:
        // Since API is master for title/completed, and Local is master for isFavorite.
        // When caching list from API, we should check if we have a local copy to preserve 'isFavorite'.
        // But doing this for a list is expensive if one by one.
        // However, Sqflite `insert` with `replace` wipes old row.
        // Better: Use `INSERT OR IGNORE` to keep local overrides? No, we want to update API data.
        // Correct way: Fetch existing "Favorites" IDs first, then map over new list and set isFavorite, then Replace.
        // BUT `getTodos` cache might overwrite local-only non-favorite data?
        // Actually, JSONPlaceholder doesn't store isFavorite.
        // So we should just merge.

        // Simpler approach for this demo:
        // We use `INSERT OR REPLACE` but we need to preserve `isFavorite`.
        // We can do: `INSERT INTO todos (...) VALUES (...) ON CONFLICT(id) DO UPDATE SET title=excluded.title, completed=excluded.completed`
        // Sqflite rawInsert support this syntax for SQLite versions that support it (most do now).

        batch.rawInsert(
          '''
          INSERT INTO todos (id, userId, title, completed, isFavorite, createdAt)
          VALUES (?, ?, ?, ?, 0, ?)
          ON CONFLICT(id) DO UPDATE SET
            title = excluded.title,
            completed = excluded.completed,
            userId = excluded.userId
          ''',
          [
            todo.id,
            todo.userId,
            todo.title,
            todo.completed ? 1 : 0,
            DateTime.now().toIso8601String(),
          ],
        );
      }

      await batch.commit(noResult: true);
    } catch (e) {
      throw DatabaseException(e.toString());
    }
  }

  @override
  Future<List<TodoModel>> getCachedTodos() async {
    try {
      final db = await appDatabase.database;
      final maps = await db.query('todos');
      return maps.map((e) => TodoModel.fromLocalJson(e)).toList();
    } catch (e) {
      throw DatabaseException(e.toString());
    }
  }

  @override
  Future<void> updateTodo(TodoModel todo) async {
    try {
      final db = await appDatabase.database;
      await db.update(
        'todos',
        todo.toLocalJson(),
        where: 'id = ?',
        whereArgs: [todo.id],
      );
    } catch (e) {
      throw DatabaseException(e.toString());
    }
  }

  @override
  Future<List<TodoModel>> getFavoriteTodos() async {
    try {
      final db = await appDatabase.database;
      final maps = await db.query(
        'todos',
        where: 'isFavorite = ?',
        whereArgs: [1],
      );
      return maps.map((e) => TodoModel.fromLocalJson(e)).toList();
    } catch (e) {
      throw DatabaseException(e.toString());
    }
  }

  @override
  Future<TodoModel?> getTodoById(int id) async {
    try {
      final db = await appDatabase.database;
      final maps = await db.query('todos', where: 'id = ?', whereArgs: [id]);
      if (maps.isNotEmpty) {
        return TodoModel.fromLocalJson(maps.first);
      }
      return null;
    } catch (e) {
      throw DatabaseException(e.toString());
    }
  }

  @override
  Future<void> clearTodos() async {
    try {
      final db = await appDatabase.database;
      await db.delete('todos');
    } catch (e) {
      throw DatabaseException(e.toString());
    }
  }
}
