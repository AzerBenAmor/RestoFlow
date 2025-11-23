import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../db/order_dao.dart';
import '../db/session.dart';
import 'login_screen.dart';

class ServerDashboardScreen extends StatefulWidget {
  const ServerDashboardScreen({super.key});

  @override
  State<ServerDashboardScreen> createState() => _ServerDashboardScreenState();
}

class _ServerDashboardScreenState extends State<ServerDashboardScreen> {
  final dao = OrderDao();
  List<Map<String, dynamic>> orders = [];
  final List<int> selectedOrders = [];
  bool showingReady = false; // ✅ toggle between "Payée" and "À servir"

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    final paid = await dao.getOrdersByStatus('Payée');
    setState(() {
      orders = paid;
      showingReady = false;
      selectedOrders.clear();
    });
  }

  Future<void> _loadReadyToServe() async {
    final ready = await dao.getOrdersByStatus('À servir');
    setState(() {
      orders = ready;
      showingReady = true;
      selectedOrders.clear();
    });
  }

  Future<void> _sendToChef(int id) async {
    await dao.updateStatus(id, 'En préparation');
    await _loadOrders();
  }

  Future<void> _sendAllSelected() async {
    for (final id in selectedOrders) {
      await dao.updateStatus(id, 'En préparation');
    }
    await _loadOrders();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Orders sent to kitchen',
            style: GoogleFonts.roboto(color: Colors.white)),
        backgroundColor: const Color(0xFFFF7043),
      ),
    );
  }

  Future<void> _markAsServed(int id) async {
    await dao.markAsServed(id);
    await _loadReadyToServe();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Order served successfully',
            style: GoogleFonts.roboto(color: Colors.white)),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _rejectOrder(int id) async {
    await dao.deleteOrder(id);
    await _loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    final title = showingReady ? 'Orders to Serve' : 'Paid Orders';

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(title,
            style: GoogleFonts.playfairDisplay(
                fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        actions: [
          IconButton(
              icon: const Icon(Icons.kitchen, color: Color(0xFFFF7043)),
              tooltip: 'Show Ready Orders',
              onPressed: _loadReadyToServe),
          IconButton(
              icon: const Icon(Icons.receipt_long, color: Color(0xFFFF7043)),
              tooltip: 'Show Paid Orders',
              onPressed: _loadOrders),
          IconButton(
              icon: const Icon(Icons.logout, color: Color(0xFFFF7043)),
              tooltip: 'Logout',
              onPressed: () {
                currentUserEmail = null;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                );
              }),
        ],
      ),
      body: orders.isEmpty
          ? const Center(
        child: Text('No orders available',
            style: TextStyle(color: Colors.white54, fontSize: 16)),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final o = orders[index];
          final id = o['id'];
          final dish = o['dish'] ?? 'Unknown dish';
          final client = o['customer'] ?? 'Unknown client';
          final extra = (o['extra'] ?? '').toString().trim();
          final hasExtra = extra.isNotEmpty;
          final isSelected = selectedOrders.contains(id);

          return FadeInUp(
            duration: Duration(milliseconds: 400 + index * 80),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: isSelected
                        ? const Color(0xFFFF7043)
                        : Colors.transparent,
                    width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Commande #$id — $dish',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('Client : $client',
                      style:
                      const TextStyle(color: Colors.white70, fontSize: 13)),
                  if (hasExtra)
                    Text('• $extra',
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12)),
                  const SizedBox(height: 10),
                  Row(
                    children: showingReady
                        ? [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green),
                          onPressed: () => _markAsServed(id),
                          child: const Text("Served"),
                        ),
                      ),
                    ]
                        : [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.redAccent,
                              side: const BorderSide(
                                  color: Colors.redAccent)),
                          onPressed: () => _rejectOrder(id),
                          child: const Text("Reject"),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor:
                              const Color(0xFFFF7043)),
                          onPressed: () {
                            setState(() {
                              if (isSelected) {
                                selectedOrders.remove(id);
                              } else {
                                selectedOrders.add(id);
                              }
                            });
                          },
                          child: Text(isSelected ? "Selected" : "Accept"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: !showingReady && selectedOrders.isNotEmpty
          ? SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          color: const Color(0xFF2A2A2A),
          child: ElevatedButton(
            onPressed: _sendAllSelected,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7043),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
                'Send to Kitchen (${selectedOrders.length})',
                style: GoogleFonts.playfairDisplay(fontSize: 16)),
          ),
        ),
      )
          : const SizedBox.shrink(),
    );
  }
}
