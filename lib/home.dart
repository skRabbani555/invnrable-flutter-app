import 'package:flutter/material.dart';
import 'models/product.dart';
import 'services/api_service.dart';
import 'services/firestore_service.dart';
import 'colors.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // User ID for Firestore (you can replace this with actual user ID from Firebase Auth later)
  static const String userId = 'default_user';
  
  int currentIndex = 0;
  bool isLoading = true;
  String searchQuery = "";
  String errorMessage = "";
  List<Product> products = [];
  Map<int, int> cartItems = {}; // productId -> quantity
  List<Product> favoriteItems = [];

  @override
  void initState() {
    super.initState();
    loadProducts();
    loadCart();
    loadFavorites();
  }

  Future<void> loadProducts() async {
    try {
      final data = await ApiService.fetchProducts();
      setState(() {
        products = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  // Load cart from Firestore
  Future<void> loadCart() async {
    try {
      final cartDoc = await FirestoreService.getDocument(
        collection: 'users',
        documentId: userId,
      );
      
      if (cartDoc != null && cartDoc.containsKey('cart')) {
        final cartData = cartDoc['cart'] as Map<String, dynamic>?;
        if (cartData != null) {
          setState(() {
            cartItems = cartData.map((key, value) => MapEntry(int.parse(key), value as int));
          });
        }
      }
    } catch (e) {
      // Cart loading failed, start with empty cart
      print('Error loading cart: $e');
    }
  }

  // Load favorites from Firestore
  Future<void> loadFavorites() async {
    try {
      final favoritesData = await FirestoreService.queryDocuments(
        collection: 'favorites',
        field: 'userId',
        value: userId,
      );

      setState(() {
        favoriteItems = favoritesData.map((doc) {
          final productData = doc['product'] as Map<String, dynamic>;
          return Product.fromJson(productData);
        }).toList();
      });
    } catch (e) {
      // Favorites loading failed, start with empty favorites
      print('Error loading favorites: $e');
    }
  }

  // Save cart to Firestore
  Future<void> saveCart() async {
    try {
      final cartData = cartItems.map((key, value) => MapEntry(key.toString(), value));
      await FirestoreService.setDocument(
        collection: 'users',
        documentId: userId,
        data: {'cart': cartData},
        merge: true,
      );
    } catch (e) {
      print('Error saving cart: $e');
    }
  }

  // Save favorite to Firestore
  Future<void> saveFavorite(Product product) async {
    try {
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
      print('Error saving favorite: $e');
    }
  }

  // Remove favorite from Firestore
  Future<void> removeFavorite(int productId) async {
    try {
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
      print('Error removing favorite: $e');
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBg,
      appBar: AppBar(
        backgroundColor: primaryColor,
        title: const Text("Invnrable"),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : currentIndex == 0
              ? buildHome()
              : currentIndex == 1
                  ? buildFavorites()
                  : buildCart(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: primaryColor,
        onTap: (index) {
          setState(() => currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.favorite), label: "Favorites"),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart), label: "Cart"),
        ],
      ),
    );
  }

  // ---------------- HOME ----------------
  Widget buildHome() {
    final filteredProducts = products.where((product) {
      return product.title
          .toLowerCase()
          .contains(searchQuery);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // 🔍 SEARCH BAR (RESTORED)
          TextField(
            onChanged: (value) {
              setState(() => searchQuery = value.toLowerCase());
            },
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

          // 🔥 BIG SUMMER SALE (RESTORED)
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

          // 🧠 API GRID (FILTERED)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredProducts.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemBuilder: (context, index) {
              return productCard(filteredProducts[index]);
            },
          ),
      ],
    ),
  );
}


  // ---------------- PRODUCT CARD ----------------
  Widget productCard(Product product) {
    final isFavorite =
        favoriteItems.any((p) => p.id == product.id);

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
                  isFavorite
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: Colors.redAccent,
                ),
                onPressed: () async {
                  if (isFavorite) {
                    setState(() {
                      favoriteItems.removeWhere(
                          (p) => p.id == product.id);
                    });
                    await removeFavorite(product.id);
                  } else {
                    setState(() {
                      favoriteItems.add(product);
                    });
                    await saveFavorite(product);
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
                try {
                  final currentQuantity = cartItems[product.id] ?? 0;
                  setState(() {
                    cartItems[product.id] = currentQuantity + 1;
                  });
                  await saveCart();
                } catch (e) {
                  // Handle error if needed
                  print('Error adding to cart: $e');
                }
              },
              child: const Text("Add to Cart"),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- FAVORITES ----------------
  Widget buildFavorites() {
    if (favoriteItems.isEmpty) {
      return const Center(child: Text("No favorites"));
    }

    return ListView.builder(
      itemCount: favoriteItems.length,
      itemBuilder: (context, index) {
        final p = favoriteItems[index];
        return ListTile(
          leading: Image.network(p.image, width: 40),
          title: Text(p.title),
          subtitle: Text("₹${p.price}"),
        );
      },
    );
  }

  // ---------------- CART ---------------- 
  Widget buildCart() {
    if (cartItems.isEmpty) {
      return const Center(child: Text("Cart is empty"));
    }

    final cartProducts = products.where((p) => cartItems.containsKey(p.id)).toList();
    
    // Calculate total price
    double totalPrice = 0;
    for (var product in cartProducts) {
      final quantity = cartItems[product.id] ?? 0;
      totalPrice += product.price * quantity;
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: cartProducts.length,
            itemBuilder: (context, index) {
              final product = cartProducts[index];
              final quantity = cartItems[product.id] ?? 0;
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  leading: Image.network(product.image, width: 50, height: 50, fit: BoxFit.cover),
                  title: Text(product.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("₹${(product.price * quantity).toStringAsFixed(2)} (₹${product.price} × $quantity)"),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () async {
                              try {
                                if (quantity > 1) {
                                  setState(() {
                                    cartItems[product.id] = quantity - 1;
                                  });
                                } else {
                                  setState(() {
                                    cartItems.remove(product.id);
                                  });
                                }
                                await saveCart();
                              } catch (e) {
                                print('Error updating cart: $e');
                              }
                            },
                          ),
                          Text("Qty: $quantity", style: const TextStyle(fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () async {
                              try {
                                setState(() {
                                  cartItems[product.id] = quantity + 1;
                                });
                                await saveCart();
                              } catch (e) {
                                print('Error updating cart: $e');
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      try {
                        setState(() {
                          cartItems.remove(product.id);
                        });
                        await saveCart();
                      } catch (e) {
                        print('Error removing from cart: $e');
                      }
                    },
                  ),
                ),
              );
            },
          ),
        ),
        // Total price section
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
                "₹${totalPrice.toStringAsFixed(2)}",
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
  }
}
