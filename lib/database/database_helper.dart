import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/profile_model.dart';

class DatabaseHelper {
  // Singleton pattern
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path   = join(dbPath, 'profile.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE profiles (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        name            TEXT    NOT NULL,
        email           TEXT    NOT NULL,
        location        TEXT,
        avatar_path     TEXT,
        followers       INTEGER DEFAULT 0,
        following       INTEGER DEFAULT 0,
        about_me        TEXT,
        skills          TEXT,
        work_experience TEXT,
        education       TEXT,
        languages       TEXT,
        appreciation    TEXT
      )
    ''');
  }

  // ─────────────────── CREATE ───────────────────
  Future<int> insertProfile(ProfileModel profile) async {
    final db  = await database;
    final map = profile.toMap()..remove('id'); // bỏ id để auto-increment
    return await db.insert('profiles', map);
  }

  // ─────────────────── READ ─────────────────────
  Future<List<ProfileModel>> getAllProfiles() async {
    final db   = await database;
    final maps = await db.query('profiles', orderBy: 'id ASC');
    return maps.map((m) => ProfileModel.fromMap(m)).toList();
  }

  Future<ProfileModel?> getProfileById(int id) async {
    final db   = await database;
    final maps = await db.query('profiles', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return ProfileModel.fromMap(maps.first);
  }

  // ─────────────────── UPDATE ───────────────────
  Future<int> updateProfile(ProfileModel profile) async {
    final db = await database;
    return await db.update(
      'profiles',
      profile.toMap(),
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }

  // ─────────────────── DELETE ───────────────────
  Future<int> deleteProfile(int id) async {
    final db = await database;
    return await db.delete('profiles', where: 'id = ?', whereArgs: [id]);
  }
}