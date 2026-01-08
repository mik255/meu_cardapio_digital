import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import '../controller/product_detail_controller.dart';
import '../components/extra_option_card.dart';
import '../../../menu/model/menu_item_model.dart';
import '../../../cart/presenter/controller/cart_controller.dart';
import '../../../design_system/components/quantity_selector.dart';

class ProductDetailPage extends StatefulWidget {
  final MenuItemModel? product;

  const ProductDetailPage({super.key, this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late final ProductDetailController controller;
  late final CartController cartController;
  final TextEditingController _obsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = Modular.get<ProductDetailController>();
    cartController = Modular.get<CartController>();

    if (widget.product != null) {
      controller.setProduct(widget.product!);
    }
  }

  @override
  void dispose() {
    _obsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: StreamBuilder<MenuItemModel?>(
        stream: controller.productStream,
        builder: (context, snapshot) {
          final product = snapshot.data ?? widget.product;

          if (product == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    // Product image header
                    SliverAppBar(
                      expandedHeight: 250, // More impact
                      pinned: true,
                      backgroundColor: theme.colorScheme.surface,
                      elevation: 0,
                      leading: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.black,
                              size: 20,
                            ),
                            onPressed: () => Modular.to.pop(),
                          ),
                        ),
                      ),
                      flexibleSpace: FlexibleSpaceBar(
                        background: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/Rectangle 111141365.png',
                              fit: BoxFit.cover,
                            ),
                            // Gradient for text readability if needed (optional)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.3),
                                    Colors.transparent,
                                  ],
                                  stops: const [0.0, 0.4],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Product info
                    SliverToBoxAdapter(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              product.description,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.7,
                                ),
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'R\$ ${product.price.toStringAsFixed(2).replaceAll('.', ',')}',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Extras section
                    if (product.extras.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.05,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.1,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Deseja adicionar algum extra?',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Escolha até 4 opções',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 16)),
                      SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final extra = product.extras[index];
                          return StreamBuilder<Set<String>>(
                            stream: controller.selectedExtrasStream,
                            builder: (context, snapshot) {
                              final isSelected = controller.isExtraSelected(
                                extra.id,
                              );
                              return ExtraOptionCard(
                                extra: extra,
                                isSelected: isSelected,
                                onTap: () => controller.toggleExtra(extra.id),
                              );
                            },
                          );
                        }, childCount: product.extras.length),
                      ),
                    ],

                    // Observations Field (New)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Alguma observação?',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _obsController,
                              maxLines: 3,
                              decoration: InputDecoration(
                                hintText:
                                    'Ex: Tirar a cebola, maionese à parte...',
                                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.4,
                                  ),
                                ),
                                filled: true,
                                fillColor: theme.colorScheme.surface,
                                contentPadding: const EdgeInsets.all(16),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                    width: 1,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: theme.colorScheme.primary,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Bottom spacing
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                ),
              ),

              // Bottom action bar
              _buildBottomBar(context, product),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, MenuItemModel product) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Quantity selector
            StreamBuilder<int>(
              stream: controller.quantityStream,
              builder: (context, snapshot) {
                return QuantitySelector(
                  quantity: snapshot.data ?? 1,
                  onChanged: controller.setQuantity,
                  accentColor: theme.colorScheme.primary,
                );
              },
            ),
            const SizedBox(width: 16),
            // Add to cart button
            Expanded(
              child: StreamBuilder<int>(
                stream: controller.quantityStream,
                builder: (context, quantitySnapshot) {
                  return StreamBuilder<Set<String>>(
                    stream: controller.selectedExtrasStream,
                    builder: (context, extrasSnapshot) {
                      final total = controller.totalPrice;

                      return SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () => _addToCart(product),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Adicionar',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'R\$ ${total.toStringAsFixed(2).replaceAll('.', ',')}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addToCart(MenuItemModel product) {
    final selectedExtras = controller.getSelectedExtraModels();
    final quantity = controller.quantity;

    cartController.addItem(product, quantity: quantity, extras: selectedExtras);

    controller.reset();
    Modular.to.pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} adicionado ao carrinho!'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
