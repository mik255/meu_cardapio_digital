import 'package:rxdart/rxdart.dart';
import '../../data/menu_repository.dart';
import '../../model/category_model.dart';
import '../../model/menu_item_model.dart';
import '../../model/restaurant_model.dart';

class MenuController {
  final MenuRepository repository;

  // Streams
  final _restaurantSubject = BehaviorSubject<RestaurantModel?>();
  final _categoriesSubject = BehaviorSubject<List<CategoryModel>>();
  final _menuItemsSubject = BehaviorSubject<List<MenuItemModel>>();
  final _selectedCategorySubject = BehaviorSubject<String?>();
  final _isLoadingSubject = BehaviorSubject<bool>.seeded(false);
  final _errorSubject = BehaviorSubject<String?>();

  // Stream getters
  Stream<RestaurantModel?> get restaurantStream => _restaurantSubject.stream;
  Stream<List<CategoryModel>> get categoriesStream => _categoriesSubject.stream;
  Stream<List<MenuItemModel>> get menuItemsStream => _menuItemsSubject.stream;
  Stream<String?> get selectedCategoryStream => _selectedCategorySubject.stream;
  Stream<bool> get isLoadingStream => _isLoadingSubject.stream;
  Stream<String?> get errorStream => _errorSubject.stream;

  // Value getters
  String? get selectedCategory => _selectedCategorySubject.valueOrNull;
  List<MenuItemModel> get menuItems => _menuItemsSubject.valueOrNull ?? [];
  RestaurantModel? get restaurant => _restaurantSubject.valueOrNull;

  MenuController(this.repository);

  /// Initializes the menu by loading restaurant, categories, and items
  Future<void> init() async {
    _isLoadingSubject.add(true);
    _errorSubject.add(null);

    try {
      // Load all data in parallel
      final results = await Future.wait([
        repository.getRestaurant(),
        repository.getCategories(),
        repository.getMenu(),
      ]);

      _restaurantSubject.add(results[0] as RestaurantModel);
      _categoriesSubject.add(results[1] as List<CategoryModel>);
      _menuItemsSubject.add(results[2] as List<MenuItemModel>);

      // Select first category by default
      final categories = results[1] as List<CategoryModel>;
      if (categories.isNotEmpty) {
        _selectedCategorySubject.add(categories.first.id);
      }
    } catch (e) {
      _errorSubject.add('Erro ao carregar o cardápio: ${e.toString()}');
    } finally {
      _isLoadingSubject.add(false);
    }
  }

  /// Selects a category and filters menu items
  void selectCategory(String categoryId) {
    _selectedCategorySubject.add(categoryId);
  }

  /// Gets menu items filtered by selected category
  List<MenuItemModel> getFilteredItems() {
    final items = _menuItemsSubject.valueOrNull ?? [];
    final category = _selectedCategorySubject.valueOrNull;

    if (category == null) return items;

    return items.where((item) => item.categoryId == category).toList();
  }

  /// Refreshes the menu
  Future<void> refresh() async {
    await init();
  }

  void dispose() {
    _restaurantSubject.close();
    _categoriesSubject.close();
    _menuItemsSubject.close();
    _selectedCategorySubject.close();
    _isLoadingSubject.close();
    _errorSubject.close();
  }
}
