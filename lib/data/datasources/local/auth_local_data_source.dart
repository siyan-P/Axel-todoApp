import 'package:axel_todos_app/core/database/app_database.dart';
import 'package:axel_todos_app/core/error/exceptions.dart';
import 'package:axel_todos_app/data/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

abstract class AuthLocalDataSource {
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String username,
    required DateTime? dob,
    required String? imagePath,
  });
  Future<UserModel> login(
    String email,
    String password, {
    bool rememberMe = false,
  });
  Future<void> logout();
  Future<UserModel?> getCurrentUser();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final AppDatabase appDatabase;
  final SharedPreferences sharedPreferences;

  AuthLocalDataSourceImpl({
    required this.appDatabase,
    required this.sharedPreferences,
  });

  static const String _cachedUserIdKey = 'CACHED_USER_ID';
  static const String _keyFailedAttempts = 'FAILED_LOGIN_ATTEMPTS';
  static const String _keyLockoutTimestamp = 'LOCKOUT_TIMESTAMP';
  static const String _keyRememberMe = 'REMEMBER_ME';

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String username,
    required DateTime? dob,
    required String? imagePath,
  }) async {
    try {
      final db = await appDatabase.database;

      // Check if email exists
      final existingEmail = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );

      if (existingEmail.isNotEmpty) {
        throw const DatabaseException('User with this email already exists');
      }

      // Check if username exists
      final existingUsername = await db.query(
        'users',
        where: 'username = ?',
        whereArgs: [username],
      );

      if (existingUsername.isNotEmpty) {
        throw const DatabaseException('User with this username already exists');
      }

      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final user = UserModel(
        id: id,
        email: email,
        name: name,
        username: username,
        dob: dob,
        imagePath: imagePath,
      );

      await db.insert('users', {
        ...user.toJson(),
        'password': password,
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);

      // Registration implies login, usually we default rememberMe to true or false?
      // For now, let's assume registration logs them in with rememberMe = true (standard behavior).
      await sharedPreferences.setString(_cachedUserIdKey, id);
      await sharedPreferences.setBool(_keyRememberMe, true);

      return user;
    } on sqflite.DatabaseException catch (e) {
      throw DatabaseException(e.toString());
    } catch (e) {
      if (e is DatabaseException) rethrow; // Don't wrap our own exceptions
      throw DatabaseException(e.toString());
    }
  }

  @override
  Future<UserModel> login(
    String email,
    String password, {
    bool rememberMe = false,
  }) async {
    try {
      // 1. Check Lockout
      final lockoutTimestamp = sharedPreferences.getInt(_keyLockoutTimestamp);
      if (lockoutTimestamp != null) {
        final lockoutTime = DateTime.fromMillisecondsSinceEpoch(
          lockoutTimestamp,
        );
        if (DateTime.now().isBefore(lockoutTime)) {
          final remaining = lockoutTime.difference(DateTime.now());
          throw DatabaseException(
            'Account locked. Try again in ${remaining.inMinutes + 1} minutes.',
          );
        } else {
          // Lockout expired, clear it
          await sharedPreferences.remove(_keyLockoutTimestamp);
          await sharedPreferences.remove(_keyFailedAttempts);
        }
      }

      final db = await appDatabase.database;
      // 2. Query by Email OR Username
      final maps = await db.query(
        'users',
        where: '(email = ? OR username = ?) AND password = ?',
        whereArgs: [email, email, password],
      );

      if (maps.isNotEmpty) {
        // Success
        final user = UserModel.fromJson(maps.first);
        await sharedPreferences.setString(_cachedUserIdKey, user.id);
        await sharedPreferences.setBool(_keyRememberMe, rememberMe);

        // Clear failures on success
        await sharedPreferences.remove(_keyFailedAttempts);
        await sharedPreferences.remove(_keyLockoutTimestamp);

        return user;
      } else {
        // Failure
        int failedAttempts =
            (sharedPreferences.getInt(_keyFailedAttempts) ?? 0) + 1;
        await sharedPreferences.setInt(_keyFailedAttempts, failedAttempts);

        if (failedAttempts >= 3) {
          // Lock for 5 minutes
          final lockoutTime = DateTime.now().add(const Duration(minutes: 5));
          await sharedPreferences.setInt(
            _keyLockoutTimestamp,
            lockoutTime.millisecondsSinceEpoch,
          );
          throw DatabaseException(
            'Account locked due to too many failed attempts. Try again in 5 minutes.',
          );
        }

        throw const DatabaseException('Invalid email/username or password');
      }
    } on sqflite.DatabaseException catch (e) {
      throw DatabaseException(e.toString());
    } catch (e) {
      if (e is DatabaseException) rethrow;
      throw DatabaseException(e.toString());
    }
  }

  @override
  Future<void> logout() async {
    await sharedPreferences.remove(_cachedUserIdKey);
    await sharedPreferences.remove(
      _keyRememberMe,
    ); // Clear remember me on explicit logout
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      // Check Remember Me
      final rememberMe = sharedPreferences.getBool(_keyRememberMe) ?? false;
      if (!rememberMe) {
        // If not remembered, clear session and return null
        await sharedPreferences.remove(_cachedUserIdKey);
        return null;
      }

      final userId = sharedPreferences.getString(_cachedUserIdKey);
      if (userId != null) {
        final db = await appDatabase.database;
        final maps = await db.query(
          'users',
          where: 'id = ?',
          whereArgs: [userId],
        );

        if (maps.isNotEmpty) {
          return UserModel.fromJson(maps.first);
        }
      }
      return null;
    } on sqflite.DatabaseException catch (e) {
      throw DatabaseException(e.toString());
    } catch (e) {
      throw DatabaseException(e.toString());
    }
  }
}
