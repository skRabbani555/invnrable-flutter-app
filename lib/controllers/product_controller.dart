import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductController extends GetxController {
  final RxList<Product> products = <Product>[].obs;
  final RxBool isLoading = true.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      isLoading.value = true;
      error.value = '';
      final data = await ApiService.fetchProducts();
      products.assignAll(data);
    } catch (e) {
      error.value = e.toString();
      debugPrint('Error loading products: $e');
    } finally {
      isLoading.value = false;
    }
  }

  List<Product> filtered(String query) {
    final q = query.toLowerCase();
    return products
        .where((product) => product.title.toLowerCase().contains(q))
        .toList();
  }
}
