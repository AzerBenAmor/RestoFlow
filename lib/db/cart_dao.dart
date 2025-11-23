import 'package:sqflite/sqflite.dart';
import '../models/cart_item.dart';
import 'DB.dart';
import 'session.dart';

class CartDao {
  // ➕ Ajouter un article au panier (lié à user ou guest)
  Future<int> insert(CartItem item) async {
    final db = await DB.database;
    final email = currentUserEmail ?? "guest";
    final data = item.toMap()..['userEmail'] = email;
    return db.insert('cart', data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // 🔹 Récupérer le panier
  Future<List<CartItem>> getAll(String? userEmail) async {
    final db = await DB.database;
    final email = userEmail ?? currentUserEmail ?? "guest";
    final rows = await db.query(
      'cart',
      where: 'userEmail = ?',
      whereArgs: [email],
      orderBy: 'id DESC',
    );
    return rows.map((e) => CartItem.fromMap(e)).toList();
  }

  // 🔹 Compter les articles
  Future<int> count(String? userEmail) async {
    final db = await DB.database;
    final email = userEmail ?? currentUserEmail ?? "guest";
    final r = await db.rawQuery(
      'SELECT COUNT(*) c FROM cart WHERE userEmail = ?',
      [email],
    );
    return (r.first['c'] as int?) ?? 0;
  }

  // 💰 Total du panier
  Future<double> total(String? userEmail) async {
    final db = await DB.database;
    final email = userEmail ?? currentUserEmail ?? "guest";
    final r = await db.rawQuery(
      'SELECT SUM(price*quantity) t FROM cart WHERE userEmail = ?',
      [email],
    );
    final v = r.first['t'];
    return v == null ? 0 : (v as num).toDouble();
  }

  // ❌ Supprimer un article
  Future<int> delete(int id) async {
    final db = await DB.database;
    return db.delete('cart', where: 'id=?', whereArgs: [id]);
  }

  // 🧹 Vider le panier
  Future<int> clear(String? userEmail) async {
    final db = await DB.database;
    final email = userEmail ?? currentUserEmail ?? "guest";
    return db.delete('cart', where: 'userEmail = ?', whereArgs: [email]);
  }

  // 🔄 Fusion du panier invité vers un utilisateur connecté
  Future<void> migrateGuestCartToUser(String userEmail) async {
    final db = await DB.database;
    final guestItems =
    await db.query('cart', where: 'userEmail = ?', whereArgs: ['guest']);
    for (final item in guestItems) {
      item['userEmail'] = userEmail;
      await db.insert('cart', item, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await db.delete('cart', where: 'userEmail = ?', whereArgs: ['guest']);
  }

  // 🧽 Efface le panier invité (au démarrage ou reset session)
  Future<void> clearGuestCart() async {
    final db = await DB.database;
    await db.delete('cart', where: 'userEmail = ?', whereArgs: ['guest']);
  }
}
