import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class CartProvider extends ChangeNotifier {
  // Map untuk menyimpan item keranjang. Key: ID Produk, Value: Data CartItem
  final Map<String, CartItem> _items = {};

  // Key yang dipakai di SharedPreferences (seperti "nama laci" di buku catatan)
  static const String _storageKey = 'cart_product_ids';
  static const String _quantityPrefix = 'cart_qty_';

  // Getter untuk mengambil semua item keranjang
  Map<String, CartItem> get items => _items;

  // Menghitung total jumlah barang (quantity) di keranjang
  int get itemCount {
    int count = 0;
    _items.forEach((key, cartItem) {
      count += cartItem.quantity;
    });
    return count;
  }

  // Menghitung total harga semua barang di keranjang
  double get totalPrice {
    double total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.product.price * cartItem.quantity;
    });
    return total;
  }

  // ════════════════════════════════════════════════════════
  // FUNGSI LOAD — Membaca data dari Local Storage saat app dibuka
  // Ini dipanggil sekali saat CartProvider pertama kali dibuat
  // ════════════════════════════════════════════════════════
  Future<void> loadCartFromStorage(List<Product> availableProducts) async {
    final prefs = await SharedPreferences.getInstance();

    // Ambil daftar ID produk yang disimpan
    final savedIds = prefs.getStringList(_storageKey) ?? [];

    for (final id in savedIds) {
      // Cari data produk lengkap berdasarkan ID
      final product = availableProducts.firstWhere(
        (p) => p.id == id,
        orElse: () => Product(id: '', name: '', price: 0),
      );

      if (product.id.isNotEmpty) {
        final qty = prefs.getInt('$_quantityPrefix$id') ?? 1;
        _items[id] = CartItem(product: product, quantity: qty);
      }
    }
    notifyListeners();
  }

  // ════════════════════════════════════════════════════════
  // FUNGSI SAVE — Menulis data ke Local Storage setiap kali ada perubahan
  // ════════════════════════════════════════════════════════
  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();

    // Simpan daftar ID produk di keranjang
    await prefs.setStringList(_storageKey, _items.keys.toList());

    // Simpan quantity masing-masing produk
    _items.forEach((id, cartItem) {
      prefs.setInt('$_quantityPrefix$id', cartItem.quantity);
    });
  }

  // Fungsi: Menambahkan produk ke keranjang
  void addToCart(Product product) {
    if (_items.containsKey(product.id)) {
      // Jika produk sudah ada, tambah quantity-nya
      _items[product.id]!.quantity += 1;
    } else {
      // Jika belum ada, masukkan sebagai item baru
      _items.putIfAbsent(
        product.id,
        () => CartItem(product: product, quantity: 1),
      );
    }
    _saveToStorage(); // Simpan ke local storage
    notifyListeners();
  }

  // Fungsi: Mengurangi produk dari keranjang
  void decrementQuantity(String productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      _items[productId]!.quantity -= 1;
    } else {
      // Jika jumlahnya 1 dan dikurangi, hapus barang dari keranjang
      _items.remove(productId);
    }
    _saveToStorage(); // Simpan ke local storage
    notifyListeners();
  }

  // Fungsi: Membersihkan keranjang saat checkout
  Future<void> clearCart() async {
    _items.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    // Hapus semua data quantity juga
    final allKeys = prefs.getKeys();
    for (final key in allKeys) {
      if (key.startsWith(_quantityPrefix)) {
        await prefs.remove(key);
      }
    }
    notifyListeners();
  }
}