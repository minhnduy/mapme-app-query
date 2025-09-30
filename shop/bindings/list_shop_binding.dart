// lib/app/modules/shop/bindings/list_shop_binding.dart
import 'package:get/get.dart';
import '../controllers/list_shop_controller.dart';

class ListShopBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ListShopController>(() => ListShopController());
  }
}