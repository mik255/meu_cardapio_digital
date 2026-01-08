import 'package:flutter_modular/flutter_modular.dart';

import 'presenter/page/cart_page.dart';

class CartModule extends Module {
  @override
  void binds(i) {
    // Cart controller is a global singleton, already bound in AppModule
  }

  @override
  void routes(r) {
    r.child('/', child: (_) => const CartPage());
  }
}
