import 'package:flutter/material.dart' hide MenuController;
import 'package:flutter_modular/flutter_modular.dart';
import '../controller/menu_controller.dart';
import '../components/restaurant_header.dart';
import '../components/category_tabs.dart';
import '../components/menu_item_card.dart';
import '../../model/category_model.dart';
import '../../model/menu_item_model.dart';
import '../../model/restaurant_model.dart';
import '../../../cart/presenter/components/cart_bottom_bar.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  late final MenuController controller;

  @override
  void initState() {
    super.initState();
    controller = Modular.get<MenuController>();
    controller.init();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: StreamBuilder<bool>(
          stream: controller.isLoadingStream,
          builder: (context, loadingSnapshot) {
            if (loadingSnapshot.data == true) {
              return const Center(child: CircularProgressIndicator());
            }

            // Move Categories Stream to top level to access it in both header and body logic if needed
            return StreamBuilder<List<CategoryModel>>(
              stream: controller.categoriesStream,
              builder: (context, categoriesSnapshot) {
                return NestedScrollView(
                  headerSliverBuilder: (context, innerBoxIsScrolled) {
                    return [
                      // Restaurant Header
                      SliverToBoxAdapter(
                        child: StreamBuilder<RestaurantModel?>(
                          stream: controller.restaurantStream,
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const SizedBox(height: 200);
                            }
                            return RestaurantHeader(restaurant: snapshot.data!);
                          },
                        ),
                      ),

                      // Category Tabs (Pinned)
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _SliverAppBarDelegate(
                          StreamBuilder<String?>(
                            stream: controller.selectedCategoryStream,
                            builder: (context, selectedSnapshot) {
                              if (!categoriesSnapshot.hasData ||
                                  categoriesSnapshot.data!.isEmpty) {
                                return Container(
                                  height: 48,
                                  color: theme.colorScheme.surface,
                                );
                              }
                              return CategoryTabs(
                                categories: categoriesSnapshot.data!,
                                selectedId: selectedSnapshot.data,
                                onSelected: controller.selectCategory,
                              );
                            },
                          ),
                        ),
                      ),
                    ];
                  },

                  // Body with Slider Effect
                  body: StreamBuilder<List<MenuItemModel>>(
                    stream: controller.menuItemsStream,
                    builder: (context, itemsSnapshot) {
                      return StreamBuilder<String?>(
                        stream: controller.selectedCategoryStream,
                        builder: (context, categorySnapshot) {
                          if (!itemsSnapshot.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          // Filter items
                          final items = controller.getFilteredItems();

                          // Animated Switcher with Horizontal Slide
                          return AnimatedSwitcher(
                            duration: const Duration(milliseconds: 400),
                            switchInCurve: Curves.easeOutQuart,
                            switchOutCurve: Curves.easeInQuart,
                            transitionBuilder: (child, animation) {
                              // Slide from Right to Left effect
                              final offsetAnimation = Tween<Offset>(
                                begin: const Offset(1.0, 0.0),
                                end: Offset.zero,
                              ).animate(animation);

                              return SlideTransition(
                                position: offsetAnimation,
                                child: FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                              );
                            },
                            child: items.isEmpty
                                ? Center(
                                    key: const ValueKey('empty'),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.restaurant_menu,
                                          size: 64,
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.3),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'Nenhum item encontrado',
                                          style: theme.textTheme.bodyLarge,
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.builder(
                                    // Key ensures recreation for animation
                                    key: ValueKey(
                                      categorySnapshot.data ?? 'all',
                                    ),
                                    padding: const EdgeInsets.only(bottom: 100),
                                    itemCount: items.length,
                                    itemBuilder: (context, index) {
                                      final item = items[index];
                                      return MenuItemCard(
                                        item: item,
                                        onTap: () {
                                          Modular.to.pushNamed(
                                            '/product/${item.id}',
                                            arguments: item,
                                          );
                                        },
                                      );
                                    },
                                  ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
      bottomNavigationBar: const CartBottomBar(),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _SliverAppBarDelegate(this.child);

  @override
  double get minExtent => 48.0;

  @override
  double get maxExtent => 48.0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: child,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
