import 'package:sqflite/sqflite.dart';
import 'DB.dart';

class ReviewDao {
  Future<void> addOrUpdateReview(int foodId, String email, int rating, String comment) async {
    final db = await DB.database;
    final existing = await db.query(
      'reviews',
      where: 'foodId = ? AND userEmail = ?',
      whereArgs: [foodId, email],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      await db.update(
        'reviews',
        {
          'rating': rating,
          'comment': comment,
          'createdAt': DateTime.now().toIso8601String(),
        },
        where: 'foodId = ? AND userEmail = ?',
        whereArgs: [foodId, email],
      );
    } else {
      await db.insert('reviews', {
        'foodId': foodId,
        'userEmail': email,
        'rating': rating,
        'comment': comment,
      });
    }
  }

  Future<void> deleteUserReview(int foodId, String email) async {
    final db = await DB.database;
    await db.delete(
      'reviews',
      where: 'foodId = ? AND userEmail = ?',
      whereArgs: [foodId, email],
    );
  }

  Future<void> deleteReview(int id) async {
    final db = await DB.database;
    await db.delete('reviews', where: 'id = ?', whereArgs: [id]);
  }

  // ✅ Si foodId = 0 → retourne tous les avis (admin)
  Future<List<Map<String, dynamic>>> getReviewsForFood(int foodId) async {
    final db = await DB.database;
    if (foodId == 0) {
      return db.query('reviews', orderBy: 'createdAt DESC');
    }
    return db.query(
      'reviews',
      where: 'foodId = ?',
      whereArgs: [foodId],
      orderBy: 'createdAt DESC',
    );
  }

  Future<Map<String, dynamic>?> getUserReview(int foodId, String email) async {
    final db = await DB.database;
    final res = await db.query(
      'reviews',
      where: 'foodId = ? AND userEmail = ?',
      whereArgs: [foodId, email],
      limit: 1,
    );
    return res.isNotEmpty ? res.first : null;
  }

  Future<double> getAverageRating(int foodId) async {
    final db = await DB.database;
    final res = await db.rawQuery(
        'SELECT AVG(rating) as avg FROM reviews WHERE foodId = ?', [foodId]);
    final avg = res.first['avg'];
    return avg == null ? 0.0 : (avg as num).toDouble();
  }

  // 🔸 Obtenir tous les avis (pour l’administrateur)
  Future<List<Map<String, dynamic>>> getAllReviews() async {
    final db = await DB.database;
    return await db.rawQuery('''
    SELECT reviews.*, foods.name AS foodName
    FROM reviews
    LEFT JOIN foods ON foods.id = reviews.foodId
    ORDER BY reviews.createdAt DESC
  ''');
  }

}
