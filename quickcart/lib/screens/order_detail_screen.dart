import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/order.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().reloadOrder(widget.orderId);
    });
  }

  Order? _getOrder(AppState app) {
    final ix = app.orders.indexWhere((o) => o.id == widget.orderId);
    return ix >= 0 ? app.orders[ix] : null;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final order = _getOrder(app);

    return Scaffold(
      appBar: AppBar(title: Text('Pedido #${widget.orderId}')),
      body: order == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => context.read<AppState>().reloadOrder(widget.orderId),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _StatusHeader(order: order),

                  const SizedBox(height: 12),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFE9B7C9)),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.event),
                          title: const Text('Fecha'),
                          subtitle: Text(_fmtDate(order.createdAt)),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.payment),
                          title: const Text('Método de pago'),
                          subtitle: Text(
                            order.paymentMethod == PaymentMethod.cash
                                ? 'Efectivo'
                                : 'Transferencia',
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.attach_money),
                          title: const Text('Total'),
                          trailing: Text(
                            'L ${order.total.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                        if (order.customerNote != null &&
                            order.customerNote!.trim().isNotEmpty) ...[
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.note_alt_outlined),
                            title: const Text('Nota'),
                            subtitle: Text(order.customerNote!),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFE9B7C9)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const ListTile(title: Text('Productos')),
                        const Divider(height: 1),
                        if (order.items.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: Text('Este pedido no tiene items.'),
                          )
                        else
                          ...order.items.map((it) {
                            final p = it.product;
                            return Column(
                              children: [
                                ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.pink.shade100,
                                    child: const Icon(Icons.shopping_bag),
                                  ),
                                  title: Text(
                                    p.name.isEmpty ? 'Producto ${p.id}' : p.name,
                                  ),
                                  subtitle: Text(
                                    'L ${p.price.toStringAsFixed(2)} x ${it.quantity}',
                                  ),
                                  trailing: Text(
                                    'L ${(p.price * it.quantity).toStringAsFixed(2)}',
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                ),
                                const Divider(height: 1),
                              ],
                            );
                          }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      floatingActionButton:
          (order == null || !app.isAdmin) ? null : _buildActionButtons(context, app, order),
    );
  }

  Widget? _buildActionButtons(BuildContext context, AppState app, Order order) {
    final OrderStatus? next = switch (order.status) {
      OrderStatus.pending => OrderStatus.preparing,
      OrderStatus.preparing => OrderStatus.ready,
      OrderStatus.ready || OrderStatus.cancelled => null,
    };

    final bool canReject =
        order.status == OrderStatus.pending || order.status == OrderStatus.preparing;

    if (next == null && !canReject) return null;

    final String nextLabel = switch (next) {
      OrderStatus.preparing => 'Aceptar',
      OrderStatus.ready => 'Marcar listo',
      _ => 'Avanzar',
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (canReject)
          FloatingActionButton.extended(
            heroTag: 'reject_${order.id}',
            onPressed: () async {
              await app.rejectOrder(order.id);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pedido rechazado')),
              );
              await app.reloadOrder(order.id);
              if (mounted) setState(() {});
            },
            backgroundColor: Colors.red.shade400,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.cancel_outlined),
            label: const Text('Rechazar'),
          ),
        if (canReject && next != null) const SizedBox(width: 12),
        if (next != null)
          FloatingActionButton.extended(
            heroTag: 'advance_${order.id}',
            onPressed: () async {
              await app.updateOrderStatus(order.id, next);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Estado actualizado: $nextLabel')),
              );
              await app.reloadOrder(order.id);
              if (mounted) setState(() {});
            },
            icon: const Icon(Icons.fast_forward),
            label: Text(nextLabel),
          ),
      ],
    );
  }

  String _fmtDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
  }
}

class _StatusHeader extends StatelessWidget {
  final Order order;
  const _StatusHeader({required this.order});

