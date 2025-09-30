import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:map_me/app/modules/shop/controllers/shop_controller.dart';
import 'package:map_me/theme/app_colors.dart';
import 'package:map_me/theme/app_styles.dart';
import 'package:map_me/services/cart_service.dart';
import '../controllers/shop_detail_controller.dart';
import '../widgets/detail/product_list_section.dart';
import '../widgets/detail/shop_info_panel.dart';
import '../../cart/widgets/cart_overview_card.dart';

class ShopDetailScreen extends StatelessWidget {
  const ShopDetailScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ShopDetailController());
    final statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Obx(() {
        if (controller.shop.value == null) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Đang tải thông tin cửa hàng...'),
              ],
            ),
          );
        }

        final shop = controller.shop.value!;

        return CustomScrollView(
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: _ShopHeaderDelegate(
                shop: shop,
                expandedHeight: 300,
                collapsedHeight: kToolbarHeight + statusBarHeight,
              ),
            ),

            SliverToBoxAdapter(
              child: SizedBox(height: kToolbarHeight - statusBarHeight/10),
            ),


            Obx(() {
              if (controller.isShowingInfoPanel.value) {
                return SliverToBoxAdapter(
                  child: ShopInfoPanel(shop: shop),
                );
              } else {
                return const SliverToBoxAdapter(
                  child: ProductListSection(),
                );
              }
            }),

            // Add bottom spacing to account for cart card
            SliverToBoxAdapter(
              child: Obx(() {
                final cartItems = CartService.to.cartItems
                    .where((item) => item.shopId == shop.locationId);
                return SizedBox(
                  height: cartItems.isNotEmpty ? 100 : 20,
                );
              }),
            ),
          ],
        );
      }),

      // Bottom cart overview
      bottomNavigationBar: Obx(() {
        final controller = Get.find<ShopDetailController>();
        if (controller.shop.value == null) {
          return const SizedBox.shrink();
        }

        final shop = controller.shop.value!;
        final cartItems = CartService.to.cartItems
            .where((item) => item.shopId == shop.locationId);

        if (cartItems.isEmpty) {
          return const SizedBox.shrink();
        }

        final itemCount = cartItems.fold<int>(
          0, (sum, item) => sum + item.quantity);
        final totalPrice = cartItems.fold<double>(
          0.0, (sum, item) => sum + item.totalPrice).toInt();

        return Container(
          margin: const EdgeInsets.all(16),
          child: GestureDetector(
            onTap: () {
              Get.toNamed('/checkout',
                  arguments: {
                    'shopId': shop.locationId,
                    'shopLocation': shop.location,
                    'shopName': shop.location.name,
                    'distance': Get.find<ShopDetailController>().getFormattedDistance()
                  });
            },
            child: CartOverviewCard(
              itemCount: itemCount,
              totalPrice: totalPrice,
            ),
          ),
        );
      }),
    );
  }

}

class _ShopHeaderDelegate extends SliverPersistentHeaderDelegate {
  final dynamic shop;
  final double expandedHeight;
  final double collapsedHeight;

