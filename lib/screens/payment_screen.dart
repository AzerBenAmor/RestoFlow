import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../db/order_dao.dart';
import '../db/session.dart';
import '../db/cart_dao.dart';
import '../db/user_dao.dart';
import '../models/cart_item.dart';
import 'menu_screen.dart';
import 'login_screen.dart';
import 'credit_card_payment_screen.dart'; // N'oubliez pas d'importer l'écran de paiement par carte

class PaymentScreen extends StatefulWidget {
  final List<CartItem> items;
  final double total;

  const PaymentScreen({
    super.key,
    required this.items,
    required this.total,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String selectedMethod = 'cash';
  final orderDao = OrderDao();
  final cartDao = CartDao();
  final userDao = UserDao();
  int userPoints = 0;
  final int pointRate = 10; // 1€ = 10 points
  final int rewardRate = 5; // 10€ = 5 points

  @override
  void initState() {
    super.initState();
    _loadPoints();
  }

  Future<void> _loadPoints() async {
    if (isGuestMode) return;
    final email = currentUserEmail ?? "";
    final points = await userDao.getPoints(email);
    setState(() => userPoints = points);
  }

  @override
  Widget build(BuildContext context) {
    final neededPoints = (widget.total * pointRate).round();

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text('Payment',
            style: GoogleFonts.playfairDisplay(
                fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFFF7043)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FadeInUp(
        duration: const Duration(milliseconds: 800),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isGuestMode)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('My Loyalty Points:',
                          style: TextStyle(color: Colors.white70, fontSize: 16)),
                      Text('$userPoints ⭐',
                          style: const TextStyle(
                              color: Color(0xFFFFC107),
                              fontWeight: FontWeight.bold,
                              fontSize: 18)),
                    ],
                  ),
                ),
              const SizedBox(height: 16),

              Expanded(
                child: ListView.builder(
                  itemCount: widget.items.length,
                  itemBuilder: (context, index) {
                    final item = widget.items[index];
                    return ListTile(
                      title: Text(item.title,
                          style: const TextStyle(color: Colors.white)),
                      subtitle: Text(
                        '€${item.price} × ${item.quantity}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      trailing: Text(
                        '€${(item.price * item.quantity).toStringAsFixed(2)}',
                        style: const TextStyle(
                            color: Color(0xFFFF7043),
                            fontWeight: FontWeight.bold),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total:',
                            style:
                            TextStyle(color: Colors.white70, fontSize: 16)),
                        Text('€${widget.total.toStringAsFixed(2)}',
                            style: const TextStyle(
                                color: Color(0xFFFF7043),
                                fontWeight: FontWeight.bold,
                                fontSize: 20)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text('Or $neededPoints points',
                        style:
                        const TextStyle(color: Colors.white54, fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              _buildPaymentOption('cash', 'Cash', Icons.attach_money),
              _buildPaymentOption('card', 'Credit Card', Icons.credit_card),
              _buildPaymentOption('online', 'Online Payment', Icons.payment),
              if (!isGuestMode)
                _buildPaymentOption('points', 'Pay with Points', Icons.star),

              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7043),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.all(14)),
                onPressed: _confirmPayment,
                child: Center(
                  child: Text(
                    'Confirm Payment',
                    style: GoogleFonts.playfairDisplay(
                        fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOption(String value, String label, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: selectedMethod == value
                  ? const Color(0xFFFF7043)
                  : Colors.white.withOpacity(0.1))),
      child: RadioListTile<String>(
        value: value,
        groupValue: selectedMethod,
        activeColor: const Color(0xFFFF7043),
        onChanged: (v) => setState(() => selectedMethod = v!),
        title: Text(label, style: const TextStyle(color: Colors.white)),
        secondary: Icon(icon, color: const Color(0xFFFF7043)),
      ),
    );
  }

  Future<void> _confirmPayment() async {
    // 🔒 Mode invité → redirection login et fusion après connexion
    if (isGuestMode) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
          'Veuillez vous connecter pour effectuer un paiement.',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.redAccent,
      ));
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }

    // 🔹 Paiement par carte → navigation vers l'écran de paiement par carte
    else if (selectedMethod == 'card') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CreditCardPaymentScreen(
            total: widget.total,
            items: widget.items,
          ),
        ),
      );
      return;
    }

    final email = currentUserEmail ?? "unknown";
    final total = widget.total;
    final costInPoints = (total * pointRate).round();

    // 🔹 Paiement avec points
    if (selectedMethod == 'points') {
      if (userPoints < costInPoints) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Not enough points to complete this purchase.'),
          backgroundColor: Colors.redAccent,
        ));
        return;
      }
      await userDao.deductPoints(email, costInPoints);
    } else {
      // 🔹 Paiement normal → on ajoute des points
      final pointsEarned = ((total / 10) * rewardRate).round();
      await userDao.addPoints(email, pointsEarned);
    }

    final dishLabel = widget.items.map((e) => e.title).join(' + ');
    final extras = widget.items
        .map((e) =>
    "${e.title}: ${e.extra.trim().isEmpty ? 'No details' : e.extra}")
        .join(" | ");

    await orderDao.insertOrder(
      customer: email,
      dish: dishLabel,
      price: total,
      quantity: 1,
      paymentMethod: selectedMethod,
      extra: extras,
    );

    await cartDao.clear(email);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Payment successful! Thank you!'),
      backgroundColor: Color(0xFFFF7043),
    ));

    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const MenuScreen()));
  }
}