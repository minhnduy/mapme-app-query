// lib/app/modules/shop/screens/shop_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:map_me/common_widgets/CustomSnackbar.dart';
import 'package:map_me/data/models/shop_model/shop.dart';
import 'package:map_me/theme/app_colors.dart';
import 'package:map_me/app/routes/app_pages.dart';
import '../controllers/shop_controller.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/section_header.dart';
import '../widgets/explore_chip.dart';
import '../widgets/list/shop_card_overview.dart';
import '../widgets/list/shop_item_overview.dart';

class ShopScreen extends GetView<ShopController> {
  const ShopScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    controller.checkAndClearSearchOnView();
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(),
          Obx(() => SearchBarWidget(
            key: ValueKey(controller.searchQuery.value),
            onChanged: controller.updateSearchQuery,
            initialValue: controller.searchQuery.value,
          )),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.refreshShops,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCategoriesSection(),
                    const SizedBox(height: 24),
                    _buildPopularSection(),
                    const SizedBox(height: 24),
                    // _buildDealsSection(),
                    // const SizedBox(height: 24),
                    _buildNearbySection(),
                    const SizedBox(height: 24),
                    _buildFavoritesSection(),
                    const SizedBox(height: 24),
                    _buildExploreMoreSection(),
                    const SizedBox(height: 16),
                    _buildAllShopsSection(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      // Thêm màu nền đỏ cho header
      color:AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Cập nhật lại văn bản cho giống với hình ảnh
                    const Text(
                      'Bạn đang đứng ở',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Obx(() => Text(
                            // Dữ liệu vị trí vẫn được lấy tự động từ controller
                            controller.currentLocationText.value,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          )),
                        ),
                        const SizedBox(width: 4),
                        // Thêm icon mũi tên trỏ xuống
                        const Icon(Icons.arrow_drop_down, color: Colors.white),
                      ],
                    ),
                  ],
                ),
              ),
              // Xóa icon "apps" và cập nhật màu cho các icon còn lại
              IconButton(
                onPressed: () {
                  Get.toNamed(Routes.LIST_CONVERSATION);
                },
                icon: const Icon(Icons.message_outlined, color: Colors.white),
              ),
              IconButton(
                onPressed: () => Get.toNamed(Routes.CART_CHECKOUT),
                icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SectionHeader(title: 'Danh mục', onActionTap: () => Get.toNamed(Routes.LIST_SHOP)),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 80,
          child: Obx(() {
            final allCategories = [
              {'name': 'Gần bạn', 'isDefault': false},
              ...controller.shopCategories.map((cat) => {'name': cat.name, 'isDefault': false})
            ];

            if (controller.isLoadingCategories.value && controller.shopCategories.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            return ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: allCategories.length,
              itemBuilder: (context, index) {
                final category = allCategories[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 24.0),
                  child: Obx(() => _CircularCategoryItem(
                    iconPath: 'assets/images/image-blank.png',
                    label: category['name'] as String,
                    isSelected: controller.selectedCategory.value == category['name'],
                    onTap: () => controller.selectCategory(category['name'] as String),
                  )),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildPopularSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SectionHeader(title: 'Phổ biến', onActionTap: () {}),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: FutureBuilder(
            future: controller.getPopularShops(limit: 10),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.data!.isEmpty) {
                return const Center(child: Text('Không có dữ liệu'));
              }
              final popularShops = snapshot.data!.data!;
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: popularShops.length,
                itemBuilder: (context, index) {
                  final shop = popularShops[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: ShopCardOverview(
                      width: 150,
                      shop: shop,
                    ),
                  );
                },
              );
            },
          ),
        )
      ],
    );
  }

  Widget _buildDealsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          image: const DecorationImage(
            image: AssetImage('assets/images/image-blank.png'),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Future<dynamic> _getNearbyShopsWithLocation(ShopController controller) async {
    try {
      final addressResult = await controller.locationService.getCurrentAddress();
      if (addressResult['success'] == true && addressResult['position'] != null) {
        final position = addressResult['position'];
        return await controller.getNearbyShops(
          latitude: position['latitude'],
          longitude: position['longitude'],
          limit: 10,
        );
      } else {
        // Fallback to search all shops if location not available
        return await controller.searchShops(limit: 10);
      }
    } catch (e) {
      print('Error getting nearby shops with location: $e');
      return await controller.searchShops(limit: 10);
    }
  }

  Widget _buildNearbySection() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SectionHeader(title: 'Đồ ăn gần bạn', onActionTap: () {}),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: FutureBuilder(
            future: _getNearbyShopsWithLocation(controller),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.data!.isEmpty) {
                return const Center(child: Text('Không có dữ liệu'));
              }
              final nearbyShops = snapshot.data!.data!;
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: nearbyShops.length,
                itemBuilder: (context, index) {
                  final shop = nearbyShops[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: ShopCardOverview(
                      width: 150,
                      shop: shop,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFavoritesSection() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SectionHeader(
              title: 'Địa điểm yêu thích của bạn', onActionTap: () {}),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: FutureBuilder(
            future: controller.getFavoriteShops(limit: 5),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.data!.isEmpty) {
                return const Center(child: Text('Không có dữ liệu'));
              }
              final favoriteShops = snapshot.data!.data!;
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: favoriteShops.length,
                itemBuilder: (context, index) {
                  final shop = favoriteShops[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: ShopCardOverview(
                      width: 150,
                      shop: shop,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildExploreMoreSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SectionHeader(title: 'Khám phá thêm', actionText: null),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: Obx(
                () => ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                ExploreChip(
                  text: 'Gần bạn',
                  isSelected: controller.selectedCategory.value == 'Gần bạn',
                  onSelected: (_) => controller.selectCategory('Gần bạn'),
                ),
                ...controller.shopCategories.map((category) => Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ExploreChip(
                    text: category.name,
                    isSelected:
                    controller.selectedCategory.value == category.name,
                    onSelected: (_) =>
                        controller.selectCategory(category.name),
                  ),
                )).toList(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAllShopsSection() {
    return Obx(() {
      if (controller.isLoadingShops.value && controller.filteredShops.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: controller.filteredShops.length,
        itemBuilder: (context, index) {
          final shopItem = controller.filteredShops[index];
          return ShopItemOverview(
            shop: shopItem,
            onTap: () => controller.onShopTap(shopItem),
          );
        },
        separatorBuilder: (context, index) => const SizedBox(height: 16),
      );
    });
  }
}

// --- Local Widgets for ShopScreen ---

class _CircularCategoryItem extends StatelessWidget {
  final String iconPath;
  final String label;
  final VoidCallback onTap;
  final bool isSelected;

  const _CircularCategoryItem({
    required this.iconPath,
    required this.label,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: 60,
        child: Column(
          children: [
            SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColors.primary20 : Colors.transparent,
                  width: 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary60.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ColorFiltered(
                  colorFilter: isSelected
                      ? const ColorFilter.mode(Colors.transparent, BlendMode.multiply)
                      : ColorFilter.mode(
                          Colors.grey.withOpacity(0.3),
                          BlendMode.multiply,
                        ),
                  child: Image.asset(
                    iconPath,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 5),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? AppColors.primary60 : Colors.black87,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


