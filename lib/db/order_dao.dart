import 'package:sqflite/sqflite.dart';
import 'DB.dart';

class OrderDao {
  // ➕ Ajouter une nouvelle commande
  Future<int> insertOrder({
    required String customer,
    required String dish,
    required double price,
    required int quantity,
    required String paymentMethod,
    String? extra,
  }) async {
    final db = await DB.database;
    return db.insert('orders', {
      'customer': customer,
      'dish': dish,
      'price': price,
      'quantity': quantity,
      'paymentMethod': paymentMethod,
      'status': 'Payée',
      'extra': extra ?? '',
    });
  }

  // 📦 Récupérer toutes les commandes
  Future<List<Map<String, dynamic>>> getAllOrders() async {
    final db = await DB.database;
    return db.query('orders', orderBy: 'createdAt DESC');
  }

  // 📦 Récupérer les commandes d’un utilisateur
  Future<List<Map<String, dynamic>>> getOrdersByUser(String email) async {
    final db = await DB.database;
    return db.query(
      'orders',
      where: 'customer = ?',
      whereArgs: [email],
      orderBy: 'createdAt DESC',
    );
  }

  // 🔄 Mettre à jour le statut d'une commande
  Future<int> updateStatus(int id, String newStatus) async {
    final db = await DB.database;
    return db.update(
      'orders',
      {'status': newStatus},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ✅ Nouveau : marquer une commande prête pour le serveur
  Future<int> markAsReadyForServer(int id) async {
    final db = await DB.database;
    return db.update('orders', {'status': 'À servir'}, where: 'id = ?', whereArgs: [id]);
  }

  // ✅ Nouveau : marquer une commande comme servie
  Future<int> markAsServed(int id) async {
    final db = await DB.database;
    return db.update('orders', {'status': 'Servie'}, where: 'id = ?', whereArgs: [id]);
  }

  // 🗑️ Supprimer une commande
  Future<int> deleteOrder(int id) async {
    final db = await DB.database;
    return db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }

  // 📈 Compter le nombre total
  Future<int> countOrders() async {
    final db = await DB.database;
    final result = await db.rawQuery('SELECT COUNT(*) as total FROM orders');
    return (result.first['total'] as int?) ?? 0;
  }

  // 📦 Obtenir les commandes selon le statut
  Future<List<Map<String, dynamic>>> getOrdersByStatus(String status) async {
    final db = await DB.database;
    return db.query(
      'orders',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'createdAt DESC',
    );
  }
}
