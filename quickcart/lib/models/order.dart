import 'cart_item.dart';
import 'product.dart';

enum OrderStatus { pending, preparing, ready, cancelled }
enum PaymentMethod { cash, bankTransfer }

OrderStatus _statusFromEs(String s) {
  switch (s.toLowerCase().trim()) {
    case 'preparando':
    case 'aceptado': 
      return OrderStatus.preparing;
    case 'listo':
      return OrderStatus.ready;
    case 'cancelado':
    case 'rechazado':
      return OrderStatus.cancelled;
    case 'pendiente':
    default:
      return OrderStatus.pending;
  }
}

String _statusToEs(OrderStatus s) {
  switch (s) {
    case OrderStatus.preparing:
      return 'preparando';
    case OrderStatus.ready:
      return 'listo';
    case OrderStatus.cancelled:
      return 'cancelado'; 
    case OrderStatus.pending:
    default:
      return 'pendiente';
  }
}

PaymentMethod _pmFromEs(String s) =>
    s.toLowerCase() == 'transferencia' ? PaymentMethod.bankTransfer : PaymentMethod.cash;

String _pmToEs(PaymentMethod m) =>
    m == PaymentMethod.bankTransfer ? 'transferencia' : 'efectivo';

class Order {
  final String id;
  final List<CartItem> items;
  final DateTime createdAt;
  OrderStatus status;
  final PaymentMethod paymentMethod;
  final String? customerNote;
  final double? totalFromServer;

  Order({
    required this.id,
    required this.items,
    required this.createdAt,
    required this.status,
    required this.paymentMethod,
    this.customerNote,
    this.totalFromServer,
  });

  double get total => totalFromServer ?? items.fold(0, (sum, it) => sum + it.total);

  Map<String, dynamic> toJsonForApi({
    required int idUsuario,
    required int idNegocio,
  }) =>
      {
        'id_usuario': idUsuario,
        'id_negocio': idNegocio,
        'estado': _statusToEs(OrderStatus.pending),
        'metodo_pago': _pmToEs(paymentMethod),
        if (customerNote != null && customerNote!.trim().isNotEmpty) 'nota': customerNote!.trim(),
        'items': items
            .map((e) => {
                  'id_producto': int.tryParse(e.product.id) ?? e.product.id,
                  'cantidad': e.quantity,
                })
            .toList(),
      };

  factory Order.fromJson(Map<String, dynamic> j) {
    double toDouble(dynamic v) {
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v) ?? 0.0;
      return 0.0;
    }

    final itemsJson = (j['items'] is List) ? j['items'] as List : const [];
    final parsedItems = itemsJson.map((it) {
      final m = Map<String, dynamic>.from(it as Map);
      final idProd = (m['id_producto'] ?? '').toString();
      final nombre = (m['producto_nombre'] ?? m['nombre'] ?? '').toString();
      final precio = toDouble(m['precio_unitario'] ?? m['precio']);
      final cant = (m['cantidad'] is num)
          ? (m['cantidad'] as num).toInt()
          : int.tryParse('${m['cantidad']}') ?? 1;

      final fallbackImg = 'https://picsum.photos/seed/$idProd/600/400';

      return CartItem(
        product: Product(
          id: idProd,
          name: nombre.isEmpty ? 'Producto $idProd' : nombre,
          description: '',
          price: precio,
          available: true,
          
          imageUrl: fallbackImg,
        ),
        quantity: cant,
      );
    }).toList();

    final totalVal = j['total'];
    final totalNum = (totalVal is String)
        ? double.tryParse(totalVal)
        : (totalVal is num ? totalVal.toDouble() : null);

    final fecha = (j['fecha_pedido']?.toString() ?? '');
    final created = DateTime.tryParse(fecha) ?? DateTime.now();

    return Order(
      id: (j['id_pedido'] ?? j['id'] ?? '').toString(),
      items: parsedItems,
      createdAt: created,
      status: _statusFromEs((j['estado'] ?? 'pendiente').toString()),
      paymentMethod: _pmFromEs((j['metodo_pago'] ?? 'efectivo').toString()),
      customerNote: j['nota']?.toString(),
      totalFromServer: totalNum,
    );
  }
}