  _ShopHeaderDelegate({
    required this.shop,
    required this.expandedHeight,
    required this.collapsedHeight,
  });

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    final scrollRatio =
        min(1.0, shrinkOffset / (expandedHeight - collapsedHeight));

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        // Layer 1: Background Gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE53E3E), Color(0xFFFC8181)],
            ),
          ),
          // child: Expanded(
          //   child: ClipRRect(
          //     borderRadius: BorderRadius.circular(12),
          //     child: FutureBuilder<List<MediaModel>>(
          //       future: Get.find<ShopDetailController>().getShopImages(shop.locationId),
          //       builder: (context, snapshot) {
          //         if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          //           return Image.network(
          //             snapshot.data!.first.media_url,
          //             fit: BoxFit.cover,
          //             width: double.infinity,
          //             errorBuilder: (context, error, stackTrace) {
          //               return Image.asset(
          //                 'assets/images/image-blank.png',
          //                 fit: BoxFit.cover,
          //                 width: double.infinity,
          //               );
          //             },
          //           );
          //         }
          //         return Image.asset(
          //           'assets/images/image-blank.png',
          //           fit: BoxFit.cover,
          //           width: double.infinity,
          //         );
          //       },
          //     ),
          //   ),
          // ),
        ),

        // Layer 2: Floating Info Card
        Positioned(
          top: 225 - (scrollRatio * 50),
          left: 20,
          right: 20,
          child: Opacity(
            opacity: 1 - scrollRatio,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    shop.location.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.orange, size: 18),
                      const SizedBox(width: 4),
                      FutureBuilder(
                        future: Get.find<ShopDetailController>().getShopRatingStatistics(),
                        builder: (context, snapshot) {
                          if (snapshot.hasData && snapshot.data != null) {
                            final stats = snapshot.data!;
                            return Row(
                              children: [
                                Text(
                                  stats.averageRating?.toStringAsFixed(1) ?? '0',
                                  style: const TextStyle(color: Colors.black, fontSize: 16)
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '(${stats.totalRatings ?? 0})',
                                  style: const TextStyle(color: AppColors.neutral40, fontSize: 16)
                                ),
                              ],
                            );
                          }
                          // Fallback to default values while loading
                          return const Row(
                            children: [
                              Text('0', style: TextStyle(color: Colors.black, fontSize: 16)),
                              SizedBox(width: 4),
                              Text('(0)', style: TextStyle(color: AppColors.neutral40, fontSize: 16)),
                            ],
                          );
                        },
                      ),
                      const SizedBox(width: 6),
                      //dot separator
                      Container(
                        width: 3,
                        height: 3,
                        decoration: const BoxDecoration(
                          color: AppColors.neutral40,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.location_on,
                          color: AppColors.neutral40, size: 18),
                      const SizedBox(width: 4),
                      Obx(() => Text(
                        Get.find<ShopDetailController>().getFormattedDistance(),
                        style: const TextStyle(color: AppColors.neutral40, fontSize: 16)
                      )),
                      const SizedBox(width: 16),
                      //price range icon and text
                      //if priceRange is available, show it
                      if (Get.find<ShopDetailController>().priceRange.value != null) ...{
                        Row(
                          children: [
                            const Icon(Icons.attach_money,color: Colors.grey, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              '${NumberFormat.decimalPattern('vi_VN').format((Get.find<ShopDetailController>().priceRange.value!.minPrice??0).toInt())}đ - ${NumberFormat.decimalPattern('vi_VN').format((Get.find<ShopDetailController>().priceRange.value!.maxPrice??0).toInt())}đ',
                              style: const TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ],
                        ),
                      }

                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        // Layer 3: App Bar (Title, Buttons)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            color: Colors.red.withOpacity(scrollRatio),
            child: SafeArea(
              child: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Get.back(),
                ),
                title: Opacity(
                  opacity: scrollRatio,
                  child: Text(
                    shop.location.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                centerTitle: true,
                actions: [
                  IconButton(
                    onPressed: () => Get.find<ShopDetailController>().goToConverstations(),
                    icon: const Icon(Icons.message_outlined, color: Colors.white),
                  ),
                  IconButton(
                    icon: const Icon(Icons.favorite_border, color: Colors.white),
                    onPressed: () {
                      // Fire and forget - don't wait for backend response
                      Get.find<ShopController>().addFavoriteShop(shop.locationId);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.info_outline, color: Colors.white),
                    onPressed: () {
                      Get.find<ShopDetailController>().toggleDisplayMode();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  double get maxExtent => expandedHeight;

  @override
  double get minExtent => collapsedHeight;

  @override
  bool shouldRebuild(SliverPersistentHeaderDelegate oldDelegate) => true;
}
