import 'package:flutter_modular/flutter_modular.dart';
import 'data/menu_repository.dart';
import 'presenter/controller/menu_controller.dart';
import 'presenter/page/menu_page.dart';

class MenuModule extends Module {
  @override
  void binds(i) {
    i.addLazySingleton(MenuRepository.new);
    i.addLazySingleton(() => MenuController(i.get<MenuRepository>()));
  }

  @override
  void routes(r) {
    r.child('/', child: (_) => const MenuPage());
  }
}
