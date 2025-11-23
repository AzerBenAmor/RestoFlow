import 'package:sqflite/sqflite.dart';
import 'DB.dart';

class FoodDao {
  // Récupère tous les plats
  Future<List<Map<String, dynamic>>> getAllFoods() async {
    final db = await DB.database;
    return db.query('foods', orderBy: 'id DESC');
  }

  // Ajoute un plat
  Future<int> insertFood(Map<String, dynamic> food) async {
    final db = await DB.database;
    return db.insert('foods', food);
  }

  // Met à jour un plat
  Future<int> updateFood(int id, Map<String, dynamic> food) async {
    final db = await DB.database;
    return db.update('foods', food, where: 'id = ?', whereArgs: [id]);
  }

  // Supprime un plat
  Future<int> deleteFood(int id) async {
    final db = await DB.database;
    return db.delete('foods', where: 'id = ?', whereArgs: [id]);
  }
}
