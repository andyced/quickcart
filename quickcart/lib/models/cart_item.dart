import 'product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get total => product.price * quantity;

  Map<String, dynamic> toJson() => {
        'product': {
          'id': product.id,
          'id_producto': int.tryParse(product.id),
          'name': product.name,
          'nombre': product.name,
          'description': product.description,
          'descripcion': product.description,
          'price': product.price,
          'precio': product.price,
          'images': product.images,
          'imagenes': product.images,
          'imageUrl': product.imageUrl,
          'disponibilidad': product.available ? 1 : 0,
        },
        'quantity': quantity,
      };

  factory CartItem.fromJson(Map<String, dynamic> j) {
    final prodMap = (j['product'] is Map)
        ? Map<String, dynamic>.from(j['product'] as Map)
        : <String, dynamic>{};

    String _pickId(Map m) {
      final v = m['id'] ?? m['id_producto'] ?? m['_id'] ?? '';
      return v?.toString() ?? '';
    }

    String _pickStr(Map m, String a, [String? b]) {
      final v = m[a] ?? (b != null ? m[b] : null) ?? '';
      return v?.toString() ?? '';
    }

    double _pickPrice(Map m) {
      final v = m['price'] ?? m['precio'] ?? 0;
      if (v is num) return v.toDouble();
      return double.tryParse('$v') ?? 0;
    }

    List<String> _pickImages(Map m) {
      final raw = m['images'] ?? m['imagenes'] ?? const [];
      if (raw is List) {
        return raw
            .where((e) => e != null)
            .map((e) => e.toString())
            .toList(growable: false);
      }
      return const [];
    }

    final p = Product(
      id: _pickId(prodMap),
      name: _pickStr(prodMap, 'name', 'nombre'),
      description: _pickStr(prodMap, 'description', 'descripcion').isEmpty
          ? null
          : _pickStr(prodMap, 'description', 'descripcion'),
      price: _pickPrice(prodMap),
      available: (prodMap['disponibilidad'] is num)
          ? (prodMap['disponibilidad'] as num) != 0
          : (prodMap['available'] == true),
      images: _pickImages(prodMap),
      imageUrl: prodMap['imageUrl']?.toString() ??
          prodMap['imagen_url']?.toString(),
    );

    final qty = (j['quantity'] is num)
        ? (j['quantity'] as num).toInt()
        : int.tryParse('${j['quantity']}') ?? 1;

    return CartItem(product: p, quantity: qty);
  }
}
