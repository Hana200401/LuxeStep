import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/cart_service.dart';
import 'home_screen.dart';
import 'browse_screen.dart';
import 'profile_screen.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late final CartService _cartService;
  final int _selectedNav = 2;

  @override
  void initState() {
    super.initState();
    _cartService = CartService();
  }

  int get shipping => 110;
  int get discount => 40;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2A8A0),

      // ── AppBar ──
      appBar: AppBar(
        backgroundColor: const Color(0xFFF2A8A0),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => HomeScreen()),
              );
            }
          },
        ),
        centerTitle: false,
        title: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF2A8A0),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'MY CART',
            style: TextStyle(
              color: Colors.black,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: _cartService.getCartItems(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.black));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Your cart is empty',
                style: TextStyle(color: Colors.black54, fontSize: 18),
              ),
            );
          }

          final docs = snapshot.data!.docs;
          int subTotal = 0;
          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final int price = (data['price'] ?? 0).toInt();
            final int qty = (data['quantity'] ?? 1).toInt();
            subTotal += price * qty;
          }
          final int total = subTotal + shipping - discount;

          return Column(
            children: [
              // ── Cart Items ──
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  child: Column(
                    children: [
                      // Cart items list
                      ...docs.map((doc) {
                        final item = doc.data() as Map<String, dynamic>;
                        final String name = item['name'] ?? 'Unknown';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              // Circular product image
                              Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white, width: 2),
                                  image: DecorationImage(
                                    image: AssetImage(item['image'] ?? 'img/placeholder.png'),
                                    fit: BoxFit.cover,
                                    onError: (_, __) {},
                                  ),
                                  color: const Color(0xFFE8909A),
                                ),
                              ),

                              const SizedBox(width: 12),

                              // Product info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'LuxeStep',
                                      style: TextStyle(
                                        color: Color(0xFFF2A8A0),
                                        fontSize: 12,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                    Text(
                                      name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                    Text(
                                      'Size : ${item['size'] ?? 'N/A'}',
                                      style: const TextStyle(
                                        color: Colors.white54,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.end,
                                    children: [
                                      Row(
                                        children: [
                                          GestureDetector(
                                            onTap: () {
                                              _cartService.updateQuantity(name, (item['quantity'] ?? 1) - 1);
                                            },
                                            child: const Text(
                                              '-',
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 18,
                                                  fontWeight:
                                                      FontWeight.bold),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets
                                                .symmetric(horizontal: 6),
                                            child: Text(
                                              '${item['quantity'] ?? 1}',
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14),
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () {
                                              _cartService.updateQuantity(name, (item['quantity'] ?? 1) + 1);
                                            },
                                            child: const Text(
                                              '+',
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 18,
                                                  fontWeight:
                                                      FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '\$${item['price'] ?? 0}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                    onPressed: () => _cartService.removeFromCart(name),
                                  ),
                            ],
                          ),
                        );
                      }).toList(),

                      const SizedBox(height: 10),

                      // ── Order Summary ──
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFB07080),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Center(
                              child: Text(
                                'Order Summary',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _summaryRow('SUB TOTAL', '\$ $subTotal'),
                            _summaryRow('SHIPPING', '\$ $shipping'),
                            _summaryRow('DISCOUNT', '\$ $discount'),
                            const Divider(color: Colors.white30),
                            _summaryRow('Total', '\$ $total',
                                isBold: true),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Process to Pay ──
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    CheckoutScreen(
                                      subTotal: subTotal,
                                      total: total,
                                      items: docs.map((d) => d.data() as Map<String, dynamic>).toList(),
                                    ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: const StadiumBorder(),
                          ),
                          child: const Text(
                            'PROCESS TO PAY',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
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
          );
        },
      ),
    );
  }

  Widget _summaryRow(String label, String value,
      {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: isBold ? 18 : 13,
              fontWeight:
                  isBold ? FontWeight.bold : FontWeight.normal,
              letterSpacing: 1,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: isBold ? 18 : 13,
              fontWeight:
                  isBold ? FontWeight.bold : FontWeight.normal,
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
