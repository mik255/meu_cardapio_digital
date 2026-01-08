import '../../menu/model/menu_item_model.dart';

enum PaymentMethod { creditCard, debitCard, money, pix }

class AddressModel {
  final String cep;
  final String street;
  final String number;
  final String neighborhood;
  final String complement;
  final String phone;

  const AddressModel({
    this.cep = '',
    this.street = '',
    this.number = '',
    this.neighborhood = '',
    this.complement = '',
    this.phone = '',
  });

  AddressModel copyWith({
    String? cep,
    String? street,
    String? number,
    String? neighborhood,
    String? complement,
    String? phone,
  }) {
    return AddressModel(
      cep: cep ?? this.cep,
      street: street ?? this.street,
      number: number ?? this.number,
      neighborhood: neighborhood ?? this.neighborhood,
      complement: complement ?? this.complement,
      phone: phone ?? this.phone,
    );
  }

  bool get isValid =>
      street.isNotEmpty &&
      number.isNotEmpty &&
      neighborhood.isNotEmpty &&
      phone.isNotEmpty;

  String get formatted =>
      '$street, $number - $neighborhood ${complement.isNotEmpty ? "($complement)" : ""}';
}

class CartItemModel {
  final String id;
  final MenuItemModel product;
  final int quantity;
  final List<ExtraOptionModel> selectedExtras;

  CartItemModel({
    required this.id,
    required this.product,
    required this.quantity,
    this.selectedExtras = const [],
  });

  /// Total price including extras
  double get totalPrice {
    final extrasTotal = selectedExtras.fold<double>(
      0,
      (sum, extra) => sum + extra.price,
    );
    return (product.price + extrasTotal) * quantity;
  }

  /// Unit price including extras
  double get unitPrice {
    final extrasTotal = selectedExtras.fold<double>(
      0,
      (sum, extra) => sum + extra.price,
    );
    return product.price + extrasTotal;
  }

  CartItemModel copyWith({
    String? id,
    MenuItemModel? product,
    int? quantity,
    List<ExtraOptionModel>? selectedExtras,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      selectedExtras: selectedExtras ?? this.selectedExtras,
    );
  }
}

class CartModel {
  final List<CartItemModel> items;
  final double deliveryFee;
  final AddressModel address;
  final PaymentMethod paymentMethod;

  CartModel({
    this.items = const [],
    this.deliveryFee = 5.00,
    this.address = const AddressModel(),
    this.paymentMethod = PaymentMethod.creditCard,
  });

  /// Subtotal of all items
  double get subtotal {
    return items.fold<double>(0, (sum, item) => sum + item.totalPrice);
  }

  /// Total including delivery
  double get total {
    return subtotal + deliveryFee;
  }

  /// Total item count
  int get itemCount {
    return items.fold<int>(0, (sum, item) => sum + item.quantity);
  }

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;

  CartModel copyWith({
    List<CartItemModel>? items,
    double? deliveryFee,
    AddressModel? address,
    PaymentMethod? paymentMethod,
  }) {
    return CartModel(
      items: items ?? this.items,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      address: address ?? this.address,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}
