import 'package:flutter_modular/flutter_modular.dart';
import 'presenter/controller/product_detail_controller.dart';
import 'presenter/page/product_detail_page.dart';
import '../menu/model/menu_item_model.dart';

class ProductModule extends Module {
  @override
  void binds(i) {
    i.addLazySingleton(ProductDetailController.new);
  }

  @override
  void routes(r) {
    r.child(
      '/:id',
      child: (_) =>
          ProductDetailPage(product: Modular.args.data as MenuItemModel?),
    );
  }
}
