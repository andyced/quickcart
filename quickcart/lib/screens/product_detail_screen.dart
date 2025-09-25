import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../state/app_state.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFFFFF7FA);
    const petal = Color(0xFFFFE4EC);
    const bubblePink = Color(0xFFFFA7C4);
    const outline = Color(0xFFE9B7C9);

    final p = widget.product;
    final String img = (p.images.isNotEmpty ? p.images.first : (p.imageUrl ?? ''))
        .trim();

    Widget _placeholder() => Container(
          color: petal,
          child: const Center(
            child: Icon(Icons.image_rounded, size: 48, color: Colors.black26),
          ),
        );

    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        title: Text(
          p.name.isEmpty ? 'Producto ${p.id}' : p.name,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: surface,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Hero(
                tag: 'product_${p.id}',
                child: img.isEmpty
                    ? _placeholder()
                    : Image.network(
                        img,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholder(),
                        loadingBuilder: (ctx, child, progress) {
                          if (progress == null) return child;
                          return _placeholder();
                        },
                      ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            p.name.isEmpty ? 'Producto ${p.id}' : p.name,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          if ((p.description ?? '').isNotEmpty)
            Text(
              p.description!,
              style: const TextStyle(color: Colors.black87),
            ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: outline),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                const Text('Cantidad',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                _QtyPill(
                  value: _qty,
                  onMinus: _qty > 1 ? () => setState(() => _qty--) : null,
                  onPlus: () => setState(() => _qty++),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Precio',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: outline),
                ),
                child: Text(
                  'L ${p.price.toStringAsFixed(2)} c/u',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ],
      ),

      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: outline),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total',
                      style: TextStyle(fontSize: 12, color: Colors.black54)),
                  Text(
                    'L ${(p.price * _qty).toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const Spacer(),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: bubblePink,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  textStyle:
                      const TextStyle(fontWeight: FontWeight.w800),
                ),
                onPressed: () {
                  final app = context.read<AppState>();
                  app.addToCart(p);
                  if (_qty > 1) {
                    app.updateQty(p.id, _qty);
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Producto agregado al carrito')),
                    );
                    Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.add_shopping_cart_rounded),
                label: const Text('Agregar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _QtyPill extends StatelessWidget {
  final int value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  const _QtyPill({required this.value, this.onMinus, this.onPlus});

  @override
  Widget build(BuildContext context) {
    const petal = Color(0xFFFFE4EC);
    return Container(
      decoration: BoxDecoration(
        color: petal,
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onMinus,
            icon: const Icon(Icons.remove_rounded),
          ),
          Text(value.toString(),
              style: const TextStyle(fontWeight: FontWeight.w800)),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onPlus,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
