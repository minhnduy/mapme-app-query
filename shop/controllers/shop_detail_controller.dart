// shop_detail_controller.dart - Enhanced version
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:map_me/data/models/share.dart';
import 'package:map_me/data/models/shop_model/shop.dart';
import 'package:map_me/data/models/shop_model/product.dart';
import 'package:map_me/data/providers/shop_provider.dart';
import 'package:map_me/common_widgets/CustomSnackbar.dart';
import 'package:map_me/data/providers/share_provider.dart';
import 'package:map_me/data/providers/conversation_provider.dart';
import 'package:map_me/services/cart_service.dart';
import 'package:map_me/services/location_service.dart';
import 'package:map_me/app/routes/app_pages.dart';

class ShopDetailController extends GetxController {
  // Services
  final ShopProvider _shopProvider = Get.find<ShopProvider>();
  final ShareProvider _shareProvider = Get.find<ShareProvider>();
  final ConversationProvider _conversationProvider = Get.find<ConversationProvider>();
  final LocationService _locationService = Get.find<LocationService>();

  // Observable variables
  final Rx<Shop?> shop = Rx<Shop?>(null);
  final RxList<ShopProduct> allProducts = <ShopProduct>[].obs;
  final RxList<ShopProductCategory> categories = <ShopProductCategory>[].obs;
  final RxMap<int, List<ShopProduct>> productsByCategory = <int, List<ShopProduct>>{}.obs;
  final RxMap<int, bool> categoryExpansionState = <int, bool>{}.obs;
  final RxString selectedCategory = ''.obs;
  final RxBool isLoading = false.obs;

  //price range
  final Rx<ShopProductPriceRange?> priceRange = Rx<ShopProductPriceRange?>(null);

  // Show/hide info panel
  final RxBool isShowingInfoPanel = false.obs;

  // Distance calculation
  final RxDouble distanceToShop = 0.0.obs;

  @override
  void onInit() {
    super.onInit();

    final arguments = Get.arguments;

    if (arguments is Shop) {
      shop.value = arguments;
      // Fetch data when shop is available
      _fetchData();
    }
  }

  void toggleDisplayMode() {
    isShowingInfoPanel.value = !isShowingInfoPanel.value;
  }

