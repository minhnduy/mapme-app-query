import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:map_me/data/models/share.dart';
import 'package:map_me/data/models/shop_model/shop.dart';
import '../../controllers/shop_controller.dart';

class ShopCardOverview extends StatelessWidget {
  final double? width;
  final double? height;
  final Shop shop;
  final VoidCallback? onTap;

  const ShopCardOverview({
    Key? key,
    this.width,
    this.height,
    required this.shop,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ShopController>();

    return GestureDetector(
      onTap: onTap ?? () => controller.onShopTap(shop),
      child: Container(
        width: width,
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: FutureBuilder<List<MediaModel>>(
                  future: controller.getShopImages(shop.locationId),
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      return Image.network(
                        snapshot.data!.first.media_url,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            'assets/images/image-blank.png',
                            fit: BoxFit.cover,
                            width: double.infinity,
                          );
                        },
                      );
                    }
                    return Image.asset(
                      'assets/images/image-blank.png',
                      fit: BoxFit.cover,
                      width: double.infinity,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              shop.location.name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 16),
                const SizedBox(width: 4),
                Flexible(
                  child: FutureBuilder(
                    future: controller.getShopRatingStatistics(shop),
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data != null) {
                        final stats = snapshot.data!;
                        return Text(
                          '${stats.averageRating?.toStringAsFixed(1) ?? '0'} (${stats.totalRatings ?? 0}+)',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          overflow: TextOverflow.ellipsis,
                        );
                      }
                      return Text(
                        '0 (0+)',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        overflow: TextOverflow.ellipsis,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text('•', style: TextStyle(color: Colors.grey[600])),
                const SizedBox(width: 8),
                Flexible(
                  child: FutureBuilder<String>(
                    future: controller.getFormattedDistanceForShop(shop),
                    builder: (context, snapshot) {
                      return Text(
                        snapshot.data ?? '',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        overflow: TextOverflow.ellipsis,
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}