import 'package:flutter/material.dart';
import '../services/order_service.dart';
import '../services/cart_service.dart';
import 'home_screen.dart';
import 'browse_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final int subTotal;
  final int total;
  final List<Map<String, dynamic>> items;

  const CheckoutScreen({
    super.key,
    required this.subTotal,
    required this.total,
    required this.items,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _selectedNav = 2;
  int _selectedPayment = 0;

  final OrderService _orderService = OrderService();
  final CartService _cartService = CartService();

  final List<String> paymentMethods = [
    'Cash On Delivery',
    'Credit / Debit Card',
    'Bank Payment',
  ];

  final _fullNameController = TextEditingController();
  final _address1Controller = TextEditingController();
  final _address2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _zipController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isLoading = false;

  void _placeOrder() async {
    if (_fullNameController.text.isEmpty ||
        _address1Controller.text.isEmpty ||
        _cityController.text.isEmpty ||
        _zipController.text.isEmpty ||
        _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all delivery details')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final String address = _address1Controller.text + 
        (_address2Controller.text.isNotEmpty ? ', ' + _address2Controller.text : '');

    final error = await _orderService.placeOrder(
      items: widget.items,
      fullName: _fullNameController.text,
      address: address,
      city: _cityController.text,
      zip: _zipController.text,
      phone: _phoneController.text,
      paymentMethod: paymentMethods[_selectedPayment],
      totalAmount: widget.total,
    );

    if (error == null) {
      await _cartService.clearCart();
      if (!mounted) return;
      
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          backgroundColor: const Color(0xFFE8909A),
          title: const Text(
            'Order Placed!',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Your order has been placed successfully.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => HomeScreen()),
                  (route) => false,
                );
              },
              child: const Text(
                'OK',
                style: TextStyle(color: Colors.black),
              ),
            ),
          ],
        ),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $error')),
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2A8A0),

      // ── AppBar ──
      appBar: AppBar(
        backgroundColor: const Color(0xFFF2A8A0),
        elevation: 0,
        leading: GestureDetector(
          onTap: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => HomeScreen()),
              );
            }
          },
          child: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: const Text(
          'Check Out screen',
          style: TextStyle(color: Colors.black54, fontSize: 14),
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Delivery Address Card ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8909A),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        // Full Name
                        _inputField(
                          controller: _fullNameController,
                          hint: 'Full Name',
                        ),
                        const SizedBox(height: 10),

                        // Address Line 1
                        _inputField(
                          controller: _address1Controller,
                          hint: 'Address Line 1',
                        ),
                        const SizedBox(height: 10),

                        // Address Line 2
                        _inputField(
                          controller: _address2Controller,
                          hint: 'Address Line 2 (Optional)',
                        ),
                        const SizedBox(height: 10),

                        // City & Zip
                        Row(
                          children: [
                            Expanded(
                              child: _inputField(
                                controller: _cityController,
                                hint: 'City',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _inputField(
                                controller: _zipController,
                                hint: 'Zip code',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Phone Number
                        _inputField(
                          controller: _phoneController,
                          hint: 'Phone Number',
                          keyboardType: TextInputType.phone,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Payment Method ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8909A),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Payment method',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),

                        ...List.generate(
                            paymentMethods.length, (index) {
                          final bool isSelected =
                              _selectedPayment == index;
                          return GestureDetector(
                            onTap: () => setState(
                                () => _selectedPayment = index),
                            child: Container(
                              margin:
                                  const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius:
                                    BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    paymentMethods[index],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.green
                                          : Colors.white38,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Order Summary ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8909A),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Center(
                          child: Text(
                            'Order Summary',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _orderRow('SUB TOTAL', '\$ ${widget.subTotal}'),
                        _orderRow('SHIPPING', '\$ 110'),
                        _orderRow('DISCOUNT', '\$ 40'),
                        const Divider(color: Colors.black26),
                        _orderRow('Total', '\$ ${widget.total}', isBold: true),
                        const SizedBox(height: 16),

                        // PAY button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _placeOrder,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(10),
                              ),
                            ),
                            child: _isLoading 
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                                  'PAY',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 3,
                                  ),
                                ),
                          ),
                        ),
                      ],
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
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(color: Colors.white70, fontSize: 13),
        filled: true,
        fillColor: Colors.black,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _orderRow(String label, String value,
      {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.black,
              fontSize: isBold ? 18 : 12,
              fontWeight:
                  isBold ? FontWeight.bold : FontWeight.normal,
              letterSpacing: 1,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.black,
              fontSize: isBold ? 18 : 12,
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
