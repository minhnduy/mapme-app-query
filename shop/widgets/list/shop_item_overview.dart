import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:map_me/common_widgets/CustomSnackbar.dart';
import 'package:map_me/data/models/share.dart';
import 'package:map_me/data/models/shop_model/shop.dart';
import 'package:map_me/theme/app_colors.dart';
import '../../controllers/shop_controller.dart';

class ShopItemOverview extends StatelessWidget {
  final Shop shop;
  final VoidCallback onTap;

  const ShopItemOverview({
    Key? key,
    required this.shop,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ShopController>();

    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: FutureBuilder<List<MediaModel>>(
              future: controller.getShopImages(shop.locationId),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                  return Image.network(
                    snapshot.data!.first.media_url,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Image.asset(
                        'assets/images/image-blank.png',
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      );
                    },
                  );
                }
                return Image.asset(
                  'assets/images/image-blank.png',
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shop.location.name,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 4),
                Text(
                  shop.category.name,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    const SizedBox(width: 4),
                    FutureBuilder(
                      future: controller.getShopRatingStatistics(shop),
                      builder: (context, snapshot) {
                        if (snapshot.hasData && snapshot.data != null) {
                          final stats = snapshot.data!;
                          return Text(
                            '${stats.averageRating?.toStringAsFixed(1) ?? '0'}',
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          );
                        }
                        return Text('0', style: TextStyle(fontSize: 12, color: Colors.grey[600]));
                      },
                    ),
                    const SizedBox(width: 4),
                    Text('•', style: TextStyle(color: Colors.grey[600])),
                    const SizedBox(width: 4),
                    FutureBuilder<String>(
                      future: controller.getFormattedDistanceForShop(shop),
                      builder: (context, snapshot) {
                        return Text(
                          snapshot.data ?? '0 km',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              // Fire and forget - don't wait for backend response
              controller.addFavoriteShop(shop.locationId);
              // Show immediate success feedback
              CustomSnackbar.showSuccess(
                title: 'Thành công',
                message: 'Đã thêm vào danh sách yêu thích'
              );
            },
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFFFECEB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.add, color: AppColors.primary, size: 20),
            ),
          )
        ],
      ),
    );
  }
}