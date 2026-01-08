import 'package:rxdart/rxdart.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../model/cart_model.dart';
import '../../../menu/model/menu_item_model.dart';

class CartController {
  final _cartSubject = BehaviorSubject<CartModel>.seeded(CartModel());

  // Loading state for address fetch
  final _isLoadingSubject = BehaviorSubject<bool>.seeded(false);

  Stream<CartModel> get cartStream => _cartSubject.stream;
  Stream<bool> get isLoadingStream => _isLoadingSubject.stream;

  CartModel get cart => _cartSubject.value;

  /// Adds an item to the cart
  void addItem(
    MenuItemModel product, {
    int quantity = 1,
    List<ExtraOptionModel>? extras,
  }) {
    final currentCart = _cartSubject.value;
    final existingIndex = currentCart.items.indexWhere(
      (item) =>
          item.product.id == product.id &&
          _extrasMatch(item.selectedExtras, extras ?? []),
    );

    List<CartItemModel> updatedItems;

    if (existingIndex >= 0) {
      // Update existing item quantity
      updatedItems = List.from(currentCart.items);
      final existingItem = updatedItems[existingIndex];
      updatedItems[existingIndex] = existingItem.copyWith(
        quantity: existingItem.quantity + quantity,
      );
    } else {
      // Add new item
      final newItem = CartItemModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        product: product,
        quantity: quantity,
        selectedExtras: extras ?? [],
      );
      updatedItems = [...currentCart.items, newItem];
    }

    _cartSubject.add(currentCart.copyWith(items: updatedItems));
  }

  /// Updates item quantity
  void updateQuantity(String itemId, int quantity) {
    final currentCart = _cartSubject.value;
    final updatedItems = currentCart.items.map((item) {
      if (item.id == itemId) {
        return item.copyWith(quantity: quantity);
      }
      return item;
    }).toList();

    _cartSubject.add(currentCart.copyWith(items: updatedItems));
  }

  /// Removes an item from the cart
  void removeItem(String itemId) {
    final currentCart = _cartSubject.value;
    final updatedItems = currentCart.items
        .where((item) => item.id != itemId)
        .toList();
    _cartSubject.add(currentCart.copyWith(items: updatedItems));
  }

  /// Clears the cart
  void clear() {
    _cartSubject.add(CartModel());
  }

  /// Updates full address
  void updateAddress(AddressModel address) {
    final currentCart = _cartSubject.value;
    _cartSubject.add(currentCart.copyWith(address: address));
  }

  /// Updates field by field
  void updateAddressField({
    String? cep,
    String? street,
    String? number,
    String? neighborhood,
    String? complement,
    String? phone,
  }) {
    final currentCart = _cartSubject.value;
    final newAddress = currentCart.address.copyWith(
      cep: cep,
      street: street,
      number: number,
      neighborhood: neighborhood,
      complement: complement,
      phone: phone,
    );
    _cartSubject.add(currentCart.copyWith(address: newAddress));
  }

  /// Updates Payment Method
  void updatePaymentMethod(PaymentMethod method) {
    final currentCart = _cartSubject.value;
    _cartSubject.add(currentCart.copyWith(paymentMethod: method));
  }

  /// Fetches Address from VIACEP
  Future<void> fetchAddressByCep(String cep) async {
    final cleanCep = cep.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanCep.length != 8) return;

    _isLoadingSubject.add(true);
    try {
      final response = await Dio().get(
        'https://viacep.com.br/ws/$cleanCep/json/',
      );
      if (response.data != null && !response.data.containsKey('erro')) {
        final data = response.data;
        updateAddressField(
          street: data['logradouro'],
          neighborhood: data['bairro'],
          cep: cleanCep, // Ensure stored clean or formatted
        );
      }
    } catch (e) {
      print('Error fetching address: $e');
    } finally {
      _isLoadingSubject.add(false);
    }
  }

  /// Sends order to WhatsApp
  Future<void> sendOrderToWhatsApp() async {
    final cart = _cartSubject.value;
    final phone = '5511999999999'; // Restaurant phone number

    final buffer = StringBuffer();
    buffer.writeln('*Novo Pedido!*');
    buffer.writeln('----------------');

    for (final item in cart.items) {
      buffer.writeln('${item.quantity}x ${item.product.name}');
      if (item.selectedExtras.isNotEmpty) {
        final extras = item.selectedExtras.map((e) => '+ ${e.name}').join(', ');
        buffer.writeln('  _${extras}_');
      }
      buffer.writeln('  R\$ ${item.totalPrice.toStringAsFixed(2)}');
      buffer.writeln('');
    }

    buffer.writeln('----------------');
    buffer.writeln('*Endereço de Entrega:*');
    buffer.writeln('${cart.address.street}, ${cart.address.number}');
    buffer.writeln(cart.address.neighborhood);
    if (cart.address.complement.isNotEmpty) {
      buffer.writeln('Comp: ${cart.address.complement}');
    }
    buffer.writeln('CEP: ${cart.address.cep}');
    buffer.writeln('Tel: ${cart.address.phone}');

    buffer.writeln('');
    buffer.writeln('*Pagamento:* ${_getPaymentMethodName(cart.paymentMethod)}');
    buffer.writeln('');
    buffer.writeln('*Total: R\$ ${cart.total.toStringAsFixed(2)}*');

    final message = Uri.encodeComponent(buffer.toString());
    final url = 'https://wa.me/$phone?text=$message';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      clear();
    } else {
      print('Could not launch WhatsApp');
    }
  }

  String _getPaymentMethodName(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.creditCard:
        return 'Cartão de Crédito';
      case PaymentMethod.debitCard:
        return 'Cartão de Débito';
      case PaymentMethod.money:
        return 'Dinheiro';
      case PaymentMethod.pix:
        return 'PIX';
    }
  }

  /// Checks if extras list match
  bool _extrasMatch(List<ExtraOptionModel> a, List<ExtraOptionModel> b) {
    if (a.length != b.length) return false;
    final aIds = a.map((e) => e.id).toSet();
    final bIds = b.map((e) => e.id).toSet();
    return aIds.containsAll(bIds) && bIds.containsAll(aIds);
  }

  void dispose() {
    _cartSubject.close();
    _isLoadingSubject.close();
  }
}
