// lib/app/modules/shop/screens/shop_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:map_me/data/models/shop_model/shop.dart';
import 'package:map_me/theme/app_colors.dart';
import 'package:map_me/app/routes/app_pages.dart';
import '../controllers/list_shop_controller.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/section_header.dart';
import '../widgets/explore_chip.dart';
import '../widgets/list/shop_card_overview.dart';
import '../widgets/list/shop_item_overview.dart';

class ListShopScreen extends GetView<ListShopController> {
  const ListShopScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(),
          Obx(() => SearchBarWidget(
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
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications, color: Colors.white),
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
          child: SectionHeader(title: 'Danh mục', onActionTap: () {}),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 80,
          child: Obx(() {
            final allCategories = [
              {'name': 'Gần bạn', 'isDefault': true},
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
            SizedBox(height: 4,),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColors.primary20 : Colors.transparent,
                  width: 2,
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
            const SizedBox(height: 8),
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


