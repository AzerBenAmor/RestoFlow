import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../db/cart_dao.dart';
import '../db/food_dao.dart';
import '../db/favorite_dao.dart';
import '../db/session.dart';
import '../db/user_dao.dart';
import 'dish_details_screen.dart';
import 'cart_screen.dart';
import 'login_screen.dart';
import 'order_tracking_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});
  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> with TickerProviderStateMixin {
  final cartDao = CartDao();
  final foodDao = FoodDao();
  final favoriteDao = FavoriteDao();
  final userDao = UserDao();

  List<Map<String, dynamic>> foods = [];
  List<Map<String, dynamic>> filteredFoods = [];
  String searchQuery = '';
  String selectedCategory = "All";
  String selectedSort = "None";
  String selectedTag = "All";
  String selectedFoodType = "All";
  bool onlyWithImage = false;
  int _selectedIndex = 0;
  int _points = 0;
  late final WebViewController _webViewController;

  late final AnimationController _fabAnimationController;
  late final Animation<double> _fabScaleAnimation;

  final List<String> categories = [
    "All", "Pizza", "Tacos", "Burger", "Pasta", "Dessert", "Drink"
  ];
  final List<String> sortOptions = [
    "None", "Price: Low to High", "Price: High to Low"
  ];
  final List<String> tagFilters = [
    "All", "Spicy", "Sweet", "Salty", "Vegan", "Vegetarian",
    "Gluten-free", "Popular", "New"
  ];

  final List<Map<String, dynamic>> foodTypes = [
    {"name": "All", "image": "assets/all_foods.png", "color": Color(0xFFFF7043)},
    {"name": "Spaghetti", "image": "assets/spaghetti.png", "color": Color(0xFFFF7043)},
    {"name": "Pizza", "image": "assets/pizza.png", "color": Color(0xFFFF7043)},
    {"name": "Burger", "image": "assets/burger.png", "color": Color(0xFFFF7043)},
    {"name": "Salad", "image": "assets/salad.png", "color": Color(0xFFFF7043)},
    {"name": "Dessert", "image": "assets/cheesecake.png", "color": Color(0xFFFF7043)},
    {"name": "Drink", "image": "assets/drink.png", "color": Color(0xFFFF7043)},
    {"name": "Sandwich", "image": "assets/sandwich.png", "color": Color(0xFFFF7043)},
    {"name": "Soup", "image": "assets/soup.png", "color": Color(0xFFFF7043)},
  ];

  @override
  void initState() {
    super.initState();
    _loadFoods();
    _loadPoints();
    _initializeWebViewController();

    _fabAnimationController = AnimationController(vsync: this, duration: Duration(milliseconds: 800));
    _fabScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fabAnimationController, curve: Curves.elasticOut),
    );
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    super.dispose();
  }

  void _initializeWebViewController() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (int progress) {},
        onPageStarted: (String url) {},
        onPageFinished: (String url) {},
        onWebResourceError: (WebResourceError error) {},
      ));
  }

  Future<void> _loadFoods() async {
    foods = await foodDao.getAllFoods();
    _applyFilters();
    setState(() {});
  }

  Future<void> _loadPoints() async {
    final email = currentUserEmail ?? "";
    final pts = await userDao.getPoints(email);
    setState(() => _points = pts);
  }

  void _applyFilters() {
    filteredFoods = foods.where((dish) {
      final matchesSearch = searchQuery.isEmpty ||
          dish['name'].toString().toLowerCase().contains(searchQuery.toLowerCase());
      final matchesCategory = selectedCategory == "All" ||
          (dish['description'] ?? "").toString().toLowerCase().contains(selectedCategory.toLowerCase());
      final matchesImage = !onlyWithImage ||
          (dish['image'] != null && dish['image'].toString().isNotEmpty);
      final matchesTag = selectedTag == "All" ||
          (dish['tags'] ?? "").toString().toLowerCase().contains(selectedTag.toLowerCase());
      final matchesFoodType = selectedFoodType == "All" ||
          dish['name'].toString().toLowerCase().contains(selectedFoodType.toLowerCase());
      return matchesSearch && matchesCategory && matchesImage && matchesTag && matchesFoodType;
    }).toList();

    if (selectedSort == "Price: Low to High") {
      filteredFoods.sort((a, b) => (a['price'] as num).compareTo(b['price'] as num));
    } else if (selectedSort == "Price: High to Low") {
      filteredFoods.sort((a, b) => (b['price'] as num).compareTo(a['price'] as num));
    }
  }

  void _selectFoodType(String foodType) {
    setState(() {
      selectedFoodType = foodType;
      _applyFilters();
    });
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LuxuryFilterSheet(
        selectedCategory: selectedCategory,
        selectedSort: selectedSort,
        onApply: (cat, sort) {
          setState(() {
            selectedCategory = cat;
            selectedSort = sort;
            _applyFilters();
          });
        },
      ),
    );
  }

  void _showChatbotDialog() {
    _loadHtmlContent();
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.85),
      builder: (context) => LuxuryChatbotDialog(controller: _webViewController),
    );
  }

  void _loadHtmlContent() {
    final htmlContent = '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
        body {margin:0;padding:0;background:transparent;font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,sans-serif;}
        #chatbase-container {width:100%;height:100%;background:transparent;}
    </style>
</head>
<body>
    <div id="chatbase-container"></div>
    <script>
        (function(){if(!window.chatbase||window.chatbase("getState")!=="initialized"){window.chatbase=(...a)=>{if(!window.chatbase.q){window.chatbase.q=[]}window.chatbase.q.push(a)};window.chatbase=new Proxy(window.chatbase,{get(t,p){if(p==="q")return t.q;return(...a)=>t(p,...a)}})}const l=()=>{const s=document.createElement("script");s.src="https://www.chatbase.co/embed.min.js";s.id="X52fdAQM-W91tKEHlRpM8";s.domain="www.chatbase.co";document.body.appendChild(s)};if(document.readyState==="complete"){l()}else{window.addEventListener("load",l)}})();
    </script>
</body>
</html>
    ''';
    _webViewController.loadHtmlString(htmlContent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "RestoFlow",
          style: GoogleFonts.playfairDisplay(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.chat, color: Color(0xFFFF7043)),
            onPressed: _showChatbotDialog,
            tooltip: 'Chat Assistant',
          ),
          _buildPointsBadge(),
          IconButton(
            icon: Icon(Icons.filter_list, color: Color(0xFFFF7043)),
            onPressed: _showFilterDialog,
            tooltip: 'Filters',
          ),
          IconButton(
            icon: Icon(Icons.receipt_long, color: Color(0xFFFF7043)),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderTrackingScreen()))
                  .then((_) => _loadPoints());
            },
            tooltip: 'Order Tracking',
          ),
          IconButton(
            icon: Icon(Icons.logout, color: Color(0xFFFF7043)),
            onPressed: () => _showLogoutDialog(context),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              _buildLuxurySearchBar(),
              const SizedBox(height: 24),
              _buildFoodTypesSection(),
              const SizedBox(height: 24),
              Expanded(child: _buildLuxuryFoodGrid()),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildLuxuryBottomBar(),
      floatingActionButton: ScaleTransition(
        scale: _fabScaleAnimation,
        child: FloatingActionButton(
          heroTag: "chatbot_fab",
          backgroundColor: Color(0xFFFF7043),
          elevation: 15,
          onPressed: _showChatbotDialog,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFFFF8A65), Color(0xFFFF7043)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(Icons.chat, color: Colors.white, size: 28),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
    );
  }

  Widget _buildPointsBadge() {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: _loadPoints,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF7043).withOpacity(0.3), Color(0xFFFF7043).withOpacity(0.1)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Color(0xFFFF7043), width: 1.5),
            boxShadow: [
              BoxShadow(color: Color(0xFFFF7043).withOpacity(0.3), blurRadius: 8, offset: Offset(0, 2))
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
              const SizedBox(width: 6),
              Text(
                '$_points',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLuxurySearchBar() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: Offset(0, 10)),
          BoxShadow(color: Color(0xFFFF7043).withOpacity(0.15), blurRadius: 30),
        ],
      ),
      child: TextField(
        onChanged: (v) {
          setState(() {
            searchQuery = v;
            _applyFilters();
          });
        },
        style: const TextStyle(color: Colors.white, fontSize: 17),
        decoration: InputDecoration(
          hintText: "Discover exquisite dishes...",
          hintStyle: GoogleFonts.playfairDisplay(
            color: Colors.white54,
            fontStyle: FontStyle.italic,
            fontSize: 16,
          ),
          prefixIcon: const Icon(Icons.search, color: Color(0xFFFF7043), size: 28),
          filled: true,
          fillColor: Colors.white.withOpacity(0.08),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 20),
        ),
      ),
    );
  }

  Widget _buildFoodTypesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Collections",
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: foodTypes.length,
            itemBuilder: (context, index) {
              final type = foodTypes[index];
              final selected = selectedFoodType == type["name"];
              return ZoomIn(
                duration: Duration(milliseconds: 600 + index * 100),
                child: GestureDetector(
                  onTap: () => _selectFoodType(type["name"]),
                  child: Container(
                    width: 90,
                    margin: const EdgeInsets.only(right: 16),
                    child: Column(
                      children: [
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: selected
                                ? LinearGradient(colors: [Color(0xFFFF7043), Color(0xFFFF8A65)])
                                : null,
                            color: selected ? null : Colors.white.withOpacity(0.1),
                            border: Border.all(
                              color: selected ? Color(0xFFFF7043) : Colors.white24,
                              width: selected ? 3 : 2,
                            ),
                            boxShadow: selected
                                ? [BoxShadow(color: Color(0xFFFF7043).withOpacity(0.6), blurRadius: 20)]
                                : [],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              type["image"],
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.restaurant_menu,
                                color: selected ? Colors.white : Color(0xFFFF7043),
                                size: 34,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          type["name"],
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 13,
                            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                            color: selected ? Color(0xFFFF7043) : Colors.white70,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLuxuryFoodGrid() {
    if (filteredFoods.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 90, color: Colors.white24),
            const SizedBox(height: 20),
            Text(
              "No masterpieces found",
              style: GoogleFonts.playfairDisplay(fontSize: 26, color: Colors.white38),
            ),
            Text("Try refining your taste", style: TextStyle(color: Colors.white24)),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.76,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
      ),
      itemCount: filteredFoods.length,
      itemBuilder: (context, index) {
        final dish = filteredFoods[index];
        final tags = (dish['tags'] ?? '')
            .toString()
            .split(',')
            .where((e) => e.isNotEmpty)
            .take(2)
            .toList();

        return ZoomIn(
          duration: Duration(milliseconds: 500 + index * 80),
          child: LuxuryFoodCard(
            dish: dish,
            tags: tags,
            isFavoriteFuture: favoriteDao.isFavorite(dish["id"], currentUserEmail ?? ""),
            onFavoriteToggle: () async {
              final email = currentUserEmail ?? "";
              final isFav = await favoriteDao.isFavorite(dish["id"], email);
              if (isFav) {
                await favoriteDao.removeFavorite(dish["id"], email);
              } else {
                await favoriteDao.addFavorite({
                  'userEmail': email,
                  'foodId': dish["id"],
                  'name': dish["name"],
                  'price': dish["price"],
                  'image': dish["image"],
                  'description': dish["description"],
                });
              }
              setState(() {});
            },
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DishDetailsScreen(
                    name: dish["name"],
                    price: '${dish["price"]} €',
                    image: dish["image"] ?? 'assets/placeholder.png',
                    description: dish["description"] ?? '',
                  ),
                ),
              );
              setState(() {});
            },
          ),
        );
      },
    );
  }

  Widget _buildLuxuryBottomBar() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: const Color(0xFF2A2A2A).withOpacity(0.95),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 30)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          currentIndex: _selectedIndex,
          onTap: _onNavTapped,
          selectedItemColor: const Color(0xFFFF7043),
          unselectedItemColor: Colors.white60,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.favorite_rounded), label: 'Favorites'),
            BottomNavigationBarItem(icon: Icon(Icons.shopping_basket_rounded), label: 'Cart'),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  void _onNavTapped(int index) {
    setState(() => _selectedIndex = index);
    if (index == 1) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesScreen()))
          .then((_) => _loadPoints());
    } else if (index == 2) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()))
          .then((_) => _loadPoints());
    } else if (index == 3) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()))
          .then((_) => _loadPoints());
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text("Au revoir", style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 26)),
        content: const Text("Are you sure you want to leave?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Stay", style: TextStyle(color: Color(0xFFFF7043))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7043),
              shape: const StadiumBorder(),
            ),
            onPressed: () {
              currentUserEmail = null;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (r) => false,
              );
            },
            child: const Text("Logout", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Color _getTagColor(String tag) {
    final t = tag.toLowerCase().trim();
    if (t.contains('spicy')) return Colors.red.shade700;
    if (t.contains('sweet')) return Colors.orange.shade700;
    if (t.contains('vegan')) return Colors.green.shade700;
    if (t.contains('popular')) return Colors.pink.shade700;
    if (t.contains('new')) return Colors.cyan.shade700;
    return const Color(0xFFFF7043);
  }
}

// ==================== LUXURY FOOD CARD ====================
class LuxuryFoodCard extends StatelessWidget {
  final Map<String, dynamic> dish;
  final List<String> tags;
  final Future<bool> isFavoriteFuture;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onTap;

  const LuxuryFoodCard({
    required this.dish,
    required this.tags,
    required this.isFavoriteFuture,
    required this.onFavoriteToggle,
    required this.onTap,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2A2A2A), Color(0xFF333333)],
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 20, offset: const Offset(0, 10)),
            BoxShadow(color: Color(0xFFFF7043).withOpacity(0.15), blurRadius: 30),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Image
              Positioned.fill(
                child: dish["image"] != null && dish["image"].toString().isNotEmpty
                    ? Image.file(File(dish["image"]), fit: BoxFit.cover)
                    : Container(
                  color: Colors.white10,
                  child: const Icon(Icons.restaurant_menu, size: 60, color: Color(0xFFFF7043)),
                ),
              ),
              // Dark overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withOpacity(0.85)],
                      stops: const [0.4, 1.0],
                    ),
                  ),
                ),
              ),
              // Content
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dish["name"],
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${dish["price"]} €',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFF7043),
                        ),
                      ),
                      if (tags.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          children: tags.map((t) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: Text(
                              t.trim(),
                              style: const TextStyle(fontSize: 10, color: Colors.white),
                            ),
                          )).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              // Favorite
              Positioned(
                top: 12,
                right: 12,
                child: FutureBuilder<bool>(
                  future: isFavoriteFuture,
                  builder: (ctx, snapshot) {
                    final isFav = snapshot.data ?? false;
                    return GestureDetector(
                      onTap: onFavoriteToggle,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withOpacity(0.5),
                          boxShadow: isFav
                              ? [BoxShadow(color: Colors.red.withOpacity(0.6), blurRadius: 12)]
                              : [],
                        ),
                        child: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? Colors.red : Colors.white,
                          size: 24,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== LUXURY FILTER SHEET ====================
class LuxuryFilterSheet extends StatefulWidget {
  final String selectedCategory;
  final String selectedSort;
  final Function(String, String) onApply;

  const LuxuryFilterSheet({
    required this.selectedCategory,
    required this.selectedSort,
    required this.onApply,
    Key? key,
  }) : super(key: key);

  @override
  State<LuxuryFilterSheet> createState() => _LuxuryFilterSheetState();
}

class _LuxuryFilterSheetState extends State<LuxuryFilterSheet> {
  late String cat;
  late String sort;

  @override
  void initState() {
    super.initState();
    cat = widget.selectedCategory;
    sort = widget.selectedSort;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        gradient: LinearGradient(colors: [Color(0xFF2A2A2A), Color(0xFF1E1E1E)]),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 30,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(3))),
            const SizedBox(height: 20),
            Text(
              "Curate Your Experience",
              style: GoogleFonts.playfairDisplay(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 30),
            Text("Category", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ["All", "Pizza", "Tacos", "Burger", "Pasta", "Dessert", "Drink"].map((c) {
                final selected = cat == c;
                return ChoiceChip(
                  label: Text(c, style: TextStyle(color: selected ? Colors.white : Colors.black87)),
                  selected: selected,
                  selectedColor: const Color(0xFFFF7043),
                  backgroundColor: Colors.white.withOpacity(0.1),
                  onSelected: (_) => setState(() => cat = c),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text("Sort by", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: ["None", "Price: Low to High", "Price: High to Low"].map((s) {
                final selected = sort == s;
                return ChoiceChip(
                  label: Text(s, style: TextStyle(color: selected ? Colors.white : Colors.black87)),
                  selected: selected,
                  selectedColor: const Color(0xFFFF7043),
                  backgroundColor: Colors.white.withOpacity(0.1),
                  onSelected: (_) => setState(() => sort = s),
                );
              }).toList(),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF7043),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 12,
                  shadowColor: const Color(0xFFFF7043).withOpacity(0.5),
                ),
                onPressed: () {
                  widget.onApply(cat, sort);
                  Navigator.pop(context);
                },
                child: Text(
                  "Reveal Selection",
                  style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== LUXURY CHATBOT DIALOG ====================
class LuxuryChatbotDialog extends StatelessWidget {
  final WebViewController controller;
  const LuxuryChatbotDialog({required this.controller, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(colors: [Color(0xFF2A2A2A), Color(0xFF1E1E1E)]),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.7), blurRadius: 40, offset: const Offset(0, 20))],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFF7043).withOpacity(0.15),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.smart_toy_rounded, color: Color(0xFFFF7043), size: 30),
                  const SizedBox(width: 12),
                  Text(
                    "Your Personal Concierge",
                    style: GoogleFonts.playfairDisplay(fontSize: 20, color: Colors.white),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                child: WebViewWidget(controller: controller),
              ),
            ),
          ],
        ),
      ),
    );
  }
}