  Future<void> _fetchData() async {
    if (shop.value == null) return;
    isLoading.value = true;
    try {
      await getProductCategoriesForShop();
      await getProductPriceRangeForShop();
      await calculateDistanceToShop();
      await Future.wait(
          categories.map((category) => getProductsForShopByCategory(category.id!)));
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load shop details: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  //get all product by shop id from API _shopProvider.getProductsForShop
  Future<void> getProductsForShop() async {
    if (shop.value == null) return;
    try {
      final products =
      await _shopProvider.getProductsForShop(shopId: shop.value!.locationId);
      allProducts.assignAll(products);
    } catch (e) {
      throw Exception(
          'ShopDetailController: Failed to get products for shop - $e');
    }
  }

  //get all product category from API _shopProvider.getProductCategoriesForShop
  Future<void> getProductCategoriesForShop() async {
    if (shop.value == null) return;
    try {
      final categoryList = await _shopProvider.getProductCategoriesForShop(
          shopId: shop.value!.locationId);
      categories.assignAll(categoryList.data ?? []);
      // Initialize expansion state
      for (var category in categories) {
        categoryExpansionState[category.id!] = false;
      }
    } catch (e) {
      throw Exception(
          'ShopDetailController: Failed to get product categories for shop - $e');
    }
  }

  //get all product by category id from API _shopProvider.getProductsForShopByCategory
  Future<void> getProductsForShopByCategory(int categoryId) async {
    if (shop.value == null) return;
    try {
      final products = await _shopProvider.getProductsForShopByCategory(
        shopId: shop.value!.locationId,
        categoryId: categoryId,
      );
      productsByCategory[categoryId] = products;
    } catch (e) {
      throw Exception(
          'ShopDetailController: Failed to get products for shop by category - $e');
    }
  }

  //Get rating statistics for a specific shop (average, total, distribution).
  Future<ShopRatingStatistics?> getShopRatingStatistics() async {
    if (shop.value == null) return null;
    try {
      final stats = await _shopProvider.getShopRatingStatistics(
          shopId: shop.value!.locationId);
      return stats;
    } catch (e) {
      throw Exception(
          'ShopDetailController: Failed to get shop rating statistics - $e');
    }
  }  
  //add product to cart
  Future<void> addProductToCart(ShopProduct product) async {
    if (shop.value == null) return;

    try {
      // Get product image
      final productImages = await getProductImages(product.id!);
      final productImage = productImages.isNotEmpty ? productImages.first.media_url : null;

      // Add to cart using CartService
      final success = await CartService.to.addProductToCart(
        productId: product.id!,
        productName: product.name ?? '',
        price: product.price ?? 0.0,
        shopId: shop.value!.locationId,
        shopName: shop.value!.location.name,
        productImage: productImage,
        description: product.description,
        quantity: 1,
      );

      if (success) {
        CustomSnackbar.showSuccess(
          title: 'Đã thêm vào giỏ hàng',
          message: '${product.name} đã được thêm vào giỏ hàng của bạn.',
        );
      } else {
        CustomSnackbar.showError(
          title: 'Lỗi',
          message: 'Không thể thêm sản phẩm vào giỏ hàng.',
        );
      }
    } catch (e) {
      CustomSnackbar.showError(
        title: 'Lỗi',
        message: 'Đã xảy ra lỗi khi thêm vào giỏ hàng: $e',
      );
    }
  }

  /// Show product detail dialog
  void showProductDetail(ShopProduct product) {
    Get.dialog(
      AlertDialog(
        title: Text(product.name ?? 'Chi tiết món ăn'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.description ?? 'Không có mô tả',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Giá: ${(product.price ?? 0.0).toStringAsFixed(0)} VNĐ',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                Text(
                  'Còn lại: ${product.stockQuantity ?? 0}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Đóng'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              await addProductToCart(product);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B6B),
              foregroundColor: Colors.white,
            ),
            child: const Text('Thêm vào giỏ'),
          ),
        ],
      ),
    );
  }

  /// get product price range for a specific shop
  Future<void> getProductPriceRangeForShop() async {
    if (shop.value == null) return;
    try {
      final priceRange = await _shopProvider.getProductPriceRangeForShop(
          shopId: shop.value!.locationId);
      // Handle price range as needed
      print('priceRange: ${priceRange.maxPrice} - ${priceRange.minPrice}');
      this.priceRange.value = priceRange;
    } catch (e) {
      this.priceRange.value = null;
    }
  }
  
  Future<List<MediaModel>> getProductImages(int productId) async {
    try {
      return await _shareProvider.getMedias(productId, 'product');
    } catch (e) {
      print('Error getting product images : $e');
      return [];
    }
  }

  /// Calculate distance from current location to shop
  Future<void> calculateDistanceToShop() async {
    if (shop.value?.location == null) return;

    try {
      distanceToShop.value = await _locationService.calculateDistanceToLocation(
        targetLatitude: shop.value!.location!.latitude ?? 0,
        targetLongitude: shop.value!.location!.longitude ?? 0,
      );
      print('Distance calculated: ${distanceToShop.value.toStringAsFixed(1)} km');
    } catch (e) {
      print('Error calculating distance: $e');
      distanceToShop.value = 0.0;
    }
  }

  /// Get formatted distance string
  String getFormattedDistance() {
    return _locationService.formatDistance(distanceToShop.value);
  }

  /// go to conversations with shop owner
  Future<void> goToConverstations() async {
    if (shop.value?.owner?.id == null) {
      CustomSnackbar.showError(
        title: 'Lỗi',
        message: 'Không thể tìm thấy thông tin chủ shop để nhắn tin.',
      );
      return;
    }

    try {
      // Show loading indicator
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // Get or create conversation with shop owner
      final conversation = await _conversationProvider.getOrCreateConversation(
        shop.value!.owner!.id,
      );

      // Close loading dialog
      Get.back();

      // Navigate to conversation screen
      Get.toNamed(
        Routes.CONVERSATION,
        arguments: conversation,
      );
    } catch (e) {
      // Close loading dialog if it's still open
      if (Get.isDialogOpen == true) {
        Get.back();
      }

      CustomSnackbar.showError(
        title: 'Lỗi',
        message: 'Không thể tạo cuộc trò chuyện: $e',
      );
      print('Error creating conversation: $e');
    }
  }
  
  @override
  void onClose() {
    super.onClose();
  }
}