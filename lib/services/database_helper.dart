import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:week_tow/models/task_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tasks.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        isCompleted INTEGER NOT NULL,
        dueDate TEXT,
        createdAt TEXT NOT NULL,
        userId TEXT NOT NULL
      )
    ''');
  }

  Future<void> insertTask(TaskModel task) async {
    final db = await instance.database;
    await db.insert('tasks', task.toSQLiteMap());
  }

  Future<List<TaskModel>> queryAllTasks(String userId) async {
    final db = await instance.database;
    final result = await db.query(
      'tasks',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );

    return result.map((json) => TaskModel.fromSQLiteMap(json)).toList();
  }

  Future<void> updateTask(TaskModel task) async {
    final db = await instance.database;
    await db.update(
      'tasks',
      task.toSQLiteMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<void> deleteTask(String id) async {
    final db = await instance.database;
    await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
