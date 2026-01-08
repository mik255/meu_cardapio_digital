import '../model/category_model.dart';
import '../model/menu_item_model.dart';
import '../model/restaurant_model.dart';

class MenuRepository {
  /// Fetches the restaurant info
  Future<RestaurantModel> getRestaurant() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return RestaurantModel(
      id: '1',
      name: 'CHEF BURGER',
      logoUrl: '',
      isOpen: true,
      status: 'Aberto',
      deliveryFee: 5.00,
      estimatedTime: '30-45 min',
    );
  }

  /// Fetches all categories
  Future<List<CategoryModel>> getCategories() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return [
      CategoryModel(id: '1', name: 'Sanduíches', sortOrder: 0),
      CategoryModel(id: '2', name: 'Hot dog', sortOrder: 1),
      CategoryModel(id: '3', name: 'Sobremesas', sortOrder: 2),
      CategoryModel(id: '4', name: 'Bebidas', sortOrder: 3),
    ];
  }

  /// Fetches menu items, optionally filtered by category
  Future<List<MenuItemModel>> getMenu({String? categoryId}) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final burgerExtras = [
      ExtraOptionModel(id: 'add_bacon', name: 'Adicionar Bacon', price: 4.00),
      ExtraOptionModel(
        id: 'add_cheddar',
        name: 'Adicionar Cheddar',
        price: 3.50,
      ),
      ExtraOptionModel(id: 'add_patty', name: 'Carne Extra 150g', price: 9.90),
      ExtraOptionModel(
        id: 'add_onion',
        name: 'Cebola Caramelizada',
        price: 2.50,
      ),
      ExtraOptionModel(id: 'add_salad', name: 'Salada Extra', price: 2.00),
    ];

    final dogExtras = [
      ExtraOptionModel(
        id: 'add_puree',
        name: 'Purê de Batata Extra',
        price: 3.00,
      ),
      ExtraOptionModel(
        id: 'add_bacon_bits',
        name: 'Bacon em Cubos',
        price: 4.00,
      ),
      ExtraOptionModel(
        id: 'add_cheese_grated',
        name: 'Queijo Ralado Extra',
        price: 2.00,
      ),
    ];

    final allItems = [
      // Sanduíches
      MenuItemModel(
        id: '1',
        categoryId: '1',
        name: 'Gourmet Bacon',
        description:
            'Pão brioche, hambúrguer artesanal, com 120g de carnes selecionadas, muçarela, bacon crocante, tomate e alface.',
        price: 28.90,
        imageUrl: '',
        extras: burgerExtras,
      ),
      MenuItemModel(
        id: '2',
        categoryId: '1',
        name: 'Cheddar Australiano',
        description:
            'Pão australiano macio, 180g de carne suculenta, muito cheddar cremoso e cebola caramelizada no shoyu.',
        price: 32.50,
        imageUrl: '', // Will fallback to asset
        extras: burgerExtras,
      ),
      MenuItemModel(
        id: '3',
        categoryId: '1',
        name: 'Classic Salad',
        description:
            'O clássico que nunca falha. Pão com gergelim, carne 120g, queijo prato, picles, tomate, alface e maionese da casa.',
        price: 22.90,
        imageUrl: '',
        extras: burgerExtras,
      ),
      MenuItemModel(
        id: '4',
        categoryId: '1',
        name: 'Triple Smash',
        description:
            'Para quem tem fome de verdade. Três carnes smash de 70g cada, triplo queijo cheddar e bacon bits.',
        price: 34.90,
        imageUrl: '',
        extras: burgerExtras,
      ),

      // Hot Dogs
      MenuItemModel(
        id: '5',
        categoryId: '2',
        name: 'Hot Dog Especial',
        description:
            'Pão de hot dog artesanal, duas salsichas, purê de batata cremoso, vinagrete, milho e muita batata palha.',
        price: 18.90,
        imageUrl: '',
        extras: dogExtras,
      ),
      MenuItemModel(
        id: '6',
        categoryId: '2',
        name: 'Dogão Prensado',
        description:
            'Aquele prensado de respeito. Salsicha, queijo, presunto, frango desfiado e catupiry.',
        price: 21.00,
        imageUrl: '',
        extras: dogExtras,
      ),

      // Sobremesas
      MenuItemModel(
        id: '7',
        categoryId: '3',
        name: 'Brownie Supremo',
        description:
            'Brownie de chocolate meio amargo servido quente com uma bola de sorvete de baunilha e calda de fudge.',
        price: 19.90,
        imageUrl: '',
        extras: [],
      ),
      MenuItemModel(
        id: '8',
        categoryId: '3',
        name: 'Milkshake de Morango',
        description:
            'Milkshake cremoso feito com sorvete de morango e pedaços da fruta. 400ml.',
        price: 16.90,
        imageUrl: '',
        extras: [],
      ),
    ];

    if (categoryId != null) {
      return allItems.where((item) => item.categoryId == categoryId).toList();
    }

    return allItems;
  }
}
