import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'product_detail_screen.dart';

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  int _selectedNav = 1;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> products = [
    {'name': 'BLUSH FLATS', 'price': '\$45', 'image': 'img/Blush Flats.png'},
    {'name': 'VELVET FLATS', 'price': '\$26', 'image': 'img/Velvet Flats.png'},
    {'name': 'ROSE HEELS', 'price': '\$45', 'image': 'img/Rose Heels.png'},
    {'name': 'FLORAL SNEAKERS', 'price': '\$67', 'image': 'img/Floral Sneakers.png'},
    {'name': 'TROPICAL HEELS', 'price': '\$42', 'image': 'img/Tropical Heels.jpg'},
    {'name': 'TROPIC PRINT', 'price': '\$45', 'image': 'img/Tropic Print.png'},
    {'name': 'MIDNIGHT FLATS', 'price': '\$35', 'image': 'img/Midnight Flats.jpg'},
    {'name': 'GOLDEN FLATS', 'price': '\$32', 'image': 'img/Elegant beige flats with orange accents.png'},
    {'name': 'SOFT HEELS', 'price': '\$45', 'image': 'img/Soft Heels.png'},
    {'name': 'BLUSH HEELS', 'price': '\$56', 'image': 'img/Blush Heels.jpg'},
    {'name': 'SPRING SNEAKERS', 'price': '\$65', 'image': 'img/Spring Sneakers.png'},
    {'name': 'ROYAL FLATS', 'price': '\$62', 'image': 'img/Royal Flats.png'},
  ];

  List<Map<String, String>> get filteredProducts {
    if (_searchQuery.isEmpty) return products;
    return products
        .where((p) =>
            p['name']!.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2A8A0),

      // ── AppBar with real search ──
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
            child: SizedBox(
              width: 130,
              height: 36,
              child: TextField(
                controller: _searchController,
                autofocus: true,
                style:
                    const TextStyle(color: Colors.black, fontSize: 13),
                onChanged: (value) =>
                    setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search...',
                  hintStyle: const TextStyle(
                      color: Colors.black54, fontSize: 13),
                  prefixIcon: const Icon(Icons.search,
                      color: Colors.black54, size: 16),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // ── Circular Product Grid ──
      body: filteredProducts.isEmpty
          ? const Center(
              child: Text(
                'No products found',
                style: TextStyle(
                    color: Colors.black54, fontSize: 16),
              ),
            )
          : Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 8),
              child: GridView.builder(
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
