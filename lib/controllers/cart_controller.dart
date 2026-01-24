import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';
import 'product_controller.dart';

class CartController extends GetxController {
  static const String userId = 'default_user';

  final RxMap<int, int> cartItems = <int, int>{}.obs;
  final RxBool isSaving = false.obs;

  late final ProductController _productController;

  @override
  void onInit() {
    super.onInit();
    _productController = Get.find<ProductController>();
    loadCart();
  }

  double get totalPrice {
    double total = 0;
    for (final entry in cartItems.entries) {
      final product = _findProduct(entry.key);
      if (product != null) {
        total += product.price * entry.value;
      }
    }
    return total;
  }

  Product? _findProduct(int id) {
    for (final product in _productController.products) {
      if (product.id == id) return product;
    }
    return null;
  }

  Future<void> loadCart() async {
    try {
      final cartDoc = await FirestoreService.getDocument(
        collection: 'users',
        documentId: userId,
      );

      if (cartDoc != null && cartDoc.containsKey('cart')) {
        final cartData = cartDoc['cart'] as Map<String, dynamic>?;
        if (cartData != null) {
          cartItems.assignAll(
            cartData.map((key, value) => MapEntry(int.parse(key), value as int)),
          );
        }
      }
    } catch (e) {
      debugPrint('Error loading cart: $e');
    }
  }

  Future<void> addToCart(Product product) async {
    final currentQuantity = cartItems[product.id] ?? 0;
    cartItems[product.id] = currentQuantity + 1;
    await _persistCart();
  }

  Future<void> decrement(Product product) async {
    final currentQuantity = cartItems[product.id] ?? 0;
    if (currentQuantity <= 1) {
      cartItems.remove(product.id);
    } else {
      cartItems[product.id] = currentQuantity - 1;
    }
    await _persistCart();
  }

  Future<void> remove(Product product) async {
    cartItems.remove(product.id);
    await _persistCart();
  }

  Future<void> clearCart() async {
    cartItems.clear();
    await _persistCart();
  }

  Future<void> _persistCart() async {
    try {
      isSaving.value = true;
      final cartData = cartItems.map((key, value) => MapEntry(key.toString(), value));
      await FirestoreService.setDocument(
        collection: 'users',
        documentId: userId,
        data: {'cart': cartData},
        merge: true,
      );
    } catch (e) {
      debugPrint('Error saving cart: $e');
    } finally {
      isSaving.value = false;
    }
  }
}