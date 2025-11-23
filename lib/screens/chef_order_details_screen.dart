import 'package:flutter/material.dart';

class ChefOrderDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> order;

  const ChefOrderDetailsScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final dish = order['dish'] ?? 'Plat inconnu';
    final client = order['customer'] ?? 'Client inconnu';
    final price = order['price']?.toString() ?? '0.0';
    final quantity = order['quantity']?.toString() ?? '1';
    final payment = order['paymentMethod'] ?? 'N/A';
    final status = order['status'] ?? 'N/A';
    final extra = (order['extra'] ?? '').toString().trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails de la commande', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepOrange,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dish,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('👤 Client : $client', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 4),
            Text('💰 Prix total : $price €', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 4),
            Text('📦 Quantité : $quantity', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 4),
            Text('💳 Paiement : $payment', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 4),
            Text('📋 Statut : $status', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            const Divider(thickness: 1.2),
            const Text(
              '📝 Détails du client :',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                extra.isEmpty ? 'Aucun détail fourni.' : extra,
                style: const TextStyle(fontSize: 15, color: Colors.black87),
              ),
            ),
            const Spacer(),
            Center(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                ),
                icon: const Icon(Icons.check),
                label: const Text('Marquer comme prête'),
                onPressed: () {
                  Navigator.pop(context, true);
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
