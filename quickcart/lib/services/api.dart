import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../models/user.dart';
import '../models/product.dart';
import '../models/order.dart';
import '../models/cart_item.dart';
import '../models/business.dart';

class Api {
  static const String base = 'http://10.0.2.2:3000/api';

  final http.Client _client;
  Api({http.Client? client}) : _client = client ?? http.Client();

  void dispose() => _client.close();

  Uri _u(String path) => Uri.parse('$base$path');
  Uri _uq(String path, Map<String, String>? qp) {
    final uri = Uri.parse('$base$path');
    return (qp == null || qp.isEmpty) ? uri : uri.replace(queryParameters: qp);
  }


  String get _origin {
    final b = Uri.parse(base); // http://10.0.2.2:3000/api
    return '${b.scheme}://${b.host}${b.hasPort ? ':${b.port}' : ''}';
  }


  String _abs(String? url) {
    if (url == null) return '';
    final u = url.trim();
    if (u.isEmpty) return '';
    if (u.startsWith('http://') || u.startsWith('https://')) return u;
    if (u.startsWith('/')) return '$_origin$u';
    return '$_origin/$u';
  }


  Map<String, dynamic> _normalizeBusinessJson(Map<String, dynamic> src) {
    final m = Map<String, dynamic>.from(src);
    final candidates = [
      'imagen_url',
      'logo_url',
      'imageUrl',
      'imagen',
      'foto',
    ];

    String? raw;
    for (final k in candidates) {
      final v = m[k];
      if (v != null && v.toString().trim().isNotEmpty) {
        raw = v.toString();
        break;
      }
    }
    if (raw != null) {
      final abs = _abs(raw);
      m['imagen_url'] = abs;
      m['imageUrl'] = abs;
      m['logo_url'] = abs;
    }
    return m;
  }

  String _pmToEs(PaymentMethod m) =>
      m == PaymentMethod.bankTransfer ? 'transferencia' : 'efectivo';

