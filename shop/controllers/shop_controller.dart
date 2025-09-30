// lib/app/modules/shop/controllers/shop_controller.dart
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:map_me/data/models/share.dart';
import 'package:map_me/services/location_service.dart';
import 'package:map_me/data/providers/shop_provider.dart';
import 'package:map_me/data/providers/share_provider.dart';
import 'package:map_me/data/models/shop_model/shop.dart';

import '../../../../common_widgets/CustomSnackbar.dart';
import '../../../routes/app_pages.dart';

class ShopController extends GetxController {
  //#region variables
  // Services
  final LocationService locationService = Get.find<LocationService>();
  final ShopProvider shopProvider = Get.find<ShopProvider>();
  final ShareProvider shareProvider = Get.find<ShareProvider>();

  final Rx<String> currentLocationText = 'Đang tìm vị trí...'.obs;

  
  // Shop categories
  final RxList<ShopCategory> shopCategories = <ShopCategory>[].obs;
  final RxBool isLoadingCategories = false.obs;
  static const int maxDisplayedCategories = 7;
  
  // Observable variables
  final RxString selectedCategory = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxList<int> favoriteRestaurants = <int>[].obs;

  // Flag to track if we need to clear search on next view
  bool _shouldClearOnNextView = false;

  // Shops data
  final RxList<Shop> currentShops = <Shop>[].obs;
  final RxBool isLoadingShops = false.obs;

  //#endregion

  //#region constructor & dispose
  @override
  void onInit() {
    super.onInit();
    _initializeLocation();
    _loadShopCategories();
  }

  @override
  void onReady() {
    super.onReady();
    // Clear search when shop screen is ready (after returning from other screens)
    if (searchQuery.value.isNotEmpty) {
      searchQuery.value = '';
      selectedCategory.value = '';
      currentShops.clear();
    }
  }

  
  void _initializeLocation() {
    try {
      _updateLocationText();
    } catch (e) {
      currentLocationText.value = 'Lỗi khởi tạo vị trí: ${e.toString()}';
    }
  }

  @override
  void onClose() {
    super.onClose();
  }

  //#endregion

  //#region methods
  
  void selectCategory(String category) {
    selectedCategory.value = category;
    _loadShopsByCategory();
  }

  void updateSearchQuery(String query) {
    if (query.isNotEmpty) {
      // Set flag to clear search when returning
      _shouldClearOnNextView = true;
      // Navigate to list shop screen with search query as argument
      Get.toNamed(Routes.LIST_SHOP, arguments: {'searchQuery': query});
    }
  }

  void checkAndClearSearchOnView() {
    if (_shouldClearOnNextView) {
      searchQuery.value = '';
      selectedCategory.value = '';
      currentShops.clear();
      _shouldClearOnNextView = false;
    }
  }

  void clearStatesWhenBackToShop() {
    // Clear search text and selected category
    searchQuery.value = '';
    selectedCategory.value = '';
    // Clear current shops list
    currentShops.clear();
  }
  
