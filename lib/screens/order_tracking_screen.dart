import 'dart:async';
import 'package:flutter/material.dart';
import '../db/order_dao.dart';
import '../db/session.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final dao = OrderDao();
  List<Map<String, dynamic>> orders = [];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadOrders();
    // 🔁 Rafraîchissement automatique toutes les 5 secondes
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _loadOrders());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    final email = currentUserEmail ?? "";
    final result = await dao.getOrdersByUser(email);
    if (mounted) {
      setState(() {
        orders = result;
      });
    }
  }

  // ✅ Indice de progression selon le statut
  int _statusIndex(String? status) {
    switch (status) {
      case 'Payée':
        return 0;
      case 'En préparation':
        return 1;
      case 'À servir':
        return 2;
      case 'Servie':
        return 3;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text(
          "Suivi de Commande",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFFFF7043)),
            onPressed: _loadOrders,
            tooltip: 'Actualiser maintenant',
          ),
        ],
      ),
      body: orders.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.track_changes,
              size: 80,
              color: Colors.grey.shade600,
            ),
            const SizedBox(height: 16),
            Text(
              "Aucune commande en cours",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Vos commandes apparaîtront ici",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: _loadOrders,
        color: const Color(0xFFFF7043),
        backgroundColor: const Color(0xFF1E1E1E),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, i) {
            final order = orders[i];
            final dish = order['dish'] ?? 'Plat inconnu';
            final payment = order['paymentMethod'] ?? 'Méthode inconnue';
            final price = order['price']?.toString() ?? '0.0';
            final status = order['status'] ?? 'Payée';
            final stepIndex = _statusIndex(status);

            // ✅ Étapes du suivi
            final steps = [
              'Commande passée',
              'En préparation',
              'Prête à être servie',
              'Servie'
            ];

            // ✅ Sous-textes explicatifs
            final subtitles = [
              'Votre commande a été confirmée',
              'Le chef prépare votre plat',
              'La commande est prête à être servie',
              'Bon appétit !'
            ];

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF2A2A2A),
                    Colors.black.withOpacity(0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
                border: Border.all(
                  color: Colors.white.withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // En-tête de la commande
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF7043).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFFF7043),
                            ),
                          ),
                          child: Text(
                            'Commande #${order['id'] ?? ''}',
                            style: const TextStyle(
                              color: Color(0xFFFF7043),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(status).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _getStatusColor(status),
                            ),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              color: _getStatusColor(status),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // 🔹 Chronologie du statut
                    Column(
                      children: List.generate(steps.length, (index) {
                        final done = index <= stepIndex;
                        final active = index == stepIndex;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Cercle de progression
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: done
                                        ? const Color(0xFFFF7043)
                                        : Colors.grey.shade800,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: done
                                          ? const Color(0xFFFF7043)
                                          : Colors.grey.shade600,
                                      width: 2,
                                    ),
                                    boxShadow: done
                                        ? [
                                      BoxShadow(
                                        color: const Color(0xFFFF7043)
                                            .withOpacity(0.4),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                        : [],
                                  ),
                                  child: done
                                      ? const Icon(Icons.check,
                                      size: 16, color: Colors.white)
                                      : null,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        steps[index],
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: active
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                          color: active
                                              ? Colors.white
                                              : Colors.grey.shade400,
                                        ),
                                      ),
                                      if (active || done)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Text(
                                            subtitles[index],
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: active
                                                  ? const Color(0xFFFF7043)
                                                  : Colors.grey.shade500,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            // Ligne reliant les étapes
                            if (index < steps.length - 1)
                              Padding(
                                padding: const EdgeInsets.only(
                                    left: 13, top: 8, bottom: 8),
                                child: Container(
                                  width: 2,
                                  height: 30,
                                  color: done
                                      ? const Color(0xFFFF7043)
                                      : Colors.grey.shade800,
                                ),
                              ),
                          ],
                        );
                      }),
                    ),

                    const SizedBox(height: 20),

                    Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.white.withOpacity(0.1),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 🔹 Détails commande
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dish,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.credit_card,
                                size: 16, color: Colors.grey.shade400),
                            const SizedBox(width: 6),
                            Text(
                              "Paiement: $payment",
                              style: TextStyle(
                                  color: Colors.grey.shade400, fontSize: 14),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.euro_symbol,
                                size: 16, color: Colors.grey.shade400),
                            const SizedBox(width: 6),
                            Text(
                              "Total: $price €",
                              style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.timer,
                                size: 16, color: const Color(0xFFFF7043)),
                            const SizedBox(width: 6),
                            Text(
                              'Statut actuel : $status',
                              style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFFFF7043),
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Payée':
        return Colors.blue;
      case 'En préparation':
        return Colors.orange;
      case 'À servir':
        return Colors.yellow;
      case 'Servie':
        return Colors.green;
      default:
        return const Color(0xFFFF7043);
    }
  }
}