import 'package:rxdart/rxdart.dart';
import '../../../menu/model/menu_item_model.dart';

class ProductDetailController {
  final _productSubject = BehaviorSubject<MenuItemModel?>();
  final _quantitySubject = BehaviorSubject<int>.seeded(1);
  final _selectedExtrasSubject = BehaviorSubject<Set<String>>.seeded({});

  Stream<MenuItemModel?> get productStream => _productSubject.stream;
  Stream<int> get quantityStream => _quantitySubject.stream;
  Stream<Set<String>> get selectedExtrasStream => _selectedExtrasSubject.stream;

  MenuItemModel? get product => _productSubject.valueOrNull;
  int get quantity => _quantitySubject.value;
  Set<String> get selectedExtras => _selectedExtrasSubject.value;

  void setProduct(MenuItemModel product) {
    _productSubject.add(product);
    _quantitySubject.add(1);
    _selectedExtrasSubject.add({});
  }

  void setQuantity(int value) {
    if (value >= 1 && value <= 99) {
      _quantitySubject.add(value);
    }
  }

  void incrementQuantity() {
    setQuantity(_quantitySubject.value + 1);
  }

  void decrementQuantity() {
    setQuantity(_quantitySubject.value - 1);
  }

  void toggleExtra(String extraId) {
    final current = Set<String>.from(_selectedExtrasSubject.value);
    if (current.contains(extraId)) {
      current.remove(extraId);
    } else {
      current.add(extraId);
    }
    _selectedExtrasSubject.add(current);
  }

  bool isExtraSelected(String extraId) {
    return _selectedExtrasSubject.value.contains(extraId);
  }

  /// Returns the selected ExtraOptionModel list
  List<ExtraOptionModel> getSelectedExtraModels() {
    final product = _productSubject.valueOrNull;
    if (product == null) return [];

    return product.extras
        .where((extra) => _selectedExtrasSubject.value.contains(extra.id))
        .toList();
  }

  /// Calculates total price with extras
  double get totalPrice {
    final product = _productSubject.valueOrNull;
    if (product == null) return 0;

    final extrasTotal = getSelectedExtraModels().fold<double>(
      0,
      (sum, extra) => sum + extra.price,
    );

    return (product.price + extrasTotal) * _quantitySubject.value;
  }

  void reset() {
    _quantitySubject.add(1);
    _selectedExtrasSubject.add({});
  }

  void dispose() {
    _productSubject.close();
    _quantitySubject.close();
    _selectedExtrasSubject.close();
  }
}
