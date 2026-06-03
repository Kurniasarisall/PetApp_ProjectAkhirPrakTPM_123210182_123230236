// db_helper.dart
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user_model.dart';
import '../models/pet_model.dart';

class DBHelper {
  DBHelper._internal();

  static final DBHelper instance = DBHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'petpal.db');

    return openDatabase(
      path,
      version: 2, // Naikkan versi karena ada perubahan skema (tambah userId di pets)
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL,
            photo TEXT DEFAULT ''
          )
        ''');

        await db.execute('''
          CREATE TABLE pets(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER NOT NULL,
            name TEXT NOT NULL,
            type TEXT,
            age INTEGER,
            imagePath TEXT DEFAULT '',
            FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
          )
        ''');
      },
      // onUpgrade dijalankan jika user sudah install versi lama (version: 1)
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Tambah kolom userId ke tabel pets yang sudah ada
          // Default 0 untuk data lama (orphan records)
          await db.execute(
            'ALTER TABLE pets ADD COLUMN userId INTEGER NOT NULL DEFAULT 0',
          );
        }
      },
    );
  }

  // ================= USER =================

  Future<int> insertUser(UserModel user) async {
    final db = await database;
    return db.insert('users', user.toMap());
  }

  Future<bool> emailExists(String email) async {
    final db = await database;

    final result = await db.query(
      'users',
      columns: ['id'],
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return UserModel.fromMap(result.first);
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return UserModel.fromMap(result.first);
  }

  Future<UserModel?> login(String email, String password) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return UserModel.fromMap(result.first);
  }

  Future<void> updateUserPhoto(int id, String photoPath) async {
    final db = await database;

    await db.update(
      'users',
      {'photo': photoPath},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Update nama user (untuk fitur edit profil)
  Future<void> updateUser(UserModel user) async {
    final db = await database;

    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> deleteUser(int id) async {
    final db = await database;

    await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= PET =================

  // Insert pet — wajib sertakan userId agar pet terikat ke user yang login
  Future<int> insertPet(PetModel pet) async {
    final db = await database;
    return db.insert('pets', pet.toMap());
  }

  // Ambil semua pet milik user tertentu saja
  Future<List<PetModel>> getPets(int userId) async {
    final db = await database;

    final result = await db.query(
      'pets',
      where: 'userId = ?',
      whereArgs: [userId],
    );

    return result.map((e) => PetModel.fromMap(e)).toList();
  }

  Future<PetModel?> getPetById(int id) async {
    final db = await database;

    final result = await db.query(
      'pets',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return PetModel.fromMap(result.first);
  }

  Future<void> updatePet(PetModel pet) async {
    final db = await database;

    await db.update(
      'pets',
      pet.toMap(),
      where: 'id = ?',
      whereArgs: [pet.id],
    );
  }

  Future<void> deletePet(int id) async {
    final db = await database;

    await db.delete(
      'pets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
