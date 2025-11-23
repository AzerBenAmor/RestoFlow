import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../db/order_dao.dart';
import '../db/session.dart';
import 'login_screen.dart';

class ChefDashboardScreen extends StatefulWidget {
  const ChefDashboardScreen({super.key});

  @override
  State<ChefDashboardScreen> createState() => _ChefDashboardScreenState();
}

class _ChefDashboardScreenState extends State<ChefDashboardScreen> {
  final dao = OrderDao();
  List<Map<String, dynamic>> accepted = [];
  List<Map<String, dynamic>> preparing = [];
  List<Map<String, dynamic>> ready = [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    accepted = await dao.getOrdersByStatus('Payée');
    preparing = await dao.getOrdersByStatus('En préparation');
    ready = await dao.getOrdersByStatus('À servir'); // ✅ nouveau statut
    setState(() {});
  }

  Future<void> _moveToPreparation(int id) async {
    await dao.updateStatus(id, 'En préparation');
    _loadOrders();
  }

  Future<void> _markReady(int id) async {
    await dao.markAsReadyForServer(id); // ✅ passe à "À servir"
    _loadOrders();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Payée':
        return Colors.blue.shade100;
      case 'En préparation':
        return Colors.amber.shade100;
      case 'À servir':
        return Colors.green.shade100;
      default:
        return Colors.grey.shade200;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'KDS — Chef de Cuisine',
          style: GoogleFonts.playfairDisplay(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadOrders,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: () {
              currentUserEmail = null;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
              );
            },
          ),
        ],
      ),
      backgroundColor: Colors.grey.shade100,
      body: RefreshIndicator(
        onRefresh: _loadOrders,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🟦 Acceptées
                Expanded(
                  child: _buildColumn(
                    title: "Acceptées",
                    color: Colors.blue.shade50,
                    orders: accepted,
                    onAction: _moveToPreparation,
                    actionLabel: "Préparer",
                  ),
                ),
                const SizedBox(width: 8),
                // 🟨 En Préparation
                Expanded(
                  child: _buildColumn(
                    title: "En Préparation",
                    color: Colors.amber.shade50,
                    orders: preparing,
                    onAction: _markReady,
                    actionLabel: "Prête",
                  ),
                ),
                const SizedBox(width: 8),
                // 🟩 À Servir
                Expanded(
                  child: _buildColumn(
                    title: "À Servir",
                    color: Colors.green.shade50,
                    orders: ready,
                    onAction: null,
                    actionLabel: "",
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildColumn({
    required String title,
    required Color color,
    required List<Map<String, dynamic>> orders,
    required String actionLabel,
    required Function(int id)? onAction,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: GoogleFonts.roboto(
                  fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (orders.isEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Aucune', style: GoogleFonts.roboto(color: Colors.grey)),
            ),
          ...orders.map((o) {
            final id = o['id'];
            final dish = o['dish'] ?? 'Plat inconnu';
            final extra = (o['extra'] ?? '').toString().trim();
            final hasExtra = extra.isNotEmpty;

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Commande #$id',
                        style: GoogleFonts.roboto(
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800])),
                    const SizedBox(height: 4),
                    Text(dish,
                        style: GoogleFonts.roboto(
                            fontSize: 15, fontWeight: FontWeight.bold)),
                    if (hasExtra)
                      Text('• $extra',
                          style: GoogleFonts.roboto(
                              fontSize: 13, color: Colors.black87)),
                    if (onAction != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => onAction(id),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: actionLabel == "Préparer"
                                ? Colors.amber
                                : Colors.green,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: Text(actionLabel,
                              style:
                              const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
