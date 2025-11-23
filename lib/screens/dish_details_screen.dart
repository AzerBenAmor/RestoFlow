import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../db/cart_dao.dart';
import '../db/session.dart';
import '../models/cart_item.dart';
import '../db/DB.dart';
import '../db/review_dao.dart';

class DishDetailsScreen extends StatefulWidget {
  final String name;
  final String price;
  final String image;
  final String description;

  const DishDetailsScreen({
    super.key,
    required this.name,
    required this.price,
    required this.image,
    required this.description,
  });

  @override
  State<DishDetailsScreen> createState() => _DishDetailsScreenState();
}

class _DishDetailsScreenState extends State<DishDetailsScreen> {
  final dao = CartDao();
  final reviewDao = ReviewDao();

  int quantity = 1;
  final commentCtrl = TextEditingController();
  final commentCtrlReview = TextEditingController();

  List<String> availableOptions = [];
  List<String> selectedOptions = [];
  List<Map<String, dynamic>> reviews = [];
  double avgRating = 0.0;
  int userRating = 3;
  int foodId = 0;

  bool get isGuestMode => currentUserEmail == null;

  @override
  void initState() {
    super.initState();
    _loadOptions();
    _loadFoodId();
  }

  Future<void> _loadFoodId() async {
    final db = await DB.database;
    final res = await db.query('foods', where: 'name = ?', whereArgs: [widget.name]);
    if (res.isNotEmpty) {
      final rawId = res.first['id'];
      foodId = rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0;
      await _loadReviews();
    }
  }

  Future<void> _loadOptions() async {
    final db = await DB.database;
    final res = await db.query('foods', where: 'name = ?', whereArgs: [widget.name]);
    if (res.isNotEmpty) {
      final optStr = res.first['options'] ?? '';
      setState(() => availableOptions =
          optStr.toString().split(',').where((e) => e.trim().isNotEmpty).toList());
    }
  }

  Future<void> _loadReviews() async {
    avgRating = await reviewDao.getAverageRating(foodId);
    reviews = await reviewDao.getReviewsForFood(foodId);
    setState(() {});
  }

  double _parsePrice(String s) {
    return double.tryParse(s.replaceAll('€', '').trim()) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFFF7043)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.name,
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: FadeInUp(
        duration: const Duration(milliseconds: 800),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Image du plat
              Container(
                height: 250,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: widget.image.isNotEmpty && File(widget.image).existsSync()
                      ? Image.file(
                    File(widget.image),
                    width: double.infinity,
                    height: 250,
                    fit: BoxFit.cover,
                  )
                      : Container(
                    color: Colors.white.withOpacity(0.1),
                    child: Center(
                      child: Icon(
                        Icons.fastfood,
                        size: 80,
                        color: Color(0xFFFF7043),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Contenu scrollable
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Prix
                      Text(
                        widget.price,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFF7043),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Description
                      Text(
                        widget.description,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                          height: 1.5,
                        ),
                      ),

                      // Options disponibles
                      if (availableOptions.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(
                          "Available Options:",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white.withOpacity(0.1)),
                          ),
                          child: Column(
                            children: availableOptions.map((opt) {
                              return Container(
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: availableOptions.last != opt
                                        ? BorderSide(color: Colors.white.withOpacity(0.1))
                                        : BorderSide.none,
                                  ),
                                ),
                                child: CheckboxListTile(
                                  activeColor: Color(0xFFFF7043),
                                  title: Text(
                                    opt,
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                  value: selectedOptions.contains(opt),
                                  onChanged: (v) {
                                    setState(() {
                                      if (v == true) {
                                        selectedOptions.add(opt);
                                      } else {
                                        selectedOptions.remove(opt);
                                      }
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],

                      // Section Avis
                      const SizedBox(height: 30),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 24,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "${avgRating.toStringAsFixed(1)} / 5",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "(${reviews.length} ${reviews.length == 1 ? 'review' : 'reviews'})",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Liste des avis
                            if (reviews.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.reviews_outlined,
                                      size: 40,
                                      color: Colors.white.withOpacity(0.3),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      "No reviews yet",
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.white54,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "Be the first to share your experience!",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.white38,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              )
                            else
                              Column(
                                children: reviews.map((review) {
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            ...List.generate(
                                              5,
                                                  (i) => Icon(
                                                i < review['rating']
                                                    ? Icons.star
                                                    : Icons.star_border,
                                                color: Colors.amber,
                                                size: 16,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                review['userEmail'] ?? 'Anonymous',
                                                style: TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 12,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        if (review['comment'] != null &&
                                            review['comment'].toString().isNotEmpty)
                                          Text(
                                            review['comment'].toString(),
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                          ],
                        ),
                      ),

                      // Donner son avis
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Share Your Experience",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Note
                            Row(
                              children: [
                                Text(
                                  "Rating:",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Slider(
                                    value: userRating.toDouble(),
                                    min: 1,
                                    max: 5,
                                    divisions: 4,
                                    activeColor: Color(0xFFFF7043),
                                    inactiveColor: Colors.white30,
                                    label: "$userRating",
                                    onChanged: (v) => setState(() => userRating = v.toInt()),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Color(0xFFFF7043),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    "$userRating",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Commentaire
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: TextField(
                                controller: commentCtrlReview,
                                style: TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  labelText: "Write your review...",
                                  labelStyle: TextStyle(color: Colors.white70),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Color(0xFFFF7043)),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                                maxLines: 3,
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Boutons d'action
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFF7043),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () async {
                                      if (isGuestMode) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Please log in to leave a review',
                                              style: TextStyle(color: Colors.white),
                                            ),
                                            backgroundColor: Colors.redAccent,
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                          ),
                                        );
                                        return;
                                      }

                                      if (foodId == 0) return;
                                      await reviewDao.addOrUpdateReview(
                                        foodId,
                                        currentUserEmail!,
                                        userRating,
                                        commentCtrlReview.text.trim(),
                                      );
                                      commentCtrlReview.clear();
                                      await _loadReviews();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            "Review submitted successfully!",
                                            style: TextStyle(color: Colors.white),
                                          ),
                                          backgroundColor: Color(0xFFFF7043),
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      "Submit Review",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                if (!isGuestMode)
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.redAccent,
                                      side: BorderSide(color: Colors.redAccent),
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () async {
                                      final email = currentUserEmail!;
                                      await reviewDao.deleteUserReview(foodId, email);
                                      await _loadReviews();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            "Review deleted",
                                            style: TextStyle(color: Colors.white),
                                          ),
                                          backgroundColor: Color(0xFFFF7043),
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                      );
                                    },
                                    child: Text("Delete"),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Bouton Ajouter au panier
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7043),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                    shadowColor: const Color(0xFFFF7043).withOpacity(0.4),
                  ),
                  onPressed: () async {
                    final price = _parsePrice(widget.price);
                    final email = currentUserEmail ?? "";

                    final extraDetails =
                        "Choices: ${selectedOptions.join(', ')} | Instructions: ${commentCtrl.text}";

                    await dao.insert(
                      CartItem(
                        title: widget.name,
                        image: widget.image,
                        description: widget.description,
                        price: price,
                        quantity: quantity,
                        extra: extraDetails,
                        userEmail: email,
                      ),
                    );

                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${widget.name} added to cart',
                          style: TextStyle(color: Colors.white),
                        ),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: Color(0xFFFF7043),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Add to Cart',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}