import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/user_provider.dart';

import 'pages/login_page.dart';
import 'pages/cart_page.dart';
import 'pages/home_page.dart';
import 'pages/product_detail.dart';
import 'pages/product_page.dart';
import 'pages/splash_screen.dart';
import 'models/product.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

/// ─────────────────────────────────────────────
/// 🎨 Brand Palette (matches admin dashboard)
/// ─────────────────────────────────────────────
const Color kPrimary   = Color(0xFF4A234E);   // Deep purple
const Color kSecondary = Color(0xFFFF4528);   // Orange‑red accent
const Color kBgCream   = Color(0xFFF9F6FC);   // Cream‑lavender background
const Color kGlass     = Color(0x66FFFFFF);   // 40% white for glass cards

ThemeData swiftooTheme() {
  final base = ThemeData.light();

  return base.copyWith(
    scaffoldBackgroundColor: kBgCream,
    colorScheme: ColorScheme.fromSeed(
      seedColor : kPrimary,
      primary   : kPrimary,
      secondary : kSecondary,
      background: kBgCream,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: kPrimary,
      elevation: 0,
      centerTitle: false,
      titleSpacing: 16,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor    : kGlass,
      selectedItemColor  : kPrimary,
      unselectedItemColor: Colors.grey,
      elevation          : 8,
      type               : BottomNavigationBarType.fixed,
    ),
    cardTheme: const CardTheme(
      color      : kGlass,
      elevation  : 4,
      shadowColor: Colors.black12,
      shape      : RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
      margin     : EdgeInsets.all(12),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 6,
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
    iconTheme: const IconThemeData(color: kPrimary),
    textTheme: base.textTheme.apply(
      bodyColor   : Colors.black87,
      displayColor: kPrimary,
    ),
  );
}

/// ─────────────────────────────────────────────
/// 🚀 App Root
/// ─────────────────────────────────────────────
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title : 'SWIFTOO',
        theme : swiftooTheme(),
        home  : const SplashScreen(),
        routes: {
          '/cart'    : (_) => const CartPage(),
          '/home'    : (_) => const HomePage(),
          '/products': (_) => const ProductPage(),
          '/login'   : (_) => const LoginPage(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/product_detail') {
            final product = settings.arguments as Product;
            return MaterialPageRoute(
              builder: (_) => ProductDetailPage(productId: product.id),
            );
          }
          return null;
        },
      ),
    );
  }
}
