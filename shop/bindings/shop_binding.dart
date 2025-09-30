// lib/app/modules/shop/bindings/shop_binding.dart
import 'package:get/get.dart';
import '../controllers/shop_controller.dart';
import 'package:map_me/data/repositories/shop_repository.dart';
import 'package:map_me/data/providers/shop_provider.dart';
import 'package:map_me/data/repositories/conversation_repository.dart';
import 'package:map_me/data/providers/conversation_provider.dart';

class ShopBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ShopRepository>(() => ShopRepository());
    Get.lazyPut<ShopProvider>(() => ShopProvider());

    // Conversation dependencies for chat functionality
    Get.lazyPut<ConversationRepository>(() => ConversationRepository());
    Get.lazyPut<ConversationProvider>(() => ConversationProvider());

    Get.lazyPut<ShopController>(() => ShopController());
  }
}