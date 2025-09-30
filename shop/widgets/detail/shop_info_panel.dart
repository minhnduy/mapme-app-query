// file: shop/widgets/detail/shop_info_panel.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:map_me/data/models/shop_model/shop.dart';
import 'package:map_me/app/modules/shop/controllers/shop_detail_controller.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:map_me/theme/app_colors.dart';
import 'package:map_me/theme/app_styles.dart';

import '../../controllers/shop_controller.dart';

class ShopInfoPanel extends StatelessWidget {
  final Shop shop;
  final ShopDetailController controller = Get.find<ShopDetailController>();

  ShopInfoPanel({Key? key, required this.shop}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ShopDetailController>();

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Đánh giá',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text(
                            'Xem tất cả',
                            style: TextStyle(color: Colors.redAccent),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FutureBuilder<ShopRatingStatistics?>(
                      future: controller.getShopRatingStatistics(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
                          return const Center(child: Text('Chưa có đánh giá'));
                        }

                        // Truyền dữ liệu snapshot vào widget _buildReviewCard
                        return _buildReviewCard(stats: snapshot.data!);
                      },
                    ),
                  ],
                ),
              ),
            ),
            if(shop.operatingHours!=  null && shop.operatingHours!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildOpeningHoursCard(),
            ],
            const SizedBox(height: 16),
            _buildAddressCard(shop),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCard({required ShopRatingStatistics stats}) {
    final averageRating = stats.averageRating ?? 0.0;
    final totalRatings = stats.totalRatings ?? 0;

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Column(
            children: List.generate(5, (index) {
              final rating = 5 - index;
              final countForRating = stats.ratingDistribution?[rating] ?? 0;
              final percentage = totalRatings > 0 ? countForRating / totalRatings : 0.0;

              return _buildRatingBar(
                rating: rating,
                percentage: percentage,
              );
            }).toList(),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Text(
                averageRating.toStringAsFixed(1),
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return Icon(
                    index < averageRating.floor()
                        ? Icons.star
                        : (index < averageRating && index == averageRating.floor())
                        ? Icons.star_half
                        : Icons.star_border,
                    color: Colors.amber,
                    size: 20,
                  );
                }),
              ),
              const SizedBox(height: 4),
              Text(
                '$totalRatings đánh giá',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRatingBar({required int rating, required double percentage}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Text('$rating', style: const TextStyle(color: Colors.grey)),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: percentage,
                backgroundColor: Colors.grey[200],
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                minHeight: 6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOpeningHoursCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Giờ mở cửa',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(shop.operatingHours! ?? '',
                style: AppStyles.body14.copyWith(color: AppColors.neutral30)),
            // _buildHourRow('Thứ 2 - Thứ 6', '6:00 - 19:30'),
            // const SizedBox(height: 8),
            // _buildHourRow('Thứ 7 & Chủ nhật', '9:00 - 17:00'),
          ],
        ),
      ),
    );
  }

  Widget _buildHourRow(String day, String time) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(day, style: const TextStyle(color: Colors.black54)),
        Text(time,
            style:
                const TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
      ],
    );
  }

  /// Builds the bottom card for displaying the address and map.
  Widget _buildAddressCard(Shop shop) {
    final shopLocation = LatLng(
      shop.location.latitude ?? 10.7769,
      shop.location.longitude ?? 106.7009,
    );

    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Địa chỉ quán',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.grey, size: 16),
                    const SizedBox(width: 4),
                    //Khoảng cách - calculated distance
                    Obx(() => Text(
                      controller.getFormattedDistance(),
                      style: const TextStyle(color: Colors.grey),
                    )),
                    const SizedBox(width: 8),
                    const Text('•', style: TextStyle(color: Colors.grey)),
                    const SizedBox(width: 8),
                    const Icon(Icons.access_time, color: Colors.grey, size: 16),
                    const SizedBox(width: 4),
                    const Text('24 phút', style: TextStyle(color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  shop.location.address ?? 'Không có thông tin địa chỉ',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 180,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: shopLocation,
                initialZoom: 16.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'http://mapvn.click/osm_tiles/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.map_me',
                  tileSize: 256,
                  minZoom: 1,
                  maxZoom: 19, // Điều chỉnh maxZoom nếu cần
                  tileProvider: NetworkTileProvider(),
                  fallbackUrl: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  errorTileCallback: (tile, error, stackTrace) {
                     print('❌ Lỗi tải tile tại ${tile.coordinates}: $error');
                  },
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: shopLocation,
                      width: 80,
                      height: 80,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}