  T _okOrThrow<T>(http.Response res, T Function(dynamic json) parser) {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final body = res.body.isEmpty ? null : jsonDecode(res.body);
      return parser(body);
    }
    try {
      final body = jsonDecode(res.body);
      final detail =
          (body is Map && (body['detail'] != null || body['error'] != null))
              ? ' - ${body['detail'] ?? body['error']}'
              : '';
      throw Exception('HTTP ${res.statusCode}$detail');
    } catch (_) {
      throw Exception('HTTP ${res.statusCode}');
    }
  }


  Map<String, dynamic> _normalizeProduct(Map source) {
    final disp = source['disponibilidad'];
    final imageUrlRaw = (source['imagen_url'] ?? source['imageUrl'])?.toString();

    bool available;
    if (disp is num) {
      available = disp == 1;
    } else {
      final s = '${disp ?? ''}'.toLowerCase();
      available = ['1', 'true', 'si', 'sí', 'yes'].contains(s);
    }

    final priceRaw = source['precio'] ?? source['price'];
    final price = (priceRaw is num)
        ? priceRaw.toDouble()
        : double.tryParse('${priceRaw ?? 0}') ?? 0.0;

    final List<String> images = <String>[];
    if (source['imagenes'] is List) {
      for (final e in (source['imagenes'] as List)) {
        if (e == null) continue;
        images.add(_abs(e.toString()));
      }
    }
    final imageUrlAbs = _abs(imageUrlRaw);
    if (images.isEmpty && imageUrlAbs.isNotEmpty) {
      images.add(imageUrlAbs);
    }

    return {
      'id': '${source['id_producto'] ?? source['id'] ?? ''}',
      'name': source['nombre']?.toString() ?? source['name']?.toString() ?? '',
      'description': source['descripcion']?.toString(),
      'price': price,
      'available': available,
      'category': source['categoria']?.toString(),
      'imageUrl': imageUrlAbs,
      'images': images,
    };
  }


  Product _productFromNormalized(Map<String, dynamic> m) {
    double _toDouble(dynamic v) =>
        (v is num) ? v.toDouble() : double.tryParse('${v ?? 0}') ?? 0.0;

    final imgs = (m['images'] is List)
        ? (m['images'] as List).map((e) => e.toString()).toList()
        : const <String>[];

    return Product(
      id: (m['id'] ?? '').toString(),
      name: (m['name'] ?? '').toString(),
      description: (m['description'] == null || '${m['description']}'.isEmpty)
          ? null
          : m['description'].toString(),
      price: _toDouble(m['price']),
      available: (m['available'] == true) ||
          (m['available'] is num && (m['available'] as num) != 0),
      images: imgs,
      imageUrl: (m['imageUrl'] ?? '').toString(),
    );
  }


  Future<User> login({
    required String email,
    required String password,
  }) async {
    final res = await _client
        .post(
          _u('/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));

    return _okOrThrow(res, (data) {
      final map = (data is Map)
          ? (data['data'] is Map ? data['data'] : data)
          : <String, dynamic>{};
      return User.fromJson(Map<String, dynamic>.from(map as Map));
    });
  }

  Future<User?> findCustomerByEmail(String email) async {
    final q = Uri.encodeQueryComponent(email);
    final res = await _client
        .get(_u('/usuarios?buscar=$q'))
        .timeout(const Duration(seconds: 15));

    return _okOrThrow(res, (data) {
      final list = (data is List)
          ? data
          : (data is Map && data['data'] is List)
              ? data['data']
              : const [];

      final match = (list as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .firstWhere(
            (m) {
              final em = (m['email'] ?? m['correo'] ?? '')
                  .toString()
                  .toLowerCase()
                  .trim();
              return em == email.toLowerCase().trim();
            },
            orElse: () => const {},
          );

      if (match.isEmpty) return null;
      return User.fromJson(match);
    });
  }

  Future<User> createCustomer({
    required String name,
    required String email,
    String? phone,
    String? address,
    String? password,
  }) async {
    final payload = <String, dynamic>{
      'nombre': name,
      'email': email,
      if (phone != null) 'telefono': phone,
      if (address != null) 'direccion': address,
      if (password != null && password.length >= 6) 'password': password,
      'rol': 'customer',
    };

    final res = await _client
        .post(
          _u('/usuarios'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 15));

    return _okOrThrow(res, (data) {
      final map = (data is Map) ? data : (data?['data'] ?? <String, dynamic>{});
      return User.fromJson(Map<String, dynamic>.from(map as Map));
    });
  }

  Future<User> updateUser({
    required int id,
    required String name,
    required String email,
    String? phone,
    String? address,
    String? password,
    String? role,
    int? businessId,
  }) async {
    final payload = <String, dynamic>{
      'nombre': name,
      'email': email,
      if (phone != null) 'telefono': phone,
      if (address != null) 'direccion': address,
      if (password != null && password.length >= 6) 'password': password,
      if (role != null) 'rol': role,
      if (businessId != null) 'id_negocio': businessId,
    };

    final res = await _client
        .put(
          _u('/usuarios/$id'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 15));

    return _okOrThrow(res, (data) {
      final map = (data is Map) ? data : (data?['data'] ?? <String, dynamic>{});
      return User.fromJson(Map<String, dynamic>.from(map as Map));
    });
  }

  Future<void> deleteUser(int id) async {
    final res = await _client
        .delete(_u('/usuarios/$id'))
        .timeout(const Duration(seconds: 15));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      try {
        final body = jsonDecode(res.body);
        final detail =
            (body is Map && (body['detail'] != null || body['error'] != null))
                ? ' - ${body['detail'] ?? body['error']}'
                : '';
        throw Exception('Error eliminando usuario: HTTP ${res.statusCode}$detail');
      } catch (_) {
        throw Exception('Error eliminando usuario: HTTP ${res.statusCode}');
      }
    }
  }


  Future<int> createBusiness({
    required String name,
    String? category,
    String? address,
    String? openHour,
    String? closeHour,
    double? rating,
  }) async {
    final payload = <String, dynamic>{
      'nombre': name,
      if (category != null) 'categoria': category,
      if (address != null) 'direccion': address,
      if (openHour != null) 'horario_apertura': openHour,
      if (closeHour != null) 'horario_cierre': closeHour,
      if (rating != null) 'calificacion': rating,
    };

    final res = await _client
        .post(
          _u('/negocios'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 15));

    return _okOrThrow(res, (data) {
      final map = (data is Map) ? data : (data?['data'] ?? <String, dynamic>{});
      final m = Map<String, dynamic>.from(map as Map);
      if (m['id_negocio'] is int) return m['id_negocio'] as int;
      if (m['id'] is int) return m['id'] as int;
      if (m['_id'] != null) return int.parse('${m['_id']}');
      throw Exception('No se encontró el id del negocio en la respuesta');
    });
  }

  Future<List<Business>> fetchBusinesses() async {
    final res = await _client
        .get(_u('/negocios'))
        .timeout(const Duration(seconds: 15));

    return _okOrThrow(res, (data) {
      final raw = (data is List)
          ? data
          : (data is Map ? (data['data'] ?? data['items'] ?? []) : []);
      final list = (raw is List) ? raw : const [];
      return list.whereType<Map>().map((e) {
        final norm = _normalizeBusinessJson(Map<String, dynamic>.from(e));
        return Business.fromJson(norm);
      }).toList();
    });
  }

  Future<Business> fetchBusinessById(int id) async {
    final res = await _client
        .get(_u('/negocios/$id'))
        .timeout(const Duration(seconds: 15));

    return _okOrThrow(res, (data) {
      final map = (data is Map) ? data : (data?['data'] ?? <String, dynamic>{});
      final norm = _normalizeBusinessJson(Map<String, dynamic>.from(map as Map));
      return Business.fromJson(norm);
    });
  }

  Future<Business> updateBusiness({
    required int id,
    String? name,
    String? category,
    String? address,
    String? openingHour,
    String? closingHour,
    String? imageUrl,
  }) async {
    final formPayload = <String, String>{
      if (name != null) 'nombre': name,
      if (category != null) 'categoria': category,
      if (address != null) 'direccion': address,
      if (openingHour != null) 'horario_apertura': openingHour,
      if (closingHour != null) 'horario_cierre': closingHour,
      if (imageUrl != null) 'imagen_url': _abs(imageUrl),
    };

    http.Response res =
        await _client.put(_u('/negocios/$id'), body: formPayload).timeout(
              const Duration(seconds: 15),
            );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      final jsonPayload = <String, dynamic>{
        if (name != null) 'nombre': name,
        if (category != null) 'categoria': category,
        if (address != null) 'direccion': address,
        if (openingHour != null) 'horario_apertura': openingHour,
        if (closingHour != null) 'horario_cierre': closingHour,
        if (imageUrl != null) 'logo_url': _abs(imageUrl),
      };

      res = await _client
          .put(
            _u('/negocios/$id'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(jsonPayload),
          )
          .timeout(const Duration(seconds: 15));
    }

    return _okOrThrow(res, (data) {
      final map = (data is Map) ? data : (data?['data'] ?? <String, dynamic>{});
      final norm = _normalizeBusinessJson(Map<String, dynamic>.from(map as Map));
      return Business.fromJson(norm);
    });
  }


  Future<List<Product>> fetchProducts({int? businessId}) async {
    final uri = (businessId == null)
        ? _u('/productos')
        : _u('/productos?negocio=$businessId');

    final res = await _client.get(uri).timeout(const Duration(seconds: 15));

    return _okOrThrow(res, (data) {
      final list = (data is List)
          ? data
          : (data is Map ? (data['data'] ?? data['items'] ?? []) : []);
      return (list as List)
          .whereType<Map>()
          .map((e) => _productFromNormalized(
                _normalizeProduct(Map<String, dynamic>.from(e)),
              ))
          .toList();
    });
  }

  Future<Product> fetchProduct(String id) async {
    final res =
        await _client.get(_u('/productos/$id')).timeout(const Duration(seconds: 15));
    return _okOrThrow(res, (data) {
      final map = (data is Map) ? data : (data?['data'] ?? <String, dynamic>{});
      return _productFromNormalized(
          _normalizeProduct(Map<String, dynamic>.from(map as Map)));
    });
  }

  Future<Product> createProduct({
    required int businessId,
    required String name,
    required double price,
    String? description,
    List<String>? images,
    String? category,
  }) async {
    final payload = <String, dynamic>{
      'id_negocio': businessId,
      'nombre': name,
      'precio': price,
      'disponibilidad': 1,
      if (description != null && description.trim().isNotEmpty)
        'descripcion': description.trim(),
      if (category != null && category.trim().isNotEmpty)
        'categoria': category.trim(),
      'imagen_url':
          (images != null && images.isNotEmpty) ? _abs(images.first) : null,
    };

    final res = await _client
        .post(
          _u('/productos'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 15));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      return _okOrThrow(res, (_) => throw Exception('Error creando producto'));
    }

    dynamic data;
    try {
      data = res.body.isEmpty ? {} : jsonDecode(res.body);
    } catch (_) {
      return Product(
        id: '',
        name: name,
        description: description,
        price: price,
        available: true,
        images: images?.map(_abs).toList() ?? const [],
        imageUrl: (images != null && images.isNotEmpty) ? _abs(images.first) : '',
      );
    }

    final idVal = (data is Map)
        ? (data['id'] ?? data['id_producto'] ?? data['_id'])
        : null;
    if (idVal != null && '$idVal'.isNotEmpty) {
      return await fetchProduct('$idVal');
    }

    if (data is Map && (data['producto'] is Map || data['data'] is Map)) {
      final raw = Map<String, dynamic>.from(
          (data['producto'] ?? data['data']) as Map);
      return _productFromNormalized(_normalizeProduct(raw));
    }

    return Product(
      id: '',
      name: name,
      description: description,
      price: price,
      available: true,
      images: images?.map(_abs).toList() ?? const [],
      imageUrl: (images != null && images.isNotEmpty) ? _abs(images.first) : '',
    );
  }

  Future<Product> updateProduct({
    required String id,
    int? businessId,
    required String name,
    required double price,
    String? description,
    List<String>? images,
    String? category,
    bool? available,
  }) async {
    final pid = int.tryParse(id);
    if (pid == null) {
      throw Exception('ID de producto no numérico: "$id"');
    }

    final payload = <String, dynamic>{
      'nombre': name,
      'precio': price,
      if (description != null) 'descripcion': description,
      if (category != null) 'categoria': category,
      if (available != null) 'disponibilidad': available ? 1 : 0,
      if (businessId != null) 'id_negocio': businessId,
      'imagen_url':
          (images != null && images.isNotEmpty) ? _abs(images.first) : null,
    };

    final res = await _client
        .put(
          _u('/productos/$pid'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 15));

    _okOrThrow(res, (_) => true);
    return await fetchProduct(id);
  }

  Future<void> deleteProduct(String id) async {
    final pid = int.tryParse(id);
    if (pid == null) {
      throw Exception('ID de producto no numérico: "$id"');
    }

    final url = _u('/productos/$pid');
    final res = await _client.delete(url).timeout(const Duration(seconds: 15));

    if (res.statusCode >= 200 && res.statusCode < 300) return;

    try {
      final body = jsonDecode(res.body);
      final detail =
          (body is Map && (body['detail'] != null || body['error'] != null))
              ? ' - ${body['detail'] ?? body['error']}'
              : '';
      throw Exception('Error eliminando producto: HTTP ${res.statusCode}$detail');
    } catch (_) {
      throw Exception('Error eliminando producto: HTTP ${res.statusCode}');
    }
  }

  Future<void> disableProduct(
    String id, {
    Product? current,
    int? businessId,
  }) async {
    final pid = int.tryParse(id);
    if (pid == null) {
      throw Exception('ID de producto no numérico: "$id"');
    }

    final patch = await _client
        .patch(_u('/productos/$pid/disable'))
        .timeout(const Duration(seconds: 15));
    if (patch.statusCode >= 200 && patch.statusCode < 300) return;
    final put = await _client
        .put(
          _u('/productos/$pid'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'disponibilidad': 0}),
        )
        .timeout(const Duration(seconds: 15));
    if (put.statusCode >= 200 && put.statusCode < 300) return;

    if (current != null) {
      final full = await _client
          .put(
            _u('/productos/$pid'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'nombre': current.name,
              'precio': current.price,
              'descripcion': current.description,
              'categoria': null,
              'disponibilidad': 0,
              if (businessId != null) 'id_negocio': businessId,
              'imagen_url': (current.images.isNotEmpty
                  ? _abs(current.images.first)
                  : _abs(current.imageUrl)),
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (full.statusCode >= 200 && full.statusCode < 300) return;
    }

    throw Exception('No se pudo desactivar el producto');
  }


  Future<String> uploadImage(File file) async {
    Future<http.Response> _sendTo(Uri url) async {
      final req = http.MultipartRequest('POST', url)
        ..files.add(await http.MultipartFile.fromPath('file', file.path));
      final streamed = await req.send();
      return http.Response.fromStream(streamed);
    }

    http.Response res;
    res = await _sendTo(_u('/uploads'));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final body = jsonDecode(res.body);
      final raw = (body is Map)
          ? (body['url'] ??
              (body['data'] is Map ? body['data']['url'] : null) ??
              body['secure_url'] ??
              body['path'])
          : null;
      if (raw == null) throw Exception('Respuesta de upload sin URL');
      return _abs(raw.toString());
    }
    res = await _sendTo(_u('/upload'));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final body = jsonDecode(res.body);
      final raw = (body is Map)
          ? (body['url'] ??
              (body['data'] is Map ? body['data']['url'] : null) ??
              body['secure_url'] ??
              body['path'])
          : null;
      if (raw == null) throw Exception('Respuesta de upload sin URL');
      return _abs(raw.toString());
    }

    throw Exception('Error subiendo imagen: ${res.statusCode} ${res.body}');
  }


  Future<Order> createOrder({
    required List<CartItem> items,
    required PaymentMethod paymentMethod,
    String? note,
    required int idUsuario,
    required int idNegocio,
  }) async {
    final itemsPayload = items.map((e) {
      final pid = int.tryParse(e.product.id);
      if (pid == null) {
        throw Exception('Producto con id no numérico: ${e.product.id}');
      }
      return {'id_producto': pid, 'cantidad': e.quantity};
    }).toList();

    final payload = <String, dynamic>{
      'id_usuario': idUsuario,
      'id_negocio': idNegocio,
      'estado': 'pendiente',
      'metodo_pago': _pmToEs(paymentMethod),
      if (note != null && note.trim().isNotEmpty) 'nota': note.trim(),
      'items': itemsPayload,
    };

    final res = await _client
        .post(
          _u('/pedidos'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 20));

    return _okOrThrow(res, (data) {
      final map = (data is Map) ? data : (data?['data'] ?? <String, dynamic>{});
      return Order.fromJson(Map<String, dynamic>.from(map as Map));
    });
  }

  Future<List<Order>> fetchOrders({
    int? userId,
    int? businessId,
    String? status,
    int? page,
    int? limit,
  }) async {
    final qp = <String, String>{};
    if (userId != null) qp['id_usuario'] = '$userId';
    if (businessId != null) qp['id_negocio'] = '$businessId';
    if (status != null && status.trim().isNotEmpty) qp['estado'] = status.trim();
    if (page != null) qp['page'] = '$page';
    if (limit != null) qp['limit'] = '$limit';

    final res =
        await _client.get(_uq('/pedidos', qp)).timeout(const Duration(seconds: 15));

    return _okOrThrow(res, (data) {
      final list =
          (data is List) ? data : (data?['data'] ?? data?['items'] ?? []);
      return (list as List)
          .whereType<Map>()
          .map((e) => Order.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    });
  }

  Future<Order> fetchOrder(String id) async {
    final res =
        await _client.get(_u('/pedidos/$id')).timeout(const Duration(seconds: 15));
    return _okOrThrow(res, (data) {
      final map = (data is Map) ? data : (data?['data'] ?? <String, dynamic>{});
      return Order.fromJson(Map<String, dynamic>.from(map as Map));
    });
  }

  Future<Order> updateOrderStatus(String id, String estado) async {
    final res = await _client
        .patch(
          _u('/pedidos/$id/estado'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'estado': estado}),
        )
        .timeout(const Duration(seconds: 15));

    return _okOrThrow(res, (data) {
      final map = (data is Map) ? data : (data?['data'] ?? <String, dynamic>{});
      return Order.fromJson(Map<String, dynamic>.from(map as Map));
    });
  }
}
