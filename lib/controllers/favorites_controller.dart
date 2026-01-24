import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';

class FavoritesController extends GetxController {
  static const String userId = 'default_user';

  final RxList<Product> favorites = <Product>[].obs;
  final RxBool isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
  }

  bool isFavorite(int productId) =>
      favorites.any((product) => product.id == productId);

  Future<void> loadFavorites() async {
    try {
      final favoritesData = await FirestoreService.queryDocuments(
        collection: 'favorites',
        field: 'userId',
        value: userId,
      );

      favorites.assignAll(favoritesData.map((doc) {
        final productData = doc['product'] as Map<String, dynamic>;
        return Product.fromJson(productData);
      }));
    } catch (e) {
      debugPrint('Error loading favorites: $e');
    }
  }

  Future<void> addFavorite(Product product) async {
    favorites.add(product);
    await _persistFavorite(product);
  }

  Future<void> removeFavorite(int productId) async {
    favorites.removeWhere((p) => p.id == productId);
    await _deleteFavorite(productId);
  }

  Future<void> _persistFavorite(Product product) async {
    try {
      isSaving.value = true;
      await FirestoreService.addDocument(
        collection: 'favorites',
        data: {
          'userId': userId,
          'productId': product.id,
          'product': product.toJson(),
          'createdAt': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      debugPrint('Error saving favorite: $e');
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> _deleteFavorite(int productId) async {
    try {
      isSaving.value = true;
      final favoritesData = await FirestoreService.queryDocuments(
        collection: 'favorites',
        field: 'productId',
        value: productId,
      );

      for (var doc in favoritesData) {
        if (doc['userId'] == userId) {
          await FirestoreService.deleteDocument(
            collection: 'favorites',
            documentId: doc['id'] as String,
          );
        }
      }
    } catch (e) {
      debugPrint('Error removing favorite: $e');
    } finally {
      isSaving.value = false;
    }
  }
}
