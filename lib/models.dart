// Model untuk mendefinisikan struktur data Produk
class Product {
  final String id;
  final String name;
  final double price;

  Product({required this.id, required this.name, required this.price});
}

// Model untuk mendefinisikan barang yang ada di dalam keranjang
class CartItem {
  final Product product;
  int quantity; // Tidak final karena jumlahnya bisa ditambah/dikurangi

  CartItem({required this.product, this.quantity = 1});
}