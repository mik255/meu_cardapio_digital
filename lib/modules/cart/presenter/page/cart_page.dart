import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import '../controller/cart_controller.dart';
import '../components/cart_item_card.dart';
import '../../model/cart_model.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final CartController controller = Modular.get<CartController>();

  // Controllers
  final _cepController = TextEditingController();
  final _streetController = TextEditingController();
  final _numberController = TextEditingController();
  final _neighborhoodController = TextEditingController();
  final _complementController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Sync logic would be here if needed, but for now we initialize empty
    // or from existing cart address if persisting
    final currentAddress = controller.cart.address;
    _cepController.text = currentAddress.cep;
    _streetController.text = currentAddress.street;
    _numberController.text = currentAddress.number;
    _neighborhoodController.text = currentAddress.neighborhood;
    _complementController.text = currentAddress.complement;
    _phoneController.text = currentAddress.phone;

    // Listen to changes to update fields (e.g. from ViaCEP)
    controller.cartStream.listen((cart) {
      if (mounted) {
        if (_streetController.text != cart.address.street) {
          _streetController.text = cart.address.street;
        }
        if (_neighborhoodController.text != cart.address.neighborhood) {
          _neighborhoodController.text = cart.address.neighborhood;
        }
      }
    });
  }

  @override
  void dispose() {
    _cepController.dispose();
    _streetController.dispose();
    _numberController.dispose();
    _neighborhoodController.dispose();
    _complementController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Resumo do Pedido',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
          onPressed: () => Modular.to.pop(),
        ),
      ),
      body: StreamBuilder<CartModel>(
        stream: controller.cartStream,
        builder: (context, snapshot) {
          final cart = snapshot.data ?? CartModel();

          if (cart.isEmpty) {
            return _buildEmptyState(theme);
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Items List
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Text(
                    'Seus Itens',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ...cart.items.map((item) => CartItemCard(item: item)),

                // Divider
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  child: Container(
                    height: 1,
                    color: Colors.black.withValues(alpha: 0.1),
                  ),
                ),

                // Delivery Address Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Endereço de Entrega',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // CEP Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              label: 'CEP',
                              controller: _cepController,
                              keyboardType: TextInputType.number,
                              onChanged: (v) =>
                                  controller.updateAddressField(cep: v),
                            ),
                          ),
                          const SizedBox(width: 12),
                          StreamBuilder<bool>(
                            stream: controller.isLoadingStream,
                            builder: (context, loadingSnap) {
                              final loading = loadingSnap.data == true;
                              return SizedBox(
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: loading
                                      ? null
                                      : () {
                                          FocusScope.of(context).unfocus();
                                          controller.fetchAddressByCep(
                                            _cepController.text,
                                          );
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: theme.colorScheme.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: loading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.search,
                                          color: Colors.white,
                                        ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Street
                      _buildTextField(
                        label: 'Rua',
                        controller: _streetController,
                        onChanged: (v) =>
                            controller.updateAddressField(street: v),
                      ),
                      const SizedBox(height: 12),

                      // Number & Neighborhood
                      Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: _buildTextField(
                              label: 'Número',
                              controller: _numberController,
                              keyboardType: TextInputType.number,
                              onChanged: (v) =>
                                  controller.updateAddressField(number: v),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: _buildTextField(
                              label: 'Bairro',
                              controller: _neighborhoodController,
                              onChanged: (v) => controller.updateAddressField(
                                neighborhood: v,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Complement
                      _buildTextField(
                        label: 'Complemento (Opcional)',
                        controller: _complementController,
                        onChanged: (v) =>
                            controller.updateAddressField(complement: v),
                      ),
                      const SizedBox(height: 12),

                      // Phone
                      _buildTextField(
                        label: 'Telefone / WhatsApp',
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        onChanged: (v) =>
                            controller.updateAddressField(phone: v),
                      ),
                    ],
                  ),
                ),

                // Divider
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  child: Container(
                    height: 1,
                    color: Colors.black.withValues(alpha: 0.1),
                  ),
                ),

                // Payment Method
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Forma de Pagamento',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildPaymentOption(
                        cart,
                        PaymentMethod.creditCard,
                        'Cartão de Crédito',
                        Icons.credit_card,
                      ),
                      _buildPaymentOption(
                        cart,
                        PaymentMethod.debitCard,
                        'Cartão de Débito',
                        Icons.credit_card_outlined,
                      ),
                      _buildPaymentOption(
                        cart,
                        PaymentMethod.money,
                        'Dinheiro',
                        Icons.money,
                      ),
                      _buildPaymentOption(
                        cart,
                        PaymentMethod.pix,
                        'PIX',
                        Icons.qr_code,
                      ),
                    ],
                  ),
                ),

                // Summary Values
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.05),
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildSummaryRow(context, 'Subtotal', cart.subtotal),
                        const SizedBox(height: 8),
                        _buildSummaryRow(
                          context,
                          'Taxa de Entrega',
                          cart.deliveryFee,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(),
                        ),
                        _buildSummaryRow(
                          context,
                          'Total',
                          cart.total,
                          isTotal: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: StreamBuilder<CartModel>(
        stream: controller.cartStream,
        builder: (context, snapshot) {
          final cart = snapshot.data;
          if (cart == null || cart.isEmpty) return const SizedBox.shrink();

          final isValid = cart.address.isValid;

          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: isValid
                      ? () => controller.sendOrderToWhatsApp()
                      : () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Preencha os dados de endereço e telefone',
                              ),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isValid
                        ? const Color(0xFF25D366)
                        : Colors.grey, // WhatsApp Green
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        'Enviar Pedido no WhatsApp',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    required Function(String) onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.grey.withValues(alpha: 0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }

  Widget _buildPaymentOption(
    CartModel cart,
    PaymentMethod method,
    String label,
    IconData icon,
  ) {
    final isSelected = cart.paymentMethod == method;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => controller.updatePaymentMethod(method),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : Colors.grey.withValues(alpha: 0.2),
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
            color: isSelected
                ? theme.colorScheme.primary.withValues(alpha: 0.05)
                : Colors.transparent,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? theme.colorScheme.primary : Colors.grey,
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    double value, {
    bool isTotal = false,
  }) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                )
              : theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
        ),
        Text(
          'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}',
          style: isTotal
              ? theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                )
              : theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 64,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text('Seu carrinho está vazio', style: theme.textTheme.titleLarge),
          const SizedBox(height: 24),
          SizedBox(
            width: 200,
            child: ElevatedButton(
              onPressed: () => Modular.to.pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Ver Cardápio'),
            ),
          ),
        ],
      ),
    );
  }
}
