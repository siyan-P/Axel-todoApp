import 'package:axel_todos_app/core/error/failures.dart';
import 'package:axel_todos_app/data/datasources/local/todo_local_data_source.dart';
import 'package:axel_todos_app/data/datasources/remote/todo_remote_data_source.dart';
import 'package:axel_todos_app/data/models/todo_model.dart';
import 'package:axel_todos_app/domain/entities/todo.dart';
import 'package:axel_todos_app/domain/repositories/todo_repository.dart';
import 'package:dartz/dartz.dart';

class TodoRepositoryImpl implements TodoRepository {
  final TodoRemoteDataSource remoteDataSource;
  final TodoLocalDataSource localDataSource;
  // NetworkInfo would be good here for "Offline First" check,
  // but for now we try remote, if fail, try local.

  TodoRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<Todo>>> getTodos(int page, int limit) async {
    try {
      // Try fetching from remote
      final remoteTodos = await remoteDataSource.getTodos(page, limit);

      // Cache them (upsert)
      await localDataSource.cacheTodos(remoteTodos);

      // Return combined data (we need to return what we have, but we just cached them)
      // Since `cacheTodos` preserves local favorites, retrieving from Local DB *after* cache
      // ensures we get the merged state (API data + Local isFavorite).
      // However, retrieving ALL from DB might be wrong if we only fetched a page.
      // But we want to return the exact list we fetched, but enriched with local favorite status.

      // Option A: Fetch enriched list from Local DB by IDs we just got.
      // Option B: Just map the remote list and check local DB for each? Too slow.
      // Option C: Optimistic return. We know `remoteTodos` has `isFavorite: false`.
      // We should really get the "merged" view.
      // Since I did UPSERT in local, the local DB has the truth.
      // So let's fetch these specific IDs from local DB to return the correct state.

      // Optimization: For this demo, since we only display a list, maybe we just return remoteTodos
      // but updated with `isFavorite` if we kept a separate set?
      // But simplest "source of truth" is the DB.
      // But `getTodos` in local DB returns *all* or *cached*.
      // We only fetched page `page`.

      // Let's iterate remoteTodos and `getTodoById` locally? n+1 query. logic.
      // Or just assume `cacheTodos` worked and we query back by IDs?
      // Actually, standard offline-first repository patterns often:
      // 1. Fetch Remote
      // 2. Cache
      // 3. Emit Local Stream (Reactive).

      // Since this is Future-based:
      // I'll fetch the updated list from local to ensure I have favorites.
      // But I can't easily query "the list I just inserted" without complex IDs query.

      // Compromise:
      // I'll return the `remoteTodos` maps to `Todo`
      // BUT I need `isFavorite`.
      // I'll do a batch query or just accept I won't see favorite status update *immediately*
      // if I just use `remoteTodos`.
      // Wait, `cacheTodos` updates the DB.
      // Let's rely on the UI to load favorites separately? No, it's one list.

      // Better approach for "Fetch, cache, and display":
      // Fetch Remote.
      // Map to Model.
      // For each item, checking if it is a favorite locally is tedious.
      // Let's load ALL favorites from local DB first (usually small set).
      // Then map the remote list and check against the set of favorite IDs.

      final favorites = await localDataSource.getFavoriteTodos();
      final favoriteIds = favorites.map((e) => e.id).toSet();

      final enrichedTodos = remoteTodos.map((model) {
        return model.copyWith(isFavorite: favoriteIds.contains(model.id));
      }).toList();

      return Right(enrichedTodos);
    } catch (e) {
      // Offline fallback
      // If server fails, we try to return cached data.
      // BUT `getTodos` logic implies pagination.
      // If we are offline, maybe we return ALL cached todos? OR just fail?
      // Prompt says "Offline support with cached data".
      // Let's return cached todos.
      try {
        final localTodos = await localDataSource.getCachedTodos();
        return Right(localTodos);
      } catch (e) {
        return Left(CacheFailure(e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, List<Todo>>> searchTodos(String query) async {
    try {
      final todos = await remoteDataSource.searchTodos(query);
      return Right(todos);
    } catch (e) {
      // Search local?
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Todo>> toggleFavorite(Todo todo) async {
    try {
      final newStatus = !todo.isFavorite;
      // We must cast to Model or create one.
      final updatedTodoModel = TodoModel(
        id: todo.id,
        userId: todo.userId,
        title: todo.title,
        completed: todo.completed,
        isFavorite: newStatus,
      );

      await localDataSource.updateTodo(updatedTodoModel);
      return Right(updatedTodoModel);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Todo>>> getFavoriteTodos() async {
    try {
      final todos = await localDataSource.getFavoriteTodos();
      return Right(todos);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> clearCache() async {
    try {
      await localDataSource.clearTodos();
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Todo>> updateTodo(Todo todo) async {
    try {
      // Map domain entity to model
      final todoModel = TodoModel(
        id: todo.id,
        userId: todo.userId,
        title: todo.title,
        completed: todo.completed,
        isFavorite: todo.isFavorite,
      );

      // 1. Update Remote
      final updatedRemoteFn = await remoteDataSource.updateTodo(todoModel);

      // 2. Update Local (merge remote result with local favorite)
      // Remote might not return isFavorite, or returns false (default).
      // We must preserve the local isFavorite status.
      final updatedLocal = updatedRemoteFn.copyWithModel(
        isFavorite: todo.isFavorite,
      );

      await localDataSource.updateTodo(updatedLocal);

      return Right(updatedLocal);
    } catch (e) {
      // If remote fails, we return failure.
      // UI should revert the optimistic update.
      return Left(ServerFailure(e.toString()));
    }
  }
}
