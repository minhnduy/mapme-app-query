import 'package:get/get.dart';
import 'package:map_me/app/modules/shop/controllers/shop_detail_controller.dart';
import 'package:map_me/data/repositories/shop_repository.dart';
import 'package:map_me/data/providers/shop_provider.dart';
import 'package:map_me/data/repositories/conversation_repository.dart';
import 'package:map_me/data/providers/conversation_provider.dart';
import 'package:map_me/data/providers/share_provider.dart';

class ShopDetailBinding extends Bindings {
  @override
  void dependencies() {
    // Shop dependencies
    Get.lazyPut<ShopRepository>(() => ShopRepository());
    Get.lazyPut<ShopProvider>(() => ShopProvider());
    Get.lazyPut<ShareProvider>(() => ShareProvider());

    // Conversation dependencies for chat functionality
    Get.lazyPut<ConversationRepository>(() => ConversationRepository());
    Get.lazyPut<ConversationProvider>(() => ConversationProvider());

    Get.lazyPut<ShopDetailController>(() => ShopDetailController());
  }
}