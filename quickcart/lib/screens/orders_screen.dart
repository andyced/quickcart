import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/order.dart';

class OrdersScreen extends StatefulWidget {
  static const route = '/orders';
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().refreshOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pedidos'),
      ),
      body: Builder(
        builder: (_) {
          if (app.ordersLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (app.ordersError != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Error: ${app.ordersError}'),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => context.read<AppState>().refreshOrders(),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          if (app.orders.isEmpty) {
            return const Center(child: Text('No hay pedidos aún.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: app.orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final o = app.orders[i];
              return _OrderTile(order: o, isAdminView: app.isAdmin);
            },
          );
        },
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final Order order;
  final bool isAdminView;
  const _OrderTile({required this.order, required this.isAdminView});

  String _statusLabel(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:
        return 'Pendiente';
      case OrderStatus.preparing:
        return 'Preparando';
      case OrderStatus.ready:
        return 'Listo';
      case OrderStatus.cancelled:
        return 'Cancelado';
    }
  }

  _CardStyle _styleFor(OrderStatus s) {
    const petalPink = Color(0xFFFFE4EC); 
    const bubblePink = Color(0xFFFFA7C4); 
    const mintBg = Color(0xFFE8F7F3);    
    const petalMint = Color(0xFF7FDCCB);  
    const redBg = Color(0xFFFFEFEF);      
    const redBorder = Color(0xFFF3B6B6);  
    const outline = Color(0xFFE9B7C9);    

    switch (s) {
      case OrderStatus.ready:
        return const _CardStyle(bg: petalPink, border: bubblePink, chipBg: petalPink, chipFg: Color(0xFFE91E63));
      case OrderStatus.preparing:
        return const _CardStyle(bg: mintBg, border: petalMint, chipBg: mintBg, chipFg: Color(0xFF1B7F6D));
      case OrderStatus.cancelled:
        return const _CardStyle(bg: redBg, border: redBorder, chipBg: redBg, chipFg: Color(0xFF8A2E2E));
      case OrderStatus.pending:
      default:
        return const _CardStyle(bg: Colors.white, border: outline, chipBg: Colors.white, chipFg: Colors.black87);
    }
  }

  @override
  Widget build(BuildContext context) {
    final createdStr = order.createdAt.toLocal().toString().split('.').first;
    final totalStr = order.total.toStringAsFixed(2);
    final st = _styleFor(order.status);

    return Card(
      color: st.bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: st.border),
      ),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Pedido #${order.id}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: st.chipBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: st.border),
                  ),
                  child: Text(
                    _statusLabel(order.status),
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: st.chipFg),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('Creado: $createdStr'),
            const SizedBox(height: 4),
            Text('Total: L $totalStr',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),

            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: order.items
                  .map((it) => Chip(
                        label: Text('${it.product.name} x${it.quantity}'),
                        visualDensity: VisualDensity.compact,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 8),

            if (isAdminView) _buildAdminActions(context, order),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminActions(BuildContext context, Order o) {
    final app = context.read<AppState>();

    if (o.status == OrderStatus.pending) {
      return Row(
        children: [
          OutlinedButton.icon(
            icon: const Icon(Icons.close),
            label: const Text('Rechazar'),
            onPressed: () async {
              await app.rejectOrder(o.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pedido rechazado')),
                );
              }
            },
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            icon: const Icon(Icons.check),
            label: const Text('Aceptar'),
            onPressed: () async {
              await app.acceptOrder(o.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pedido aceptado')),
                );
              }
            },
          ),
        ],
      );
    }

    if (o.status == OrderStatus.preparing) {
      return Align(
        alignment: Alignment.centerRight,
        child: FilledButton.icon(
          icon: const Icon(Icons.done_all),
          label: const Text('Marcar listo'),
          onPressed: () async {
            await app.updateOrderStatus(o.id, OrderStatus.ready);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pedido listo')),
              );
            }
          },
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _CardStyle {
  final Color bg;
  final Color border;
  final Color chipBg;
  final Color chipFg;
  const _CardStyle({
    required this.bg,
    required this.border,
    required this.chipBg,
    required this.chipFg,
  });
}
