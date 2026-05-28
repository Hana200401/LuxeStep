import 'package:flutter/material.dart';
import 'browse_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedCategory = 0;
  int _selectedNav = 0;

  final List<String> categories = ['Trending', 'Heels', 'Luxury', 'Casual', 'Sale'];

  final List<Map<String, String>> products = [
    {'name': 'BLUSH FLATS', 'price': '\$45', 'image': 'img/Blush Flats.png', 'category': 'Trending'},
    {'name': 'VELVET FLATS', 'price': '\$26', 'image': 'img/Velvet Flats.png', 'category': 'Trend'},
    {'name': 'ROSE HEELS', 'price': '\$45', 'image': 'img/Rose Heels.png', 'category': 'Heels'},
    {'name': 'FLORAL SNEAKERS', 'price': '\$67', 'image': 'img/Floral Sneakers.png', 'category': 'Casual'},
    {'name': 'TROPICAL HEELS', 'price': '\$42', 'image': 'img/Tropical Heels.jpg', 'category': 'Heels'},
    {'name': 'TROPIC PRINT', 'price': '\$45', 'image': 'img/Tropic Print.png', 'category': 'Casual'},
    {'name': 'MIDNIGHT FLATS', 'price': '\$35', 'image': 'img/Midnight Flats.jpg', 'category': 'Luxury'},
    {'name': 'GOLDEN FLATS', 'price': '\$32', 'image': 'img/Elegant beige flats with orange accents.png', 'category': 'Luxury'},
    {'name': 'SOFT HEELS', 'price': '\$45', 'image': 'img/Soft Heels.png', 'category': 'Heels'},
    {'name': 'BLUSH HEELS', 'price': '\$56', 'image': 'img/Blush Heels.jpg', 'category': 'Heels'},
    {'name': 'SPRING SNEAKERS', 'price': '\$65', 'image': 'img/Spring Sneakers.png', 'category': 'Casual'},
    {'name': 'ROYAL FLATS', 'price': '\$62', 'image': 'img/Royal Flats.png', 'category': 'Luxury'},
  ];

  List<Map<String, String>> get filteredProducts {
    if (_selectedCategory == 0) return products; // Trending shows all
    final categoryName = categories[_selectedCategory];
    return products.where((p) => p['category'] == categoryName).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2A8A0),

      // ── AppBar ──
      appBar: AppBar(
        backgroundColor: const Color(0xFFF2A8A0),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'LuxeStep',
          style: TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const BrowseScreen()),
                );
              },
              child: Container(
                width: 110,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search, color: Colors.black54, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'Search',
                      style: TextStyle(color: Colors.black54, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          // ── Category tabs ──
          Container(
            color: Colors.black,
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final bool isSelected = _selectedCategory == index;
                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedCategory = index),
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 4, vertical: 6),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFF2A8A0)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        categories[index],
                        style: TextStyle(
                          color: isSelected
                              ? Colors.black
                              : Colors.white,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ── Body ──
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // NEW HEELS ARRIVALS banner
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'NEW HEELS\nARRIVALS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF8B3A3A),
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                        height: 1.1,
                        letterSpacing: 1,
                      ),
                    ),
                  ),

                  // ── Circular Product Grid ──
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredProducts.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.75,
                      ),
                      itemBuilder: (context, index) {
                        final product = filteredProducts[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProductDetailScreen(
                                  product: product,
                                ),
                              ),
                            );
                          },
                          child: Column(
                            children: [
                              // Circular image
                              Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                  image: DecorationImage(
                                    image: AssetImage(
                                        product['image']!),
                                    fit: BoxFit.cover,
                                    onError: (_, __) {},
                                  ),
                                  color: const Color(0xFFE8909A),
                                ),
                              ),
                              const SizedBox(height: 6),
                              // Product name
                              Text(
                                product['name']!,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              // Price
                              Text(
                                product['price']!,
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Bottom Navigation ──
      bottomNavigationBar: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navIcon(Icons.home, 0),
            _navIcon(Icons.search, 1),
            _navIcon(Icons.shopping_cart_outlined, 2),
            _navIcon(Icons.person_outline, 3),
          ],
        ),
      ),
    );
  }

  Widget _navIcon(IconData icon, int index) {
    final bool isSelected = _selectedNav == index;
    return GestureDetector(
      onTap: () {
        if (_selectedNav == index) return;
        Widget? nextScreen;
        if (index == 0) nextScreen = const HomeScreen();
        if (index == 1) nextScreen = const BrowseScreen();
        if (index == 2) nextScreen = const CartScreen();
        if (index == 3) nextScreen = const ProfileScreen();
        if (nextScreen != null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => nextScreen!),
          );
        }
      },
      child: Icon(
        icon,
        color: isSelected
            ? const Color(0xFFF2A8A0)
            : Colors.black54,
        size: 26,
      ),
    );
  }
}
