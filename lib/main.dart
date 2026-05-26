import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cart_provider.dart';
import 'product_list_screen.dart';

// ★ main() harus async karena kita butuh await untuk SharedPreferences
void main() async {
  // Wajib dipanggil sebelum menggunakan plugin apapun di main()
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    // 1. Mendaftarkan CartProvider di root aplikasi
    ChangeNotifierProvider(
      create: (context) => CartProvider(),
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  @override
  void initState() {
    super.initState();
    // ★ Load data keranjang dari local storage saat aplikasi pertama dibuka
    Future.microtask(() {
      context.read<CartProvider>().loadCartFromStorage(
        ProductListScreen.products,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mini E-Commerce',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      // 2. Menjadikan ProductListScreen sebagai halaman utama
      home: const ProductListScreen(),
    );
  }
}