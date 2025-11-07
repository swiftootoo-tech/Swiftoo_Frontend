import 'dart:ui';
import 'package:e_commerce_project/pages/my_orders_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/user_provider.dart';
import 'about_page.dart';
import 'cart_page.dart';
import 'user_profile_page.dart';
import 'product_page.dart';

class MainHomePage extends StatefulWidget {
  const MainHomePage({super.key});

  @override
  State<MainHomePage> createState() => _MainHomePageState();
}

class _MainHomePageState extends State<MainHomePage> {
  int _currentIndex = 0;

  final List<String> _titles = [
    'Home',
    'Products',
    'About Us',
    'Your Cart',
    'My Orders',
  ];

  final List<Widget> _pages = [
    const HomeContent(),
    const ProductPage(),
    const AboutPage(),
    const CartPage(),
    const MyOrdersPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFFF4528),
        flexibleSpace: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 5),
            child: Container(
              color: const Color.fromARGB(255, 255, 255, 255).withOpacity(0.1),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _titles[_currentIndex],
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 255, 255, 255),
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.person, color: Color.fromARGB(255, 255, 255, 255)),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const UserProfilePage()),
                              );
                            },
                          ),
                          Stack(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.shopping_cart, color: Color.fromARGB(255, 255, 255, 255)),
                                onPressed: () {
                                  setState(() {
                                    _currentIndex = 3;
                                  });
                                },
                              ),
                              if (cart.totalItems > 0)
                                Positioned(
                                  right: 6,
                                  top: 6,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Color.fromARGB(255, 175, 165, 165),
                                      shape: BoxShape.circle,
                                      
                                    ),
                                    child: Text(
                                      cart.totalItems.toString(),
                                      style: const TextStyle(color: Color.fromARGB(255, 0, 0, 0), fontSize: 12),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFFFFF),
              Color.fromARGB(255, 255, 255, 255),
              Color(0xFFFFFFFF),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _pages[_currentIndex],
      ),
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            selectedItemColor: const Color.fromARGB(255, 255, 255, 255),
            unselectedItemColor: const Color.fromARGB(255, 249, 191, 191),
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: const Color(0xFFFF4528).withOpacity(0.8),
            elevation: 0,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Products'),
              BottomNavigationBarItem(icon: Icon(Icons.info_outline), label: 'About Us'),
              BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Your Cart'),
              BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'My Orders'),
            ],
          ),
        ),
      ),
    );
  }
}

// // 🛒 Dummy My Orders Page
// class MyOrdersPage extends StatelessWidget {
//   const MyOrdersPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: ElevatedButton(
//         onPressed: () {
//           // TODO: Fetch user orders from backend.
//           final pastOrders = <String>[
//             // Replace with real fetched orders
//           ];
//           // Example: Show a dialog or print orders
//           showDialog(
//             context: context,
//             builder: (_) => AlertDialog(
//               title: const Text('My Orders'),
//               content: Text(pastOrders.isEmpty
//                   ? 'No orders found.'
//                   : pastOrders.join('\n')),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: const Text('OK'),
//                 ),
//               ],
//             ),
//           );
//         },
//         child: const Text('My Orders'),
//       ),
//     );
//   }
// }

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    final username = Provider.of<UserProvider>(context).username ?? 'User';
    final cart = Provider.of<CartProvider>(context);

    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        // 👤 User Greeting Section with Glass Effect
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 5),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/images/user.jpg',
                      width: 60,
                      height: 60,
                      fit: BoxFit.fitHeight,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Welcome,",
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                      Text(
                        username,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4A234E),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // 🟣 Glass Company Info Box
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
            child: Container(
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 253, 211, 205).withOpacity(0.6),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4A234E).withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/image.png',
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: Text(
                        "At Swiftoo, we believe life’s essentials should be delivered to your doorstep in just minutes.",
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF4A234E),
                        ),
                        textAlign: TextAlign.justify,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // 📄 Description Text
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.4),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: const Text(
                "Welcome to Swiftoo – Delivering Pure Hydration, Instantly. Swiftoo is your trusted companion for quick, safe, and affordable access to drinking water. Whether you’re at home, at work, or running a business, we ensure your hydration needs are met with just a few taps. From cost-effective RO refills to premium branded 20-litre water cans, Swiftoo brings high-quality drinking water straight to your doorstep.\n\nWe combine eco-friendly practices, reliable service, and a tech-powered platform to make clean water accessible to all. Every order is handled with care to ensure hygiene and customer satisfaction.\n\nNo more lifting heavy cans or worrying about water quality. Just order and enjoy hassle-free hydration — anytime, anywhere.",
                textAlign: TextAlign.justify,
                style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}