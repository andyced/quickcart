import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/store_header.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'store_select_screen.dart';
import 'business_products_screen.dart';
import '../widgets/orders_panel.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  static const route = '/home';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final app = context.read<AppState>();
      if (app.selectedStoreId == null) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, StoreSelectScreen.route);
        }
        return;
      }
      await app.loadSession();
      if (app.isOwnerSelectedStore) {
        await app.refreshOrders();
      } else {
        await app.refreshProducts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFFFFF7FA);
    const bubblePink = Color(0xFFFFA7C4);

    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppState>();

    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: surface,
        leading: IconButton(
          tooltip: 'Elegir otra tienda',
          icon: const Icon(Icons.arrow_back_rounded, size: 26),
          color: cs.primary,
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
            icon: const Icon(Icons.person_rounded),
            color: cs.tertiary,
            tooltip: app.isLoggedIn ? 'Perfil' : 'Iniciar sesión',
            onPressed: () => Navigator.pushNamed(context, ProfileScreen.route),
          ),
          if (app.isOwnerSelectedStore) ...[
            IconButton(
              icon: const Icon(Icons.settings_rounded),
              color: cs.secondary,
              tooltip: 'Administrar productos',
              onPressed: () =>
                  Navigator.pushNamed(context, BusinessProductsScreen.route),
            ),
          ] else ...[
            IconButton(
              icon: const Icon(Icons.receipt_long_rounded),
              color: cs.secondary,
              tooltip: 'Mis pedidos',
              onPressed: () => Navigator.pushNamed(context, OrdersScreen.route),
            ),
        
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_bag_rounded),
                  color: cs.primary,
                  tooltip: 'Carrito',
                  onPressed: () => Navigator.pushNamed(context, CartScreen.route),
                ),
                if (app.cart.isNotEmpty)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        app.cart.length.toString(),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(width: 4),
        ],
      ),
      body: Builder(
        builder: (_) {
          if (app.isOwnerSelectedStore) {
            return const OrdersPanel();
          }

          if (app.productsLoading) {
            return const Center(
              child: SizedBox(
                height: 28,
                width: 28,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
            );
          }
          if (app.productsError != null) {
            return _StateMessage(
              icon: Icons.wifi_off_rounded,
              title: 'Error cargando productos',
              subtitle: app.productsError!,
              actionLabel: 'Reintentar',
              onAction: () => context.read<AppState>().refreshProducts(),
            );
          }
          if (app.products.isEmpty) {
            return _StateMessage(
              icon: Icons.inventory_2_outlined,
              title: 'No hay productos disponibles',
              subtitle: 'Desliza hacia abajo para actualizar.',
              actionLabel: 'Actualizar',
              onAction: () => context.read<AppState>().refreshProducts(),
            );
          }

          return RefreshIndicator(
            color: bubblePink,
            onRefresh: () async => context.read<AppState>().refreshProducts(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.white, surface],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(.03),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: StoreHeader(),
                  ),
                ),
                const SizedBox(height: 12),
                for (final p in app.products)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ProductCard(
                      product: p,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ProductDetailScreen(product: p),
                          ),
                        );
                      },
                      onAdd: () => context.read<AppState>().addToCart(p),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StateMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String actionLabel;
  final VoidCallback onAction;
  const _StateMessage({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    const bubblePink = Color(0xFFFFA7C4);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 80),
        Icon(icon, size: 56, color: bubblePink),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
        ],
        const SizedBox(height: 12),
        Center(
          child: OutlinedButton(
            onPressed: onAction,
            child: Text(actionLabel),
          ),
        ),
      ],
    );
  }
}
