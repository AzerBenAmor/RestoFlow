import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<String> topImages = [
    'assets/home1.jpg',
    'assets/home2.jpg',
    'assets/home3.jpg',
  ];

  @override
  void initState() {
    super.initState();
    Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_currentPage < topImages.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeInOutQuint,
      );
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFCFB),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 🔹 Luxury Hero Section
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.85,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: topImages.length,
                    onPageChanged: (int page) {
                      setState(() {
                        _currentPage = page;
                      });
                    },
                    itemBuilder: (_, index) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 1000),
                        curve: Curves.easeInOutQuint,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              topImages[index],
                              fit: BoxFit.cover,
                              color: Colors.black.withOpacity(0.2),
                              colorBlendMode: BlendMode.overlay,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.black.withOpacity(0.4),
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.3),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  // Luxury Overlay Content
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Luxury Header
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 800),
                            opacity: 1.0,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "RestoFlow",
                                  style: GoogleFonts.playfairDisplay(
                                    fontSize: 52,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    height: 0.9,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  height: 3,
                                  width: 80,
                                  color: const Color(0xFFC8A951),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  "Where culinary artistry\nmeets timeless elegance",
                                  style: GoogleFonts.cormorantGaramond(
                                    color: Colors.white.withOpacity(0.95),
                                    fontSize: 20,
                                    fontStyle: FontStyle.italic,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Spacer(),

                          // Luxury Indicators
                          Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(
                                  topImages.length,
                                      (index) => AnimatedContainer(
                                    duration: const Duration(milliseconds: 500),
                                    margin:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                    width: _currentPage == index ? 24 : 8,
                                    height: 3,
                                    decoration: BoxDecoration(
                                      color: _currentPage == index
                                          ? const Color(0xFFC8A951)
                                          : Colors.white.withOpacity(0.6),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 30),

                              // Luxury Button
                              _buildLuxuryCommanderButton(),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 🔹 Luxury Features Section
            Container(
              padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
              color: const Color(0xFFFAF8F5),
              child: Column(
                children: [
                  Text(
                    "The Art of Dining",
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 42,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                      letterSpacing: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 2,
                    width: 100,
                    color: const Color(0xFFC8A951),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Experience gastronomic excellence in every detail",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 20,
                      color: Colors.black54,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 60),

                  // Luxury Feature Cards
                  _buildLuxuryFeatureCard(
                    "assets/home4.jpg",
                    "Seasonal Masterpieces",
                    "Our chefs craft exquisite dishes using the finest seasonal ingredients, creating unforgettable culinary journeys.",
                    const Color(0xFFF8F4F0),
                  ),
                  const SizedBox(height: 40),
                  _buildLuxuryFeatureCard(
                    "assets/home5.jpg",
                    "Elegant Ambiance",
                    "Immerse yourself in sophisticated surroundings designed to enhance your dining experience.",
                    const Color(0xFFF5F0E6),
                  ),
                  const SizedBox(height: 40),
                  _buildLuxuryFeatureCard(
                    "assets/home6.jpg",
                    "Exceptional Service",
                    "Experience unparalleled service from our dedicated team, ensuring every moment is perfect.",
                    const Color(0xFFF0EDE5),
                  ),
                ],
              ),
            ),

            // 🔹 Luxury Testimonials Section
            Container(
              padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
              color: const Color(0xFF2C2C2C),
              child: Column(
                children: [
                  Text(
                    "Testimonials",
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 40),
                  _buildTestimonialCard(
                    "An unforgettable culinary journey. Every dish was a masterpiece!",
                    "Sophie Laurent",
                  ),
                  const SizedBox(height: 30),
                  _buildTestimonialCard(
                    "The ambiance, service, and food created the perfect evening.",
                    "Marcus Chen",
                  ),
                  const SizedBox(height: 30),
                  _buildTestimonialCard(
                    "Pure elegance and exceptional flavors. Highly recommended!",
                    "Isabella Rossi",
                  ),
                ],
              ),
            ),

            // 🔹 Final CTA Section
            Container(
              padding: const EdgeInsets.symmetric(vertical: 100, horizontal: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF1A1A1A),
                    Colors.black,
                  ],
                ),
              ),
              child: Column(
                children: [
                  Text(
                    "Ready for an\nExtraordinary Experience?",
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 44,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Reserve your table and embark on a culinary adventure",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 20,
                      color: Colors.white70,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 50),
                  _buildLuxuryCommanderButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔸 Luxury Commander Button
  Widget _buildLuxuryCommanderButton() {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFC8A951), Color(0xFFD4B668)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFC8A951).withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => const LoginScreen(),
                transitionsBuilder: (_, animation, __, child) {
                  return FadeTransition(
                    opacity: animation,
                    child: child,
                  );
                },
              ),
            );
          },
          icon: const Icon(Icons.arrow_forward, color: Colors.white, size: 22),
          label: const Padding(
            padding: EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: Text(
              "Reserve Your Experience",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.1,
              ),
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
        ),
      ),
    );
  }

  // 🔸 Luxury Feature Card
  Widget _buildLuxuryFeatureCard(
      String imagePath, String title, String description, Color backgroundColor) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: Stack(
              children: [
                Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  height: 280,
                  width: double.infinity,
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.3),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  description,
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 18,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🔸 Testimonial Card
  Widget _buildTestimonialCard(String quote, String author) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.format_quote_rounded,
            color: const Color(0xFFC8A951),
            size: 40,
          ),
          const SizedBox(height: 20),
          Text(
            quote,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 22,
              color: Colors.white,
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Text(
            author,
            style: GoogleFonts.playfairDisplay(
              fontSize: 18,
              color: const Color(0xFFC8A951),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}