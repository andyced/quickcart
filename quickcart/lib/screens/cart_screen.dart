import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/cart_summary.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  static const route = '/cart';
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFFFFF7FA);
    const petal = Color(0xFFFFE4EC);
    const bubblePink = Color(0xFFFFA7C4);

    final app = context.watch<AppState>();

    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: surface,
        title: const Text('Carrito', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: app.cart.isEmpty
          ? const _EmptyState()
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    itemCount: app.cart.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final item = app.cart[i];
                      final img = (item.product.images.isNotEmpty
                              ? item.product.images.first
                              : (item.product.imageUrl ?? ''))
                          .trim();

                      Widget thumb() => ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              width: 64,
                              height: 64,
                              color: petal,
                              child: img.isEmpty
                                  ? const Icon(Icons.image_not_supported_rounded)
                                  : Image.network(
                                      img,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.image_not_supported_rounded),
                                    ),
                            ),
                          );

                      return Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              thumb(),
                              const SizedBox(width: 12),

                              
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 15.5, fontWeight: FontWeight.w800),
                                    ),
                                    const SizedBox(height: 4),
                                    Text('L ${item.product.price.toStringAsFixed(2)} c/u',
                                        style: const TextStyle(color: Colors.black54)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),

                             
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  _QtyStepper(
                                    quantity: item.quantity,
                                    onDec: () => context
                                        .read<AppState>()
                                        .updateQty(item.product.id, item.quantity - 1),
                                    onInc: () => context
                                        .read<AppState>()
                                        .updateQty(item.product.id, item.quantity + 1),
                                  ),
                                  const SizedBox(height: 8),
                                  IconButton(
                                    tooltip: 'Eliminar',
                                    onPressed: () => context
                                        .read<AppState>()
                                        .removeFromCart(item.product.id),
                                    icon: const Icon(Icons.delete_outline_rounded),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                CartSummary(
                  total: app.cartTotal,
                  onCheckout: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                  ),
                ),
              ],
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    const bubblePink = Color(0xFFFFA7C4);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.shopping_cart_outlined, size: 56, color: bubblePink),
          SizedBox(height: 10),
          Text('Tu carrito está vacío',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          SizedBox(height: 6),
          Text('Agrega productos para continuar ✨',
              style: TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onDec;
  final VoidCallback onInc;
  const _QtyStepper({required this.quantity, required this.onDec, required this.onInc});

  @override
  Widget build(BuildContext context) {
    const outline = Color(0xFFE9B7C9);
    const bubblePink = Color(0xFFFFA7C4);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: outline),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onDec,
            icon: const Icon(Icons.remove_rounded),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              quantity.toString(),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onInc,
            icon: const Icon(Icons.add_rounded),
          ),
          Container(
            height: 28,
            width: 6,
            decoration: BoxDecoration(
              color: bubblePink,
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.only(right: 6),
          ),
        ],
      ),
    );
  }
}
