import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'product_detail_screen.dart';
import 'store_select_screen.dart';

class StoreDetailScreen extends StatefulWidget {
  static const route = '/store-detail';

  final int storeId;
  final String storeName;

  const StoreDetailScreen({
    super.key,
    required this.storeId,
    required this.storeName,
  });

  @override
  State<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends State<StoreDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().loadProductsOnce();
    });
  }

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFFFFF7FA);
    const bubblePink = Color(0xFFFFA7C4);
    final app = context.watch<AppState>();

    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: surface,
        leading: IconButton(
          tooltip: 'Elegir otra tienda',
          icon: const Icon(Icons.arrow_back_rounded, size: 26),
          color: Colors.black87,
          onPressed: () {
            context.read<AppState>().clearSelectedStore();
            Navigator.pushReplacementNamed(context, StoreSelectScreen.route);
          },
        ),
        title: null,
        centerTitle: false,
        actionsIconTheme: const IconThemeData(size: 26),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_rounded, color: Colors.black87),
            tooltip: app.isLoggedIn ? 'Perfil' : 'Iniciar sesión',
            onPressed: () => Navigator.pushNamed(context, ProfileScreen.route),
          ),
          IconButton(
            icon: const Icon(Icons.receipt_long_rounded, color: Colors.black87),
            tooltip: 'Mis pedidos',
            onPressed: () => Navigator.pushNamed(context, OrdersScreen.route),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_bag_rounded, color: Colors.black87),
                tooltip: 'Carrito',
                onPressed: () => Navigator.pushNamed(context, CartScreen.route),
              ),
              if (app.cart.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: bubblePink,
                    child: Text(
                      app.cart.length.toString(),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Builder(
        builder: (_) {
          if (app.productsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (app.productsError != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Error cargando productos:\n${app.productsError}'),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: app.refreshProducts,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          if (app.products.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No hay productos disponibles.'),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: app.refreshProducts,
                    child: const Text('Actualizar'),
                  ),
                ],
              ),
            );
          }

          final products = app.products;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.pink.shade100,
                        child: const Icon(Icons.store, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.storeName,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            const Text('Personalizaciones y textiles'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (final p in products)
                ProductCard(
                  product: p,
                  onAdd: () => app.addToCart(p),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(product: p),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
