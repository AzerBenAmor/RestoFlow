import 'package:sqflite/sqflite.dart';
import '../models/user.dart';
import 'DB.dart';

class UserDao {
  Future<int> insertUser(User user) async {
    final db = await DB.database;
    return db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await DB.database;
    final res = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (res.isNotEmpty) return User.fromMap(res.first);
    return null;
  }

  Future<User?> login(String email, String password) async {
    final db = await DB.database;
    final res = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (res.isNotEmpty) return User.fromMap(res.first);
    return null;
  }

  Future<void> updatePassword(String email, String newPassword) async {
    final db = await DB.database;
    await db.update(
      'users',
      {'password': newPassword},
      where: 'email = ?',
      whereArgs: [email],
    );
  }

  Future<bool> emailExists(String email) async {
    final db = await DB.database;
    final res = await db.query(
      'users',
      columns: ['email'],
      where: 'email = ?',
      whereArgs: [email],
    );
    return res.isNotEmpty;
  }

  Future<int> deleteUser(String email) async {
    final db = await DB.database;
    return db.delete('users', where: 'email = ?', whereArgs: [email]);
  }

  Future<int> updateUser(User user) async {
    final db = await DB.database;
    return db.update(
      'users',
      user.toMap(),
      where: 'email = ?',
      whereArgs: [user.email],
    );
  }

  // ✅ Récupérer le solde de points
  Future<int> getPoints(String email) async {
    final db = await DB.database;
    final res = await db.query(
      'users',
      columns: ['points'],
      where: 'email = ?',
      whereArgs: [email],
    );
    if (res.isNotEmpty) return res.first['points'] as int;
    return 0;
  }

  // ✅ Ajouter des points
  Future<void> addPoints(String email, int pointsToAdd) async {
    final db = await DB.database;
    final current = await getPoints(email);
    await db.update(
      'users',
      {'points': current + pointsToAdd},
      where: 'email = ?',
      whereArgs: [email],
    );
  }

  // ✅ Déduire des points
  Future<bool> deductPoints(String email, int pointsToDeduct) async {
    final db = await DB.database;
    final current = await getPoints(email);
    if (current < pointsToDeduct) return false;
    await db.update(
      'users',
      {'points': current - pointsToDeduct},
      where: 'email = ?',
      whereArgs: [email],
    );
    return true;
  }
}
