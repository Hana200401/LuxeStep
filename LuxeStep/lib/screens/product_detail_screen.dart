import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import 'home_screen.dart';
import 'browse_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  final Map<String, String> product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late final CartService _cartService;
  int _selectedNav = 0;
  int _quantity = 1;
  String _selectedSize = '38';
  int _currentImage = 0;

  @override
  void initState() {
    super.initState();
    _cartService = CartService();
  }

  final List<String> sizes = ['36', '37', '38', '39', '40', '41'];

  List<String> get images {
    final selectedImage = widget.product['image'] ?? '';
    final gallery = <String>[
      selectedImage,
      'img/Blush Flats.png',
      'img/Velvet Flats.png',
      'img/Soft Heels.png',
    ];
    return gallery.where((img) => img.isNotEmpty).toSet().toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2A8A0),
      body: Column(
        children: [
          // ── Product Image ──
          SizedBox(
            height: 320,
            child: Stack(
              children: [
                // PageView images
                PageView.builder(
                  itemCount: images.length,
                  onPageChanged: (index) =>
                      setState(() => _currentImage = index),
                  itemBuilder: (context, index) {
                    return ClipRRect(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(30),
                        bottomRight: Radius.circular(30),
                      ),
                      child: Image.asset(
                        images[index],
                        fit: BoxFit.cover,
                        width: double.infinity,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFFCE93D8),
                          child: const Icon(Icons.image,
                              color: Colors.white54, size: 60),
                        ),
                      ),
                    );
                  },
                ),

                // Back button
                Positioned(
                  top: 48,
                  left: 16,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white54,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.arrow_back,
                          color: Colors.black, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Product Info ──
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dot indicators
                  Row(
                    children: List.generate(images.length, (index) {
                      return Container(
                        margin: const EdgeInsets.only(right: 5),
                        width: _currentImage == index ? 10 : 7,
                        height: _currentImage == index ? 10 : 7,
                        decoration: BoxDecoration(
                          color: _currentImage == index
                              ? Colors.black
                              : Colors.black38,
                          shape: BoxShape.circle,
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 10),

                  // Brand
                  const Text(
                    'LuxeStep',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                  ),

                  // Product name
                  Text(
                    widget.product['name'] ?? 'PRODUCT',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Rating
                  Row(
                    children: [
                      ...List.generate(
                        5,
                        (i) => const Icon(Icons.star,
                            color: Color(0xFFD4A017), size: 18),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        '5.0 (340 reviews)',
                        style: TextStyle(
                            color: Colors.black54, fontSize: 12),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  // Price
                  Text(
                    widget.product['price'] ?? '\$ 0',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Size selector
                  const Text(
                    'Selected Size',
                    style: TextStyle(
                        color: Colors.black54, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: sizes.map((size) {
                      final bool isSelected = _selectedSize == size;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedSize = size),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.black
                                : Colors.white38,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            size,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 12),

                  // Description
                  const Text(
                    'Premium comfort with elegant style for everyday wear.',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Quantity
                  Row(
                    children: [
                      const Text(
                        'Quality  ',
                        style: TextStyle(
                            color: Colors.black54, fontSize: 13),
                      ),
                      GestureDetector(
                        onTap: () {
                          if (_quantity > 1)
                            setState(() => _quantity--);
                        },
                        child: const Text(
                          ' - ',
                          style: TextStyle(
                              color: Colors.black,
                              fontSize: 20,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        ' $_quantity ',
                        style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _quantity++),
                        child: const Text(
                          ' +',
                          style: TextStyle(
                              color: Colors.black,
                              fontSize: 20,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Add to Cart button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        // Create product object for cart
                        final productData = {
                          'name': widget.product['name'],
                          'price': widget.product['price'],
                          'image': widget.product['image'],
                          'size': _selectedSize,
                          'quantity': _quantity,
                        };

                        // Add to cart
                        await _cartService.addToCart(productData);

                        if (!mounted) return;
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${widget.product['name']} added to cart!'),
                            backgroundColor: Colors.black87,
                            action: SnackBarAction(
                              label: 'VIEW CART',
                              textColor: const Color(0xFFF2A8A0),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const CartScreen()),
                                );
                              },
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE8909A),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        'ADD CART',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),

          // ── Bottom Navigation ──
          Container(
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
        ],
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
