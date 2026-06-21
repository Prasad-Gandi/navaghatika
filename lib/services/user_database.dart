import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class UserDatabase {
  UserDatabase._init();
  static final UserDatabase instance = UserDatabase._init();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('navaghatika_users.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, fileName);
    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        mobile TEXT PRIMARY KEY,
        password TEXT NOT NULL,
        name TEXT NOT NULL
      )
    ''');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE users ADD COLUMN name TEXT NOT NULL DEFAULT ""',
      );
    }
  }

  Future<bool> insertUser({
    required String mobile,
    required String password,
    required String name,
  }) async {
    final db = await instance.database;
    try {
      await db.insert('users', {
        'mobile': mobile,
        'password': password,
        'name': name,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, String>?> getUser(String mobile) async {
    final db = await instance.database;
    final rows = await db.query(
      'users',
      columns: ['mobile', 'password', 'name'],
      where: 'mobile = ?',
      whereArgs: [mobile],
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    return {
      'mobile': row['mobile'] as String,
      'password': row['password'] as String,
      'name': row['name'] as String,
    };
  }

  Future<bool> userExists(String mobile) async {
    return (await getUser(mobile)) != null;
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
