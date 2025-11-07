import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import 'customer_details_page.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


class CartPage extends StatefulWidget {
  const CartPage({super.key});
  @override
  State<CartPage> createState() => _CartPageState();
}
class _CartPageState extends State<CartPage> {
  @override
  //void initState() {
    //super.initState();
    //_checkFirstTimeUser();
  //}
  //Future<bool> isFirstTimeUser() async {
    //final prefs = await SharedPreferences.getInstance();
    //return prefs.getBool('hasPaidDeposit') ?? false;
  //}
  //Future<void> setDepositPaid() async {
    //final prefs = await SharedPreferences.getInstance();
    //await prefs.setBool('hasPaidDeposit', true);
  //}
  //void _checkFirstTimeUser() async {
    //final isPaid = await isFirstTimeUser();
    //if (!isPaid) {
      //_showDepositPopup();
    //}
  //}
  //void _showDepositPopup() {
    //showDialog(
      //context: context,
      //barrierDismissible: false,
      //builder: (_) => AlertDialog(
        //shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        //backgroundColor: Colors.deepPurple.shade50,
        //title: const Text(
          //"Security Deposit Required",
          //style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple),
        //),
        //content: const Text(
          //"As a first-time user, a Non-refundable deposit of ₹150 is required to continue shopping.",
          //style: TextStyle(color: Colors.black87),
        //),
        //actions: [
          //TextButton(
            //onPressed: () => Navigator.pop(context),
            //child: const Text("Cancel", style: TextStyle(color: Colors.deepPurple)),
          //),
          //ElevatedButton(
            //onPressed: () {
              //Navigator.pop(context);
              //_proceedToDepositPayment();
            //},
            //style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            //child: const Text("Pay ₹99",style: TextStyle(color: Color.fromARGB(221, 255, 255, 255)),)
          //),
        //],
      //),
    //);
  //}
  //void _proceedToDepositPayment() {
    //Navigator.push(
      //context,
      //MaterialPageRoute(
        //builder: (_) => RazorpayPaymentPage(
          //amount: 99,
          //onSuccess: () async {
            //await setDepositPaid();
            //ScaffoldMessenger.of(context).showSnackBar(
              //const SnackBar(content: Text("Deposit paid successfully!"))
            //);
          //},
        //),
      //),
    //);
  //}
  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    return Scaffold(
      body: cart.cartItems.isEmpty
          ? const Center(
              child: Text(
                '🛒 Your cart is empty!',
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
            )
          : ListView.builder(
              itemCount: cart.cartItems.length,
              itemBuilder: (context, index) {
                final item = cart.cartItems[index];
                final quantity = item['quantity'] as int;

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    color: const Color.fromARGB(255, 252, 249, 223).withOpacity(0.3),
                    border: Border.all(color: const Color.fromARGB(255, 236, 122, 8).withOpacity(0.1)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Builder(
                        builder: (context) {
                          final img = item['image'] ?? '';
                          if (img.startsWith('http')) {
                            return Image.network(
                              img,
                              width: 70,
                              height: 100,
                              fit: BoxFit.fitHeight,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.broken_image),
                            );
                          } else {
                            return Image.asset(
                              item['image']?.isNotEmpty == true
                                  ? 'assets/images/${item['image']}'
                                  : 'assets/images/image.png',
                              width: 70,
                              height: 70,
                              fit: BoxFit.fitWidth,
                            );
                          }
                        },
                      ),
                    ),
                    title: Text(
                      item['name']?.toString() ?? 'Product',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF4A234E)),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "₹${(item['price'] * item['quantity']).toStringAsFixed(2)}",
                          style: const TextStyle(
                            color: Color.fromARGB(255, 2, 173, 19),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          "Including Delivery Charges",
                          style: TextStyle(
                              color: Color.fromARGB(255, 107, 106, 107), fontSize: 12),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => cart.decreaseQuantity(index),
                              icon: const Icon(Icons.remove_circle_outline),
                              iconSize: 16,
                              color: const Color.fromARGB(255, 4, 4, 4),
                            ),
                            Text(
                              quantity.toString(),
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Color.fromARGB(255, 194, 3, 63)),
                            ),
                            IconButton(
                              onPressed: () {
                                final currentQty = item['quantity'] as int;
                                final availableStock = item['stock'] ?? 9999; // fallback to large number if not set

                                if (currentQty >= availableStock) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('❌ Only $availableStock in stock'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                  return;
                                }

                                cart.increaseQuantity(index);
                              },

                              icon: const Icon(Icons.add_circle_outline),
                              iconSize: 16,
                              color: const Color.fromARGB(255, 0, 0, 0),
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () {
                        final id = item['id']?.toString();
                        if (id != null) {
                          print('🗑️ Removing item with id: $id');
                          cart.removeFromCart(id);
                        } else {
                          print('⚠️ Null ID');
                        }
                      },
                    ),
                  ),
                );
              },
            ),

      bottomNavigationBar: cart.cartItems.isNotEmpty
        ? SafeArea( // 👈 Add this wrapper
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 8,
                    color: Colors.black.withOpacity(0.08),
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Total row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "₹${cart.totalPrice.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4A234E),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Checkout button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final cart = Provider.of<CartProvider>(context, listen: false);
                        final cartItems = cart.cartItems;
                        bool allAvailable = true;
                        String errorMessage = '';

                        for (var item in cartItems) {
                          final productId = item['id'];
                          final cartQty = item['quantity'];

                          try {
                            final response = await http.get(
                              Uri.parse("https://swift00-backend.onrender.com/api/products/$productId"),
                            );

                            if (response.statusCode == 200) {
                              final data = jsonDecode(response.body);
                              final currentStock = data['stock'];

                              if (cartQty > currentStock) {
                                allAvailable = false;
                                errorMessage +=
                                    "❌ '${item['name']}' has only $currentStock in stock, but you added $cartQty.\n";
                              }
                            } else {
                              allAvailable = false;
                              errorMessage +=
                                  "❌ Could not verify stock for '${item['name']}'.\n";
                            }
                          } catch (e) {
                            allAvailable = false;
                            errorMessage +=
                                "❌ Error checking stock for '${item['name']}'.\n";
                          }
                        }

                        if (!allAvailable) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(errorMessage.trim())),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CustomerDetailsPage()),
                          );
                        }
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF4528),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Proceed to Checkout',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        : null,
    );
  }
}
