// lib/app/modules/shop/controllers/list_shop_controller.dart
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:map_me/data/models/share.dart';
import 'package:map_me/services/location_service.dart';
import 'package:map_me/data/providers/shop_provider.dart';
import 'package:map_me/data/providers/share_provider.dart';
import 'package:map_me/data/models/shop_model/shop.dart';

import '../../../routes/app_pages.dart';
import 'shop_controller.dart';

class ListShopController extends GetxController {
  //#region variables

  // Services
  final LocationService locationService = Get.find<LocationService>();
  final ShopProvider shopProvider = Get.find<ShopProvider>();
  final ShareProvider shareProvider = Get.find<ShareProvider>();

  // Try to get existing ShopController if available
  ShopController? _shopController;

  final Rx<String> currentLocationText = 'Đang tìm vị trí...'.obs;

  // Shop categories - reuse from ShopController if available
  RxList<ShopCategory> get shopCategories {
    if (_shopController != null && _shopController!.shopCategories.isNotEmpty) {
      return _shopController!.shopCategories;
    }
    return _localShopCategories;
  }
  final RxList<ShopCategory> _localShopCategories = <ShopCategory>[].obs;

  RxBool get isLoadingCategories {
    return _shopController?.isLoadingCategories ?? _localIsLoadingCategories;
  }
  final RxBool _localIsLoadingCategories = false.obs;

  static const int maxDisplayedCategories = 7;

  // Observable variables
  final RxString selectedCategory = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxList<int> favoriteRestaurants = <int>[].obs;

  // Shops data
  final RxList<Shop> currentShops = <Shop>[].obs;
  final RxBool isLoadingShops = false.obs;

  //#endregion

  //#region constructor & dispose
  @override
  void onInit() {
    super.onInit();

    // Try to get existing ShopController to reuse data
    try {
      _shopController = Get.find<ShopController>();
    } catch (e) {
      // ShopController not available, will use local data
      _shopController = null;
    }

    _initializeLocation();
    _loadShopCategories();

    // Get search query from arguments if passed from main shop screen
    final args = Get.arguments;
    if (args != null && args['searchQuery'] != null) {
      searchQuery.value = args['searchQuery'];
      _loadShopsByCategory();
    }
  }

  void _initializeLocation() {
    try {
      // Reuse location data from ShopController if available
      if (_shopController != null && _shopController!.currentLocationText.value != 'Đang tìm vị trí...') {
        currentLocationText.value = _shopController!.currentLocationText.value;
      } else {
        _updateLocationText();
      }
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
    searchQuery.value = query;
    // Reset selected category when performing search
    if (query.isNotEmpty) {
      selectedCategory.value = '';
    } else {
      // Clear results when search is empty
      currentShops.clear();
    }
    _loadShopsByCategory();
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
          'ListShopController: Failed to get shop rating statistics - $e');
    }
  }

  void onCategoryTap(String category) {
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
    // Reuse categories from ShopController if available
    if (_shopController != null && _shopController!.shopCategories.isNotEmpty) {
      // Data already loaded in ShopController, no need to call API again
      return;
    }

    // Only load if not available in ShopController
    try {
      _localIsLoadingCategories.value = true;
      final categories = await shopProvider.getAllShopCategories();
      _localShopCategories.assignAll(categories);
    } catch (e) {
      Get.snackbar(
        'Lỗi',
        'Không thể tải danh mục cửa hàng: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _localIsLoadingCategories.value = false;
    }
  }

  Future<void> refreshShopCategories() async {
    // Refresh from ShopController first if available
    if (_shopController != null) {
      await _shopController!.refreshShopCategories();
    } else {
      await _loadShopCategories();
    }
  }

  Future<String?> getCategoryImageUrl(int? mediasId) async {
    if (mediasId == null) return null;

    // Try to reuse from ShopController first
    if (_shopController != null) {
      return await _shopController!.getCategoryImageUrl(mediasId);
    }

    // Fallback to local call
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
      throw Exception('ListShopController: Failed to search shops nearby - $e');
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
      throw Exception('ListShopController: Failed to search shops nearby - $e');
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

  //get NearbySection shops
  Future<ShopList> getNearbyShops({
    required double latitude,
    required double longitude,
    double radiusKm = 10.0,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      return await shopProvider.searchShops(
        skip: skip,
        limit: limit,
      );
    } catch (e) {
      throw Exception('ListShopController: Failed to get nearby shops - $e');
    }
  }

  //add favorite shop
  void addFavoriteShop(int shopId) {
    try {
      shopProvider.addFavoriteShop(shopId);
    } catch (e) {
      throw Exception('ListShopController: Failed to add favorite shop - $e');
    }
  }
  //#endregion
}