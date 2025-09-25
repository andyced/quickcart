import 'package:flutter/material.dart';
import '../models/product.dart';
import '../screens/product_detail_screen.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onAdd;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.product,
    this.onAdd,
    this.onTap,
  });

  String _absUrl(String url) {
    if (url.isEmpty) return '';
    if (url.startsWith('http')) return url;
    const origin = 'http://10.0.2.2:3000';
    return url.startsWith('/') ? '$origin$url' : '$origin/$url';
  }

  @override
  Widget build(BuildContext context) {
    const petal = Color(0xFFFFE4EC);
    const bubblePink = Color(0xFFFFA7C4);

    final img = (() {
      final first = (product.images.isNotEmpty ? product.images.first : '').trim();
      final fallback = ((product.imageUrl) ?? '').trim();
      return _absUrl(first.isNotEmpty ? first : fallback);
    })();
    final String? heroTag =
        product.id.trim().isEmpty ? null : 'product_${product.id}';

    Widget placeholder() => Container(
          color: petal,
          child: const Center(
            child: Icon(Icons.image_rounded, size: 40, color: Colors.black26),
          ),
        );

    void _defaultTap() {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailScreen(product: product),
        ),
      );
    }

    final imageWidget = img.isEmpty
        ? placeholder()
        : Image.network(
            img,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => placeholder(),
            loadingBuilder: (ctx, child, progress) {
              if (progress == null) return child;
              return placeholder();
            },
          );

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap ?? _defaultTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: heroTag == null
                      ? imageWidget
                      : Hero(tag: heroTag, child: imageWidget),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.description ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: const Color(0xFFE9B7C9)),
                          ),
                          child: Text(
                            'L ${product.price.toStringAsFixed(2)}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const Spacer(),
                        if (onAdd != null)
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: bubblePink,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              textStyle: const TextStyle(
                                  fontWeight: FontWeight.w800),
                            ),
                            onPressed: onAdd,
                            icon:
                                const Icon(Icons.add_shopping_cart_outlined),
                            label: const Text('Agregar'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
