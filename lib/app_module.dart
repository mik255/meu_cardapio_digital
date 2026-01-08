import 'package:flutter_modular/flutter_modular.dart';
import 'modules/menu/menu_module.dart';
import 'modules/cart/cart_module.dart';
import 'modules/product/product_module.dart';
import 'modules/cart/presenter/controller/cart_controller.dart';

class AppModule extends Module {
  @override
  void binds(i) {
    // Global singletons
    i.addSingleton(CartController.new);
  }

  @override
  void routes(r) {
    r.module('/', module: MenuModule());
    r.module('/cart', module: CartModule());
    r.module('/product', module: ProductModule());
  }
}
