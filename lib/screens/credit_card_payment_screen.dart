import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/cart_item.dart';
import 'menu_screen.dart';

class CreditCardPaymentScreen extends StatefulWidget {
  final List<CartItem> items;
  final double total;

  const CreditCardPaymentScreen({
    super.key,
    required this.items,
    required this.total,
  });

  @override
  State<CreditCardPaymentScreen> createState() => _CreditCardPaymentScreenState();
}

class _CreditCardPaymentScreenState extends State<CreditCardPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();
  String? cardType;

  // --- Détection du type de carte ---
  void _detectCardType(String number) {
    final n = number.replaceAll(' ', '');
    String? type;

    if (n.startsWith('4')) type = 'visa';
    else if (RegExp(r'^(5[1-5]|2(2[2-9]|[3-7][0-9]))').hasMatch(n)) type = 'mastercard';
    else if (RegExp(r'^(34|37)').hasMatch(n)) type = 'amex';
    else if (RegExp(r'^(6011|65|64[4-9]|622)').hasMatch(n)) type = 'discover';
    else if (RegExp(r'^(35(2[8-9]|[3-8][0-9]))').hasMatch(n)) type = 'jcb';
    else if (RegExp(r'^(30[0-5]|36|38|39)').hasMatch(n)) type = 'diners';
    else if (RegExp(r'^(50|5[6-9]|6[0-9])').hasMatch(n)) type = 'maestro';
    else if (n.startsWith('62')) type = 'unionpay';
    else if (RegExp(r'^(4011|4312|4389|4514|4576|5041|5067|5090|6277|6362)').hasMatch(n)) type = 'elo';

    setState(() => cardType = type);
  }

  bool _validateCardNumber(String number) {
    final n = number.replaceAll(' ', '');
    switch (cardType) {
      case 'visa':
        return [13, 16, 19].contains(n.length);
      case 'mastercard':
      case 'discover':
      case 'jcb':
        return n.length == 16;
      case 'amex':
        return n.length == 15;
      case 'diners':
        return n.length == 14;
      case 'maestro':
      case 'unionpay':
      case 'elo':
        return n.length >= 12 && n.length <= 19;
      default:
        return false;
    }
  }

  // 🔹 Afficher un logo d'après le type détecté
  Widget _cardLogo() {
    if (cardType == null) return const SizedBox();
    final String path = 'assets/cards/$cardType.png';
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Image.asset(path, width: 40, height: 25, errorBuilder: (_, __, ___) => const Icon(Icons.credit_card, color: Colors.orange)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text('Credit Card Payment',
            style: GoogleFonts.playfairDisplay(
                fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const SizedBox(height: 10),
              TextFormField(
                controller: _nameCtrl,
                decoration: _inputDecoration("Name on Card"),
                style: const TextStyle(color: Colors.white),
                validator: (v) =>
                v == null || v.isEmpty ? 'Enter cardholder name' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _cardNumberCtrl,
                decoration: _inputDecoration("Card Number").copyWith(
                  suffixIcon: _cardLogo(),
                ),
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                onChanged: _detectCardType,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter card number';
                  if (!_validateCardNumber(v)) return 'Invalid card number';
                  return null;
                },
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _expiryCtrl,
                      decoration: _inputDecoration("MM/YY"),
                      keyboardType: TextInputType.datetime,
                      style: const TextStyle(color: Colors.white),
                      validator: (v) =>
                      v == null || v.isEmpty ? 'Enter expiry date' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _cvvCtrl,
                      decoration: _inputDecoration("CVV"),
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      validator: (v) =>
                      v == null || v.length < 3 ? 'Invalid CVV' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7043),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Payment Successful!'),
                        backgroundColor: Colors.green));
                    Navigator.pushReplacement(context,
                        MaterialPageRoute(builder: (_) => const MenuScreen()));
                  }
                },
                child: Text(
                  "Pay €${widget.total.toStringAsFixed(2)}",
                  style: const TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      enabledBorder:
      OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
      focusedBorder:
      OutlineInputBorder(borderSide: BorderSide(color: Colors.orange)),
    );
  }
}
