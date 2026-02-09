import 'package:axel_todos_app/core/database/app_database.dart';
import 'package:axel_todos_app/core/error/exceptions.dart';
import 'package:axel_todos_app/data/models/user_model.dart';

abstract class ProfileLocalDataSource {
  Future<UserModel> updateProfile(UserModel user);
  Future<UserModel> getProfile(String userId);
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  final AppDatabase appDatabase;

  ProfileLocalDataSourceImpl(this.appDatabase);

  @override
  Future<UserModel> updateProfile(UserModel user) async {
    try {
      final db = await appDatabase.database;
      // We need to preserve password!
      // Since UserModel doesn't have password, we should fetching existing,
      // merge, or just use update with specific columns?
      // `update` with `toJson` will fail if columns don't match or keys don't match.
      // UserModel.toJson includes new fields.
      // But it does NOT include password.
      // If we blindly update, we might wipe password if we passed the whole object?
      // No, `toJson` returns a map. `password` is NOT in the map.
      // So sqflite `update` will ONLY update columns present in the map.
      // It will NOT touch `password` column if it's not in the map.

      await db.update(
        'users',
        user.toJson(),
        where: 'id = ?',
        whereArgs: [user.id],
      );

      return user;
    } catch (e) {
      throw DatabaseException(e.toString());
    }
  }

  @override
  Future<UserModel> getProfile(String userId) async {
    try {
      final db = await appDatabase.database;
      final maps = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );

      if (maps.isNotEmpty) {
        return UserModel.fromJson(maps.first);
      } else {
        throw const DatabaseException('User not found');
      }
    } catch (e) {
      throw DatabaseException(e.toString());
    }
  }
}
