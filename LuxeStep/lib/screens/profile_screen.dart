import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/profile_service.dart';
import '../services/order_service.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'browse_screen.dart';
import 'cart_screen.dart';
import 'login_screen.dart';
import 'orders_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final int _selectedNav = 3;
  late final ProfileService _profileService;
  late final OrderService _orderService;
  late final AuthService _authService;

  @override
  void initState() {
    super.initState();
    _profileService = ProfileService();
    _orderService = OrderService();
    _authService = AuthService();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2A8A0),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Profile',
                        style: TextStyle(
                          color: Colors.black26,
                          fontSize: 28,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  // ── Blue bordered container ──
                  Container(
                    margin: const EdgeInsets.fromLTRB(6, 8, 6, 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        // ── Header ──
                        StreamBuilder<DocumentSnapshot>(
                          stream: _profileService.getUserData(),
                          builder: (context, snapshot) {
                            String name = 'Loading...';
                            String email = 'Loading...';
                            String phone = 'Loading...';

                            if (snapshot.hasData && snapshot.data!.exists) {
                              final data = snapshot.data!.data() as Map<String, dynamic>;
                              name = data['name'] ?? 'N/A';
                              email = data['email'] ?? 'N/A';
                              phone = data['phone'] ?? 'N/A';
                            }

                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: const BoxDecoration(
                                color: Color(0xFFE8909A),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(14),
                                  topRight: Radius.circular(14),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      // MY Account title
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.black,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Text(
                                          'MY Account',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ),
                                      
                                      // Edit Button
                                      IconButton(
                                        icon: const Icon(Icons.edit, color: Colors.white),
                                        onPressed: () {
                                          _showEditProfileDialog(name, phone);
                                        },
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 16),

                                  // Avatar + user info
                                  Row(
                                    children: [
                                      // Avatar
                                      Container(
                                        width: 70,
                                        height: 70,
                                        decoration: BoxDecoration(
                                          color: Colors.white38,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: Colors.white,
                                              width: 2),
                                        ),
                                        child: const Icon(Icons.person, color: Colors.white, size: 40),
                                      ),

                                      const SizedBox(width: 16),

                                      // User details
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            name.toUpperCase(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                          Text(
                                            email.toUpperCase(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            phone,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        // ── Recent Orders ──
                        StreamBuilder<QuerySnapshot>(
                          stream: _orderService.getOrders(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Padding(
                                padding: EdgeInsets.all(20),
                                child: CircularProgressIndicator(color: Colors.black),
                              );
                            }

                            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                              return const Padding(
                                padding: EdgeInsets.all(20),
                                child: Text('No orders yet'),
                              );
                            }

                            // Sort orders by createdAt manually since index might not be ready
                            var docs = snapshot.data!.docs;
                            docs.sort((a, b) {
                              final aTime = (a.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
                              final bTime = (b.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
                              if (aTime == null || bTime == null) return 0;
                              return bTime.compareTo(aTime);
                            });

                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 16),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: docs.take(3).map((doc) {
                                    final data = doc.data() as Map<String, dynamic>;
                                    final items = data['items'] as List<dynamic>;
                                    if (items.isEmpty) return const SizedBox();
                                    final firstItem = items[0] as Map<String, dynamic>;

                                    return Padding(
                                      padding: const EdgeInsets.only(right: 16),
                                      child: Column(
                                        children: [
                                          // Circular image
                                          Container(
                                            width: 80,
                                            height: 80,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: Colors.white,
                                                  width: 2),
                                              image: DecorationImage(
                                                image: AssetImage(
                                                    firstItem['image'] ?? 'img/placeholder.png'),
                                                fit: BoxFit.cover,
                                                onError: (_, __) {},
                                              ),
                                              color:
                                                  const Color(0xFFE8909A),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            (firstItem['name'] ?? 'Item').toString().toUpperCase(),
                                            style: const TextStyle(
                                              color: Colors.black,
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          Text(
                                            '\$${data['totalAmount']}',
                                            style: const TextStyle(
                                              color: Colors.black87,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            );
                          },
                        ),

                        // ── Menu Buttons ──
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16),
                          child: Column(
                            children: [
                              _menuButton('MY ORDER',
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => const OrdersScreen()),
                                    );
                                  }),
                                  
                              const SizedBox(height: 10),
                              _menuButton('SAVED ADDRESS',
                                  onTap: () {}),
                              const SizedBox(height: 10),
                              _menuButton('PAYMENT METHOD',
                                  onTap: () {}),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Support label
                        const Padding(
                          padding:
                              EdgeInsets.only(left: 16, bottom: 8),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Support',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),

                        // Support buttons
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16),
                          child: Column(
                            children: [
                              _menuButton('REWARDS POINT',
                                  onTap: () {}),
                              const SizedBox(height: 10),
                              _menuButton('SETTING',
                                  onTap: () {}),
                              const SizedBox(height: 10),

                              // Log Out button
                              _menuButton(
                                'LOG OUT',
                                onTap: () async {
                                  await _authService.logout();
                                  if (!mounted) return;
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const LoginScreen(),
                                    ),
                                    (route) => false,
                                  );
                                },
                                textColor: Colors.black,
                                bgColor: const Color(0xFFF2A8A0),
                              ),

                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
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

  void _showEditProfileDialog(String currentName, String currentPhone) {
    final nameController = TextEditingController(text: currentName);
    final phoneController = TextEditingController(text: currentPhone);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFF2A8A0),
        title: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'Phone'),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL', style: TextStyle(color: Colors.black54)),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = nameController.text.trim();
              final newPhone = phoneController.text.trim();

              if (newName.isEmpty || newPhone.isEmpty) return;

              final error = await _profileService.updateProfile(
                name: newName,
                phone: newPhone,
              );

              if (!mounted) return;
              Navigator.pop(context);

              if (error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error), backgroundColor: Colors.red),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
            child: const Text('SAVE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _menuButton(
    String label, {
    required VoidCallback onTap,
    Color textColor = Colors.white,
    Color bgColor = const Color(0xFFE8909A),
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 260,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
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
