import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static const String _url =
      'https://fakestoreapi.com/products';

    static Future<void> addToCart(Product product) async {
    final response = await http.post(
      Uri.parse('https://fakestoreapi.com/carts'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'productId': product.id,
        'quantity': 1,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Failed to add to cart");
    }
  }
    static Future<void> removeFromCart(int productId) async {
    final response = await http.delete(
      Uri.parse('https://fakestoreapi.com/carts/$productId'),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to remove item");
    }
  }
  static Future<void> updateCartItem(
    int productId, int quantity) async {
  final response = await http.put(
    Uri.parse('https://fakestoreapi.com/carts/$productId'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'quantity': quantity}),
  );

  if (response.statusCode != 200) {
    throw Exception("Failed to update cart");
  }
}

  static Future<List<Product>> fetchProducts() async {
    final response = await http.get(Uri.parse(_url));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Product.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load products");
    }
  }
}
