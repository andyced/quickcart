import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/order.dart';
import '../screens/order_detail_screen.dart';

class OrdersPanel extends StatefulWidget {
  const OrdersPanel({super.key});

  @override
  State<OrdersPanel> createState() => _OrdersPanelState();
}

class _OrdersPanelState extends State<OrdersPanel> {
  _Filter _filter = _Filter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().refreshOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFFFFF7FA);
    const bubblePink = Color(0xFFFFA7C4);
    const outline = Color(0xFFE9B7C9);

    final app = context.watch<AppState>();

    if (app.ordersLoading) {
      return const Center(
        child: SizedBox(height: 28, width: 28, child: CircularProgressIndicator(strokeWidth: 2.4)),
      );
    }
    if (app.ordersError != null) {
      return _StateMessage(
        icon: Icons.wifi_off_rounded,
        title: 'Error cargando pedidos',
        subtitle: app.ordersError!,
        actionLabel: 'Reintentar',
        onAction: () => context.read<AppState>().refreshOrders(),
      );
    }

    final orders = app.orders;
    final counts = <_Filter, int>{
      _Filter.pending: orders.where((o) => o.status == OrderStatus.pending).length,
      _Filter.preparing: orders.where((o) => o.status == OrderStatus.preparing).length,
      _Filter.ready: orders.where((o) => o.status == OrderStatus.ready).length,
      _Filter.cancelled: orders.where((o) => o.status == OrderStatus.cancelled).length,
    };
    counts[_Filter.all] = orders.length;

    final filtered = orders.where((o) {
      switch (_filter) {
        case _Filter.all: return true;
        case _Filter.pending: return o.status == OrderStatus.pending;
        case _Filter.preparing: return o.status == OrderStatus.preparing;
        case _Filter.ready: return o.status == OrderStatus.ready;
        case _Filter.cancelled: return o.status == OrderStatus.cancelled;
      }
    }).toList();

    return RefreshIndicator(
      color: bubblePink,
      onRefresh: () => context.read<AppState>().refreshOrders(),
      child: Container(
        color: surface,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: outline),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'Todos',
                      count: counts[_Filter.all] ?? 0,
                      selected: _filter == _Filter.all,
                      onTap: () => setState(() => _filter = _Filter.all),
                    ),
                    _FilterChip(
                      label: 'Pendiente',
                      count: counts[_Filter.pending] ?? 0,
                      selected: _filter == _Filter.pending,
                      onTap: () => setState(() => _filter = _Filter.pending),
                    ),
                    _FilterChip(
                      label: 'Preparando',
                      count: counts[_Filter.preparing] ?? 0,
                      selected: _filter == _Filter.preparing,
                      onTap: () => setState(() => _filter = _Filter.preparing),
                    ),
                    _FilterChip(
                      label: 'Listo',
                      count: counts[_Filter.ready] ?? 0,
                      selected: _filter == _Filter.ready,
                      onTap: () => setState(() => _filter = _Filter.ready),
                    ),
                    _FilterChip(
                      label: 'Cancelado',
                      count: counts[_Filter.cancelled] ?? 0,
                      selected: _filter == _Filter.cancelled,
                      onTap: () => setState(() => _filter = _Filter.cancelled),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            if (filtered.isEmpty)
              const _EmptyFiltered()
            else
              ...List.generate(filtered.length, (i) {
                final o = filtered[i];
                return Padding(
                  padding: EdgeInsets.only(bottom: i == filtered.length - 1 ? 0 : 12),
                  child: _OrderCard(order: o),
                );
              }),
          ],
        ),
      ),
    );
  }
}


