import 'package:get/get.dart';
import '../controllers/cart_controller.dart';
import '../controllers/favorites_controller.dart';
import '../controllers/product_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ProductController>(ProductController(), permanent: true);
    Get.put<CartController>(CartController(), permanent: true);
    Get.put<FavoritesController>(FavoritesController(), permanent: true);
  }
}
