import 'package:flutter/material.dart';
import '../db/order_dao.dart';

class ServerOrdersScreen extends StatefulWidget {
  const ServerOrdersScreen({super.key});

  @override
  State<ServerOrdersScreen> createState() => _ServerOrdersScreenState();
}

class _ServerOrdersScreenState extends State<ServerOrdersScreen> {
  final dao = OrderDao();
  List<Map<String, dynamic>> orders = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    orders = await dao.getAllOrders();
    setState(() {});
  }

  Future<void> _updateStatus(int id, String newStatus) async {
    await dao.updateStatus(id, newStatus);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Commandes - Serveur'), backgroundColor: Colors.deepOrange),
      body: orders.isEmpty
          ? const Center(child: Text('Aucune commande'))
          : ListView.builder(
        itemCount: orders.length,
        itemBuilder: (_, i) {
          final o = orders[i];
          return Card(
            child: ListTile(
              title: Text('${o['dishName']} (${o['userEmail']})'),
              subtitle: Text('Statut : ${o['status']}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (o['status'] == 'pending')
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                      onPressed: () => _updateStatus(o['id'], 'in_progress'),
                      child: const Text('Passer au chef'),
                    ),
                  if (o['status'] == 'ready')
                    const Text('✅ Prêt à servir'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
