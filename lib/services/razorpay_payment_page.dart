import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/cart_provider.dart';

class RazorpayPaymentPage extends StatefulWidget {
  final Map<String, String>? customerData;
  final double amount;
  final VoidCallback? onSuccess;

  const RazorpayPaymentPage({
    super.key,
    this.customerData,
    required this.amount,
    this.onSuccess,
  });

  @override
  State<RazorpayPaymentPage> createState() => _RazorpayPaymentPageState();
}

class _RazorpayPaymentPageState extends State<RazorpayPaymentPage> {
  late Razorpay _razorpay;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  void _startPayment() {
    final amountInPaise = (widget.amount * 100).toInt();

    var options = {
      'key': 'rzp_live_RbJdJhoQMI7L3W',
      'amount': amountInPaise,
      'name': widget.customerData?["name"] ?? "User",
      'description': 'Product Purchase',
      'prefill': {
        'contact': widget.customerData?["phone"] ?? "",
        'email': widget.customerData?["email"] ?? "",
      },
      'theme': {
        'color': '#FF4528',
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  void _handleSuccess(PaymentSuccessResponse response) async {
    final cart = Provider.of<CartProvider>(context, listen: false);

    print(response.paymentId);

    // 🔐 Get userId and token (from SharedPreferences or UserProvider)
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId');
    final token = prefs.getString('token');

    if (userId != null && token != null) {
      final Map<String, dynamic> customerData = widget.customerData ?? {};
      await saveOrderToBackend(
        cart.cartItems,
        userId,
        token,
        response.paymentId!,
        {
          'name': customerData['name'] ?? '',
          'email': customerData['email'] ?? '',
          'phone': customerData['phone'] ?? '',
          'address': customerData['address'] ?? '',
          'gpsLocation': customerData['gpsLocation'] ?? '',
        },
        customerData['dispatchDate'] ?? '',
        customerData['dispatchTime'] ?? '',
        customerData['paymentMethod'] ?? 'Online Payment',
        widget.amount,
      );
    }

    cart.clearCart(context);

    if (widget.onSuccess != null) {
      widget.onSuccess!();
    }

    // ✅ Show success dialog
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.deepPurple.shade50,
        title: const Text(
          "Payment Success",
          style:
              TextStyle(fontWeight: FontWeight.bold, color: Color.fromRGBO(255, 69, 40, 1)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, size: 60, color: Colors.green),
            const SizedBox(height: 10),
            Text("Payment ID: ${response.paymentId}",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black87)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
            child: const Text("OK", style: TextStyle(color: Color(0xFFFF4528))),
          ),
        ],
      ),
    );
  }

  Future<void> saveOrderToBackend(
  List cartItems,
  String userId,
  String token,
  String paymentId,
  Map<String, dynamic> customerDetails,
  String dispatchDate,
  String dispatchTime,
  String paymentMethod,
  double totalAmount
) async {
  final url = Uri.parse('https://swift00-backend.onrender.com/api/orders/create');

  try {
    int orderCount = 0;

    for (var item in cartItems) {
      // Extract actual product price safely as double
      final double itemPrice = item['price'] is int
          ? (item['price'] as int).toDouble()
          : item['price'] as double;

      for (int i = 0; i < item['quantity']; i++) {
        final orderBody = {
          'userId': userId,
          'cartItems': [
            {
              'productId': item['id'],
              'name': item['name'],
              'price': itemPrice,
              'quantity': 1,
              'image': item['image'] ?? item['imageUrl'],
            }
          ],
          'customerDetails': customerDetails,
          'dispatchDate': dispatchDate,
          'dispatchTime': dispatchTime,
          'paymentMethod': paymentMethod,
          'paymentStatus': 'Completed',
          'totalAmount': itemPrice, // Correct price
          'paymentId': '$paymentId-$orderCount',
        };

        final res = await http.post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(orderBody),
        );

        if (res.statusCode == 200 || res.statusCode == 201) {
          debugPrint('✅ Order $orderCount submitted successfully.');
        } else {
          debugPrint('❌ Failed to submit order $orderCount: ${res.statusCode} - ${res.body}');
        }

        orderCount++;
      }
    }
  } catch (e) {
    debugPrint('❌ Exception while saving orders: $e');
  }
}



  void _handleError(PaymentFailureResponse response) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
        title: const Text("Payment Failed",
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Colors.redAccent)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cancel, size: 60, color: Colors.redAccent),
            const SizedBox(height: 10),
            Text("Reason: ${response.message}",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black87)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK", style: TextStyle(color: Color(0xFFFF4528))),
          ),
        ],
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("External Wallet: ${response.walletName}")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Online Payment"),
        backgroundColor: const Color(0xFFFF4528),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "You're paying",
              style: TextStyle(fontSize: 18, color: Colors.black87),
            ),
            Text(
              "₹${widget.amount.toStringAsFixed(2)}",
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              icon: const Icon(Icons.payment),
              onPressed: _startPayment,
              label: const Text("Pay Now"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF4528),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