  @override
  Widget build(BuildContext context) {
    final st = _statusStyle(order.status);

    return Card(
      color: st.cardBg,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: st.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: st.iconBg,
                  child: Icon(st.icon, color: st.iconFg, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Estado del pedido',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: st.chipBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: st.cardBorder),
                  ),
                  child: Text(
                    _statusLabel(order.status),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: st.chipFg,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Timeline(
              status: order.status,
              activeColor: st.progress,
              inactiveColor: st.progress.withOpacity(.25),
              labelColor: Colors.black87,
            ),
          ],
        ),
      ),
    );
  }
}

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

class _StatusStyle {
  final Color cardBg;
  final Color cardBorder;
  final Color chipBg;
  final Color chipFg;
  final Color iconBg;
  final Color iconFg;
  final Color progress;
  final IconData icon;
  const _StatusStyle({
    required this.cardBg,
    required this.cardBorder,
    required this.chipBg,
    required this.chipFg,
    required this.iconBg,
    required this.iconFg,
    required this.progress,
    required this.icon,
  });
}

_StatusStyle _statusStyle(OrderStatus s) {
  const petalPink = Color(0xFFFFE4EC);
  const bubblePink = Color(0xFFFFA7C4);
  const mintBg = Color(0xFFE8F7F3);
  const petalMint = Color(0xFF7FDCCB);
  const redBg = Color(0xFFFFEFEF);
  const redBorder = Color(0xFFF3B6B6);
  const outline = Color(0xFFE9B7C9);

  switch (s) {
    case OrderStatus.ready:
      return const _StatusStyle(
        cardBg: petalPink,
        cardBorder: bubblePink,
        chipBg: petalPink,
        chipFg: Color(0xFFE91E63),
        iconBg: petalPink,
        iconFg: Color(0xFFE91E63),
        progress: Color(0xFFE91E63),
        icon: Icons.check_rounded,
      );
    case OrderStatus.preparing:
      return const _StatusStyle(
        cardBg: mintBg,
        cardBorder: petalMint,
        chipBg: mintBg,
        chipFg: Color(0xFF1B7F6D),
        iconBg: mintBg,
        iconFg: Color(0xFF1B7F6D),
        progress: Color(0xFF1B7F6D),
        icon: Icons.local_fire_department_rounded,
      );
    case OrderStatus.cancelled:
      return _StatusStyle(
        cardBg: redBg,
        cardBorder: redBorder,
        chipBg: redBg,
        chipFg: const Color(0xFF8A2E2E),
        iconBg: Colors.red.shade100,
        iconFg: Colors.red.shade700,
        progress: Colors.red.shade600,
        icon: Icons.cancel_rounded,
      );
    case OrderStatus.pending:
    default:
      return _StatusStyle(
        cardBg: Colors.white,
        cardBorder: outline,
        chipBg: Colors.white,
        chipFg: Colors.black87,
        iconBg: Colors.grey.shade200,
        iconFg: Colors.grey.shade800,
        progress: Colors.grey.shade700,
        icon: Icons.schedule_rounded,
      );
  }
}

class _Timeline extends StatelessWidget {
  final OrderStatus status;
  final Color activeColor;
  final Color inactiveColor;
  final Color labelColor;
  const _Timeline({
    required this.status,
    required this.activeColor,
    required this.inactiveColor,
    required this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    final step = switch (status) {
      OrderStatus.pending => 0,
      OrderStatus.preparing => 1,
      OrderStatus.ready => 2,
      OrderStatus.cancelled => 0,
    };

    return Row(
      children: [
        for (int i = 0; i < 3; i++)
          Expanded(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: i <= step ? activeColor : inactiveColor,
                  child: Icon(
                    i == 0
                        ? Icons.schedule
                        : i == 1
                            ? Icons.local_fire_department
                            : Icons.check,
                    size: 16,
                    color: i <= step ? Colors.white : Colors.black54,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  const ['Pendiente', 'Preparando', 'Listo'][i],
                  style: TextStyle(fontSize: 12, color: labelColor),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
