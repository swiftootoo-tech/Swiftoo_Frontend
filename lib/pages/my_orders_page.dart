import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui'; // for BackdropFilter

class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});
  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  List<dynamic> orders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    print('🔍 Fetching orders for user: ');
    setState(() {
      isLoading = true;
    });
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId');
    final token = prefs.getString('token');
    print(userId);

    if (userId == null || token == null) {
      print('❌ No user data found');
      setState(() {
        isLoading = false;
      });
      return;
    }

    final res = await http.get(
  Uri.parse('https://swift00-backend.onrender.com/api/orders/user/$userId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    print('🕵️‍♂️ GET /orders: ${res.statusCode}');
    print(res.body);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      setState(() {
        orders = data;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Widget _buildOrderImage(dynamic imageField) {
    if (imageField == null) {
      return Image.asset(
        'assets/images/logo.png', // fallback image
        width: 50,
        height: 50,
        fit: BoxFit.cover,
      );
    }
    final String imageStr = imageField.toString();
    if (imageStr.startsWith('http://') || imageStr.startsWith('https://')) {
      return Image.network(
        imageStr,
        width: 50,
        height: 50,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Image.asset(
          'assets/images/logo.png', // fallback image
          width: 50,
          height: 50,
          fit: BoxFit.cover,
        ),
      );
    } else {
      return Image.asset(
        'assets/images/$imageStr',
        width: 50,
        height: 50,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Image.asset(
          'assets/images/logo.png', // fallback image
          width: 50,
          height: 50,
          fit: BoxFit.cover,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromARGB(255, 255, 255, 255),
            Color.fromARGB(255, 255, 255, 255),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
              ? const Center(
                  child: Text(
                    '🛍️ No orders found',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: orders.fold<int>(0, (sum, order) {
                    final cartItems = order['cartItems'] as List;
                    return sum + cartItems.fold<int>(0, (innerSum, item) => innerSum + (item['quantity'] as int));
                  }),
                  itemBuilder: (context, index) {
                    int currentIndex = 0;
                    for (var order in orders) {
                      final cartItems = order['cartItems'] as List;
                      final status = order['status'] ?? 'Pending';
                      final DateTime orderDate = DateTime.tryParse(order['createdAt'] ?? '') ?? DateTime.now();
                      final double total = order['total']?.toDouble() ?? 0.0;

                      for (var item in cartItems) {
                        final quantity = item['quantity'] as int;
                        for (int i = 0; i < quantity; i++) {
                          if (currentIndex == index) {
                            final statusColor = status.toLowerCase() == 'delivered' ? Colors.green : Colors.orange;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color.fromARGB(255, 247, 248, 203).withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: const Color.fromARGB(255, 239, 104, 7).withOpacity(0.2)),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.05),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.all(14),
                                      leading: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: _buildOrderImage(item['image']),
                                      ),
                                      title: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item['name'],
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 16,
                                                color: Color(0xFF4A234E),
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: statusColor.withOpacity(0.15),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              status,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: statusColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(height: 4),
                                          Text(
                                            '₹${item['price']}',
                                            style: const TextStyle(
                                              color: Color.fromARGB(255, 12, 166, 4),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Order Date: ${orderDate.day}/${orderDate.month}/${orderDate.year} ${orderDate.hour}:${orderDate.minute.toString().padLeft(2, '0')}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.black54,
                                            ),
                                          ),
                                          Text(
                                            'Total Amount: ₹${item['price']}',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }
                          currentIndex++;
                        }
                      }
                    }
                    return const SizedBox.shrink(); // fallback, should never reach here
                  },
                )
    );
  }
}

