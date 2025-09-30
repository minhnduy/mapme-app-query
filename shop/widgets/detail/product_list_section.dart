// file: shop/widgets/detail/product_list_section.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:map_me/app/modules/shop/controllers/shop_detail_controller.dart';
import 'package:map_me/theme/app_colors.dart';
import 'package:map_me/theme/app_styles.dart';
import 'product_overview_item.dart';

class ProductListSection extends StatelessWidget {
  const ProductListSection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Lấy controller đã được khởi tạo ở màn hình cha
    final controller = Get.find<ShopDetailController>();

    // Sử dụng Obx để lắng nghe sự thay đổi của danh sách categories
    return Obx(() {
      if (controller.isLoading.value && controller.categories.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(32.0),
            child: CircularProgressIndicator(),
          ),
        );
      }

      if (controller.categories.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(32.0),
            child: Text('Cửa hàng chưa có sản phẩm nào.'),
          ),
        );
      }

      // Di chuyển toàn bộ logic Column và ExpansionTile vào đây
      return Column(
        children: controller.categories.asMap().entries.map((entry) {
          final index = entry.key;
          final category = entry.value;
          final isExpanded =
              controller.categoryExpansionState[category.id] ?? false;
          final categoryProducts =
              controller.productsByCategory[category.id] ?? [];

          return Column(
            children: [
              Container(
                margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: false,
                    title: Row(
                      children: [
                        Text(
                          category.name ?? '',
                          style: AppStyles.headline3,
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: Colors.grey[600],
                        ),
                      ],
                    ),
                    trailing: Text(
                      '${categoryProducts.length} món',
                      style: AppStyles.body12.copyWith(color: AppColors.neutral20),
                    ),
                    onExpansionChanged: (expanded) {
                      controller.categoryExpansionState[category.id!] = expanded;
                    },
                    children: categoryProducts.map((product) {
                      return ProductOverviewItem(product: product);
                    }).toList(),
                  ),
                ),
              ),
              // Dấu gạch ngang giữa các danh mục
              if (index < controller.categories.length - 1)
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  height: 1,
                  color: AppColors.neutral70,
                ),
            ],
          );
        }).toList(),
      );
    });
  }
}