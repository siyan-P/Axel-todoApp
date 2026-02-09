import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

class AppDatabase {
  static final AppDatabase _instance = AppDatabase._internal();
  static Database? _database;

  AppDatabase._internal();

  factory AppDatabase() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'app_database.db');
    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY, 
        name TEXT, 
        email TEXT,
        password TEXT,
        username TEXT UNIQUE,
        dob TEXT,
        bio TEXT,
        phone TEXT,
        imagePath TEXT
      )
    ''');

    await db.execute('''
        CREATE TABLE todos(
          id INTEGER PRIMARY KEY,
          userId INTEGER,
          title TEXT,
          completed INTEGER,
          isFavorite INTEGER DEFAULT 0,
          createdAt TEXT
        )
      ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      final columnsToAdd = [
        'username TEXT UNIQUE',
        'dob TEXT',
        'bio TEXT',
        'phone TEXT',
        'imagePath TEXT',
      ];

      for (final column in columnsToAdd) {
        try {
          await db.execute('ALTER TABLE users ADD COLUMN $column');
        } catch (e) {
          // Ignore if column already exists
        }
      }
    }
  }
}
