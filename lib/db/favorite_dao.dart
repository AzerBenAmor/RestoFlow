import 'package:sqflite/sqflite.dart';
import 'DB.dart';

class FavoriteDao {
  Future<int> addFavorite(Map<String, dynamic> fav) async {
    final db = await DB.database;
    return await db.insert('favorites', fav,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> removeFavorite(int foodId, String userEmail) async {
    final db = await DB.database;
    await db.delete('favorites',
        where: 'foodId = ? AND userEmail = ?', whereArgs: [foodId, userEmail]);
  }

  Future<bool> isFavorite(int foodId, String userEmail) async {
    final db = await DB.database;
    final res = await db.query('favorites',
        where: 'foodId = ? AND userEmail = ?', whereArgs: [foodId, userEmail]);
    return res.isNotEmpty;
  }

  Future<List<Map<String, dynamic>>> getFavorites(String userEmail) async {
    final db = await DB.database;
    return await db.query('favorites',
        where: 'userEmail = ?', whereArgs: [userEmail]);
  }
}