enum _Filter { all, pending, preparing, ready, cancelled }

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const bubblePink = Color(0xFFFFA7C4);
    const outline = Color(0xFFE9B7C9);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: ChoiceChip(
        selected: selected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: TextStyle(fontWeight: selected ? FontWeight.w800 : FontWeight.w700)),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: selected ? Colors.white : Colors.black12,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('$count', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: selected ? bubblePink : Colors.black87)),
            ),
          ],
        ),
        selectedColor: const Color(0xFFFFE4EC),
        backgroundColor: Colors.white,
        side: BorderSide(color: selected ? bubblePink : outline),
        onSelected: (_) => onTap(),
      ),
    );
  }
}


class _OrderCard extends StatelessWidget {
  final Order order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final colors = _statusColors(order.status);
    final createdStr = _fmtDate(order.createdAt);

    return Card(
      elevation: 0,
      color: colors.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.cardBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: order.id)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: colors.bg,
                child: Icon(colors.icon, color: colors.fg, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Pedido #${order.id}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: colors.chipBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: colors.cardBorder),
                          ),
                          child: Text(
                            _statusLabel(order.status),
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: colors.chipFg),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(createdStr, style: const TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text('L ${order.total.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyFiltered extends StatelessWidget {
  const _EmptyFiltered();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE9B7C9)),
      ),
      child: const Column(
        children: [
          Icon(Icons.inbox_outlined, size: 44, color: Color(0xFFFFA7C4)),
          SizedBox(height: 8),
          Text('No hay pedidos para este filtro',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w800)),
          SizedBox(height: 6),
          Text('Prueba con otro estado o recarga.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
        ],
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
        const SizedBox(height: 100),
        Icon(icon, size: 56, color: bubblePink),
        const SizedBox(height: 12),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(subtitle!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
        ],
        const SizedBox(height: 12),
        Center(child: OutlinedButton(onPressed: onAction, child: Text(actionLabel))),
      ],
    );
  }
}

String _fmtDate(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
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


class StatusColors {
  final Color bg;         
  final Color fg;        
  final Color chipBg;    
  final Color chipFg;     
  final IconData icon;
  final Color cardBg;     
  final Color cardBorder; 
  const StatusColors({
    required this.bg,
    required this.fg,
    required this.chipBg,
    required this.chipFg,
    required this.icon,
    required this.cardBg,
    required this.cardBorder,
  });
}

StatusColors _statusColors(OrderStatus s) {
  const petalPink = Color(0xFFFFE4EC);
  const bubblePink = Color(0xFFFFA7C4);
  const mintBg = Color(0xFFE8F7F3);
  const petalMint = Color(0xFF7FDCCB);
  const redBg = Color(0xFFFFEFEF);
  const redBorder = Color(0xFFF3B6B6);
  const outline = Color(0xFFE9B7C9);

  switch (s) {
    case OrderStatus.pending:
      return StatusColors(
        bg: Colors.grey.shade200,
        fg: Colors.grey.shade700,
        chipBg: Colors.white,
        chipFg: Colors.black87,
        icon: Icons.schedule_rounded,
        cardBg: Colors.white,
        cardBorder: outline,
      );
    case OrderStatus.preparing:
      return const StatusColors(
        bg: Color(0xFFFFE4EC),
        fg: Color(0xFFE91E63),
        chipBg: mintBg,
        chipFg: Color(0xFF1B7F6D),
        icon: Icons.local_fire_department_rounded,
        cardBg: mintBg,
        cardBorder: petalMint,
      );
    case OrderStatus.ready:
      return const StatusColors(
        bg: petalPink,
        fg: Color(0xFFE91E63),
        chipBg: petalPink,
        chipFg: Color(0xFFE91E63),
        icon: Icons.check_rounded,
        cardBg: petalPink,
        cardBorder: bubblePink,
      );
    case OrderStatus.cancelled:
      return StatusColors(
        bg: Colors.red.shade100,
        fg: Colors.red.shade700,
        chipBg: redBg,
        chipFg: const Color(0xFF8A2E2E),
        icon: Icons.cancel_rounded,
        cardBg: redBg,
        cardBorder: redBorder,
      );
  }
}
