import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'app_module.dart';
import 'modules/design_system/theme/app_theme.dart';

void main() {
  runApp(ModularApp(module: AppModule(), child: const AppWidget()));
}

class AppWidget extends StatelessWidget {
  const AppWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme();

    return MaterialApp.router(
      title: 'Meus Pedidos',
      debugShowCheckedModeBanner: false,
      theme: theme.themeData,
      routerConfig: Modular.routerConfig,
    );
  }
}