  Future<void> _loadShopsByCategory() async {
    try {
      isLoadingShops.value = true;

      // Xác định categoryNames dựa trên selectedCategory
      List<String>? categoryNames;
      if (selectedCategory.value != 'Gần bạn' && selectedCategory.value.isNotEmpty) {
        categoryNames = [selectedCategory.value];
      }

      if (selectedCategory.value == 'Gần bạn') {
        final addressResult = await locationService.getCurrentAddress();
        if (addressResult['success'] == true && addressResult['position'] != null) {
          final position = addressResult['position'];
          final shopList = await getShopsNearby(
            latitude: position['latitude'],
            longitude: position['longitude'],
            radiusKm: 10.0,
            searchString: searchQuery.value.isNotEmpty ? searchQuery.value : null,
            categoryNames: categoryNames,
            limit: 50,
          );
          currentShops.assignAll(shopList.data ?? []);
        } else {
          final shopList = await searchShops(
            searchString: searchQuery.value.isNotEmpty ? searchQuery.value : null,
            categoryNames: categoryNames,
            limit: 50,
          );
          currentShops.assignAll(shopList.data ?? []);
        }
      } else {
        final shopList = await searchShops(
          searchString: searchQuery.value.isNotEmpty ? searchQuery.value : null,
          categoryNames: categoryNames,
          limit: 50,
        );
        currentShops.assignAll(shopList.data ?? []);
      }

    } catch (e) {
      Get.snackbar(
        'Lỗi',
        'Không thể tải danh sách cửa hàng: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingShops.value = false;
    }
  }

  void toggleFavorite(int locationId) {
    if (favoriteRestaurants.contains(locationId)) {
      favoriteRestaurants.remove(locationId);
    } else {
      favoriteRestaurants.add(locationId);
    }
  }

  bool isFavorite(int locationId) {
    return favoriteRestaurants.contains(locationId);
  }

  /// Calculate distance from current location to shop
  Future<double> calculateDistanceToShop(Shop shop) async {
    try {
      if (shop.location?.latitude == null || shop.location?.longitude == null) {
        return 0.0;
      }

      return await locationService.calculateDistanceToLocation(
        targetLatitude: shop.location!.latitude!,
        targetLongitude: shop.location!.longitude!,
      );
    } catch (e) {
      print('Error calculating distance: $e');
      return 0.0;
    }
  }

  /// Get formatted distance string for a shop
  Future<String> getFormattedDistanceForShop(Shop shop) async {
    double distance = await calculateDistanceToShop(shop);
    return locationService.formatDistance(distance);
  }

  void onShopTap(Shop shop) {
    print('shop: ${shop.locationId}');
    Get.toNamed(Routes.SHOP_DETAIL, arguments: shop);
  }
  
  //Get rating statistics for a specific shop (average, total, distribution).
  Future<ShopRatingStatistics?> getShopRatingStatistics(Shop shop) async {
    try {
      final stats = await shopProvider.getShopRatingStatistics(
          shopId: shop.locationId);
      return stats;
    } catch (e) {
      throw Exception(
          'ShopDetailController: Failed to get shop rating statistics - $e');
    }
  }  

  void onCategoryTap(String category) {
    // TODO: Navigate to category page or filter
    selectCategory(category);
  }

  List<Shop> get filteredShops {
    return currentShops.toList();
  }

  Future<void> refreshShops() async {
    await _loadShopsByCategory();
  }

  Future<void> _updateLocationText() async {
    try {
      final addressResult = await locationService.getCurrentAddress();

      if (addressResult['success'] == true) {
        final addressData = addressResult['address'];
        if (addressData != null) {
          currentLocationText.value = addressData['short'] ?? 'Vị trí không xác định';
        } else {
          currentLocationText.value = 'Vị trí không xác định';
        }
      } else {
        final error = addressResult['error'];
        currentLocationText.value = error ?? 'Lỗi tải địa chỉ';
      }
    } catch (e) {
      currentLocationText.value = 'Lỗi tải địa chỉ: ${e.toString()}';
    }
  }
  
  Future<void> _loadShopCategories() async {
    try {
      isLoadingCategories.value = true;
      final categories = await shopProvider.getAllShopCategories();
      shopCategories.assignAll(categories);
    } catch (e) {
      Get.snackbar(
        'Lỗi',
        'Không thể tải danh mục cửa hàng: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingCategories.value = false;
    }
  }

  Future<void> refreshShopCategories() async {
    await _loadShopCategories();
  }

  Future<String?> getCategoryImageUrl(int? mediasId) async {
    if (mediasId == null) return null;
    
    try {
      final medias = await shareProvider.getMedias(mediasId, 'shop_category');
      if (medias.isNotEmpty) {
        return medias.first.media_url;
      }
    } catch (e) {
    }
    return null;
  }

  //get list shop nearby
  Future<ShopList> getShopsNearby({
    required double latitude,
    required double longitude,
    double radiusKm = 10.0,
    String? searchString,
    List<String>? categoryNames,
    int skip = 0,
    int limit = 20,
  }) async {
    try {      
      return await shopProvider.searchShopsNearby(
        latitude: latitude,
        longitude: longitude,
        radiusKm: radiusKm,
        searchString: searchString,
        categoryNames: categoryNames,
        skip: skip,
        limit: limit,
      );
    } catch (e) {
      throw Exception('ShopController: Failed to search shops nearby - $e');
    }
  }

  //search shop
  Future<ShopList> searchShops({
    String? searchString,
    List<String>? categoryNames,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      return await shopProvider.searchShops(
        searchString: searchString,
        categoryNames: categoryNames,
        skip: skip,
        limit: limit,
      );
    } catch (e) {
      throw Exception('ShopController: Failed to search shops nearby - $e');
    }
  }

  //get shop's image
  Future<List<MediaModel>> getShopImages(int shopId) async {
    try {
      return await shareProvider.getMedias(shopId, 'shop');
    } catch (e) {
      print('Error getting shop images : $e');
      return [];
    }
  }

  //get deal
  // Future<List<DealModel>> getShopDeals(int shopId) async {
  //   try {
  //     return await shopProvider.getShopDeals(shopId);
  //   } catch (e) {
  //     print('Error getting shop deals : $e');
  //     return [];
  //   }
  // }

  //get list Popular shops
  Future<ShopList> getPopularShops({
    double latitude = 0.0,
    double longitude = 0.0,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      // return await shopProvider.getPopularShops(
      //   latitude: latitude,
      //   longitude: longitude,
      //   skip: skip,
      //   limit: limit,
      // );
      return await shopProvider.searchShops(
        skip: skip,
        limit: limit,
      );
    } catch (e) {
      throw Exception('ShopController: Failed to get popular shops - $e');
    }
  }

  //get NearbySection shops
  Future<ShopList> getNearbyShops({
    required double latitude,
    required double longitude,
    double radiusKm = 10.0,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      // return await shopProvider.searchShopsNearby(
      //   latitude: latitude,
      //   longitude: longitude,
      //   radiusKm: radiusKm,
      //   skip: skip,
      //   limit: limit,
      // );
      return await shopProvider.searchShops(
        skip: skip,
        limit: limit,
      );
    } catch (e) {
      throw Exception('ShopController: Failed to get nearby shops - $e');
    }
  }

  //get Favorites shops
  Future<ShopList> getFavoriteShops({
    int skip = 0,
    int limit = 10,
  }) async {
    try {
      return await shopProvider.getFavoriteShops(skip, limit);
    } catch (e) {
      throw Exception('ShopController: Failed to get favorite shops - $e');
    }
  }

  //add favorite shop
  void addFavoriteShop(int shopId) {
    try {
      shopProvider.addFavoriteShop(shopId);

      // Show immediate success feedback
      CustomSnackbar.showSuccess(
          title: 'Thành công',
          message: 'Đã thêm vào danh sách yêu thích'
      );
    } catch (e) {
      throw Exception('ShopController: Failed to add favorite shop - $e');
    }
  }
  //#endregion
}