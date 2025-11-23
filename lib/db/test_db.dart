/*import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'DB.dart';
import 'cart_dao.dart';
import '../models/cart_item.dart';

/// Helper function to show the actual .db file path
Future<void> printDatabasePath() async {
  final path = join(await getDatabasesPath(), 'my_cart.db');
  print('📂 Database file located at: $path');
}

class TestDBPage extends StatefulWidget {
  const TestDBPage({super.key});

  @override
  State<TestDBPage> createState() => _TestDBPageState();
}

class _TestDBPageState extends State<TestDBPage> {
  final dao = CartDao();
  List<CartItem> items = [];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    // Print path of database
    await printDatabasePath();

    // Open DB
    await DB.database;

    // Insert one test item (optional)
    await dao.insert(CartItem(
      title: 'Test Pizza',
      image: 'assets/pizzamargherita.png',
      description: 'Pizza test',
      price: 12.0,
      quantity: 2,
    ));

    // Read all rows
    final all = await dao.getAll();

    // Print in console
    debugPrint('📦 ${all.length} items in DB:');
    for (var e in all) {
      debugPrint('${e.id}: ${e.title} - ${e.price}€ x${e.quantity}');
    }

    setState(() {
      items = all;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DB Test'),
        backgroundColor: Colors.deepOrange,
      ),
      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (_, i) => ListTile(
          title: Text(items[i].title),
          subtitle: Text('${items[i].price} € × ${items[i].quantity}'),
        ),
      ),
    );
  }
}
*/