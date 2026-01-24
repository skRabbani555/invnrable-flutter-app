import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'colors.dart';
import 'controllers/cart_controller.dart';
import 'controllers/favorites_controller.dart';
import 'controllers/product_controller.dart';
import 'models/product.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final RxInt currentIndex = 0.obs;
  final RxString searchQuery = ''.obs;

  final ProductController productController = Get.find<ProductController>();
  final CartController cartController = Get.find<CartController>();
  final FavoritesController favoritesController = Get.find<FavoritesController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBg,
      appBar: AppBar(
        backgroundColor: primaryColor,
        title: const Text("Invnrable"),
      ),
      body: Obx(() {
        if (productController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (productController.error.isNotEmpty) {
          return Center(child: Text(productController.error.value));
        }

        if (currentIndex.value == 0) {
          return _buildHome();
        } else if (currentIndex.value == 1) {
          return _buildFavorites();
        } else {
          return _buildCart();
        }
      }),
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          currentIndex: currentIndex.value,
          selectedItemColor: primaryColor,
          onTap: (index) => currentIndex.value = index,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.favorite), label: "Favorites"),
            BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: "Cart"),
          ],
        ),
      ),
    );
  }

  Widget _buildHome() {
    return Obx(() {
      final filteredProducts = productController.filtered(searchQuery.value);

      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              onChanged: (value) => searchQuery.value = value,
              decoration: InputDecoration(
                hintText: "Search products...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              height: 140,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: const [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Big Summer Sale",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: deepBrown,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          "Up to 40% OFF",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.local_offer, size: 60, color: primaryColor),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              "Featured Products",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: deepBrown,
              ),
            ),
            const SizedBox(height: 15),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredProducts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              itemBuilder: (context, index) {
                return _productCard(filteredProducts[index]);
              },
            ),
          ],
        ),
      );
    });
  }

  Widget _productCard(Product product) {
    return Obx(() {
      final isFavorite = favoritesController.isFavorite(product.id);

      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: Image.network(
                  product.image,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: deepBrown,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("₹${product.price}"),
                IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: Colors.redAccent,
                  ),
                  onPressed: () async {
                    if (isFavorite) {
                      await favoritesController.removeFavorite(product.id);
                    } else {
                      await favoritesController.addFavorite(product);
                    }
                  },
                ),
              ],
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                ),
                onPressed: () async {
                  await cartController.addToCart(product);
                  Get.showSnackbar(
                    const GetSnackBar(
                      title: 'Cart',
                      message: 'Added to cart',
                      snackPosition: SnackPosition.BOTTOM,
                      margin: EdgeInsets.all(12),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                child: const Text("Add to Cart"),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildFavorites() {
    return Obx(() {
      if (favoritesController.favorites.isEmpty) {
        return const Center(child: Text("No favorites"));
      }

      return ListView.builder(
        itemCount: favoritesController.favorites.length,
        itemBuilder: (context, index) {
          final product = favoritesController.favorites[index];
          return ListTile(
            leading: Image.network(product.image, width: 40),
            title: Text(product.title),
            subtitle: Text("₹${product.price}"),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                await favoritesController.removeFavorite(product.id);
              },
            ),
          );
        },
      );
    });
  }

  Widget _buildCart() {
    return Obx(() {
      if (cartController.cartItems.isEmpty) {
        return const Center(child: Text("Cart is empty"));
      }

      final cartProducts = productController.products
          .where((p) => cartController.cartItems.containsKey(p.id))
          .toList();

      return Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: cartProducts.length,
              itemBuilder: (context, index) {
                final product = cartProducts[index];
                final quantity = cartController.cartItems[product.id] ?? 0;
                final totalForItem = product.price * quantity;

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    leading: Image.network(
                      product.image,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                    title: Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("₹${totalForItem.toStringAsFixed(2)} (₹${product.price} × $quantity)"),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () async {
                                await cartController.decrement(product);
                              },
                            ),
                            Text("Qty: $quantity", style: const TextStyle(fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () async {
                                await cartController.addToCart(product);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        await cartController.remove(product);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Total Price :",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: deepBrown,
                  ),
                ),
                Text(
                  "₹${cartController.totalPrice.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}
