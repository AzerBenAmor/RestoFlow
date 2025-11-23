import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'db/DB.dart';
import 'db/cart_dao.dart';
import 'screens/home_screen.dart';

Future<void> resetDatabase() async {
  final path = join(await getDatabasesPath(), 'my_cart.db');
  await deleteDatabase(path);
  print('🗑️ Base de données supprimée avec succès.');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // await resetDatabase();
  final db = await DB.database;

  // 🧹 Nettoyer le panier invité au démarrage
  final cartDao = CartDao();
  await cartDao.clearGuestCart();

  // Debug : afficher les tables
  final tables = await db.rawQuery("SELECT name FROM sqlite_master WHERE type='table'");
  print('📋 Tables existantes : $tables');

  runApp(const RestoFlowApp());
}

class RestoFlowApp extends StatelessWidget {
  const RestoFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RestoFlow',
      theme: ThemeData(primarySwatch: Colors.deepOrange),
      home: const HomeScreen(),
    );
  }
}
