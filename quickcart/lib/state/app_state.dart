import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/user.dart';
import '../models/business.dart';
import '../services/api.dart';
import '../services/auth.dart';
import '../utils/constants.dart';

class AppState extends ChangeNotifier {
  final Api _api = Api();
  final AuthService _auth = AuthService();

  User? _current;
  User? get currentUser => _current;
  bool get isLoggedIn => _current != null;
  bool get isAdmin => _current?.role == UserRole.business;



  void clearSelectedStore() {
    _selectedStoreId = null;
    _selectedStoreName = null;
    notifyListeners();
  }

  bool get isOwnerSelectedStore {
    if (!isLoggedIn || !isAdmin) return false;
    return _current!.businessId == _selectedStoreId;
  }


  Future<void> loadSession() async {
    _current = await _auth.load();
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    final u = await _api.login(email: email, password: password);
    _current = u;
    await _auth.save(u);

    if (u.role == UserRole.business && u.businessId != null) {
      String storeName = 'Mi negocio';
      try {
        final b = await _api.fetchBusinessById(u.businessId!);
        storeName = b.name;
      } catch (_) {}
      _selectedStoreId = u.businessId;
      _selectedStoreName = storeName;
    }

    notifyListeners();
  }

  Future<void> signOut() async {
    _current = null;
    _selectedStoreId = null;
    _selectedStoreName = null;
    await _auth.clear();
    notifyListeners();
  }

  void setCurrentUser(User u) {
    _current = u;
    notifyListeners();
  }

  Future<void> deleteProfile() async {
    if (_current == null) throw Exception('No hay sesión activa');
    await _api.deleteUser(_current!.id);
    _current = null;
    _selectedStoreId = null;
    _selectedStoreName = null;
    await _auth.clear();
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    String? phone,
    String? address,
    String? password,
  }) async {
    if (_current == null) throw Exception('No hay sesión activa');

    final updated = await _api.updateUser(
      id: _current!.id,
      name: name,
      email: email,
      phone: phone,
      address: address,
      password: password,
      role: describeEnum(_current!.role),
      businessId: _current!.businessId,
    );

    _current = updated;
    await _auth.save(updated);
    notifyListeners();
  }



  Future<void> signUpCustomer({
    required String name,
    required String email,
    String? phone,
    String? address,
    String? password,
  }) async {
    final existing = await _api.findCustomerByEmail(email);
    final user = existing ?? await _api.createCustomer(
      name: name,
      email: email,
      phone: phone,
      address: address,
      password: password,
    );
    _current = user;
    await _auth.save(user);
    notifyListeners();
  }

  Future<void> signUpBusiness({
    required String ownerName,
    required String ownerEmail,
    String? ownerPhone,
    required String businessName,
    String? category,
    String? address,
    String? ownerPassword,
  }) async {
    final existing = await _api.findCustomerByEmail(ownerEmail);

    final baseUser = existing ?? await _api.createCustomer(
      name: ownerName,
      email: ownerEmail,
      phone: ownerPhone,
      address: null,
      password: ownerPassword,
    );

    if (existing != null &&
        ownerPassword != null &&
        ownerPassword.trim().length >= 6) {
      await _api.updateUser(
        id: baseUser.id,
        name: baseUser.name,
        email: baseUser.email,
        phone: ownerPhone ?? baseUser.phone,
        address: baseUser.address,
        password: ownerPassword,
        role: describeEnum(baseUser.role),
        businessId: baseUser.businessId,
      );
    }

    final bid = await _api.createBusiness(
      name: businessName,
      category: category,
      address: address,
    );

    final businessUser = User(
      id: baseUser.id,
      name: baseUser.name,
      email: baseUser.email,
      phone: ownerPhone ?? baseUser.phone,
      address: baseUser.address,
      role: UserRole.business,
      businessId: bid,
    );
    _current = businessUser;
    await _auth.save(businessUser);

    _selectedStoreId = bid;
    _selectedStoreName = businessName;

    await refreshBusinesses();

    notifyListeners();
  }



  int? _selectedStoreId;
  String? _selectedStoreName;

  int? get selectedStoreId => _selectedStoreId;
  String? get selectedStoreName => _selectedStoreName;

  Future<void> setSelectedStore({required int id, required String name}) async {
    _selectedStoreId = id;
    _selectedStoreName = name;
    notifyListeners();
  }

  Future<void> selectStoreAndLoad({required int id, required String name}) async {
    _selectedStoreId = id;
    _selectedStoreName = name;
    notifyListeners();
    await refreshProducts();
  }

  final List<Business> _businesses = [];
  bool _bizLoading = false;
  String? _bizError;

  List<Business> get businesses => List.unmodifiable(_businesses);
  bool get businessesLoading => _bizLoading;
  String? get businessesError => _bizError;

  Future<void> refreshBusinesses() async {
    _bizLoading = true;
    _bizError = null;
    notifyListeners();
    try {
      final list = await _api.fetchBusinesses();
      _businesses
        ..clear()
        ..addAll(list);
    } catch (e) {
      _bizError = e.toString();
    } finally {
      _bizLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateBusinessLogo(File file) async {
    if (!isAdmin || _current?.businessId == null) {
      throw Exception('No autorizado');
    }
    final url = await uploadImage(file);
    final b = await _api.updateBusiness(
      id: _current!.businessId!,
      imageUrl: url,
    );
    final ix = _businesses.indexWhere((x) => x.id == b.id);
    if (ix >= 0) {
      _businesses[ix] = b;
    }
    notifyListeners();
  }



  final List<Product> _products = [];
  bool _productsLoading = false;
  String? _productsError;

  List<Product> get products => List.unmodifiable(_products);
  bool get productsLoading => _productsLoading;
  String? get productsError => _productsError;

  Future<void> loadProductsOnce() async {
    if (_productsLoading || _products.isNotEmpty) return;
    await refreshProducts();
  }

  Future<void> refreshProducts() async {
    _productsLoading = true;
    _productsError = null;
    notifyListeners();
    try {
      final items = await _api.fetchProducts(businessId: _selectedStoreId);
      _products
        ..clear()
        ..addAll(items.where((p) => p.available));
    } catch (e) {
      _productsError = e.toString();
    } finally {
      _productsLoading = false;
      notifyListeners();
    }
  }


  Future<void> createProduct({
    required String name,
    required double price,
    String? description,
    List<String>? images,
  }) async {
    if (!isOwnerSelectedStore) {
      throw Exception('No autorizado');
    }
    if (name.trim().isEmpty) throw Exception('El nombre del producto es obligatorio');
    if (price.isNaN || price <= 0) throw Exception('El precio debe ser mayor a 0');

    final body = {
      'id_negocio': _selectedStoreId?.toString() ?? '0',
      'nombre': name.trim(),
      'descripcion': (description?.trim().isEmpty ?? true) ? '' : description!.trim(),
      'precio': price.toString(),
      'disponibilidad': '1',
      'categoria': '',
      'imagen_url': (images != null && images.isNotEmpty) ? images.first : '',
    };

    final url = Uri.parse('$kApiBaseUrl/productos');
    final res = await http.post(url, body: body);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('No se pudo crear el producto: ${res.statusCode} ${res.body}');
    }

    await refreshProducts();
  }

  Future<void> updateProduct({
    required String id,
    required String name,
    required double price,
    String? description,
    List<String>? images,
  }) async {
    if (!isOwnerSelectedStore) throw Exception('No autorizado');
    if (name.trim().isEmpty) throw Exception('El nombre del producto es obligatorio');
    if (price.isNaN || price <= 0) throw Exception('El precio debe ser mayor a 0');

    final body = {
      'nombre': name.trim(),
      'descripcion': (description?.trim().isEmpty ?? true) ? '' : description!.trim(),
      'precio': price.toString(),
      'disponibilidad': '1',
      'categoria': '',
      'imagen_url': (images != null && images.isNotEmpty) ? images.first : '',
    };

    final url = Uri.parse('$kApiBaseUrl/productos/$id');
    final res = await http.put(url, body: body);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('No se pudo actualizar: ${res.statusCode} ${res.body}');
    }

    await refreshProducts();
  }

  Future<void> deleteProduct(String id) async {
    if (!isOwnerSelectedStore) throw Exception('No autorizado');

    try {
      await _api.deleteProduct(id);
      _products.removeWhere((p) => p.id == id);
      notifyListeners();
    } catch (e) {
      final err = e.toString();
      if (err.contains('HTTP 500')) {
        final ix = _products.indexWhere((p) => p.id == id);
        final current = ix >= 0 ? _products[ix] : null;

        await _api.disableProduct(
          id,
          current: current,
          businessId: _selectedStoreId,
        );

        _products.removeWhere((p) => p.id == id);
        notifyListeners();
      } else {
        rethrow;
      }
    }
  }

  Future<String> uploadImage(File file) async {
    final uri = Uri.parse('$kApiBaseUrl/uploads');
    final req = http.MultipartRequest('POST', uri)
      ..files.add(await http.MultipartFile.fromPath('file', file.path));
    final res = await req.send();
    final body = await res.stream.bytesToString();

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final data = jsonDecode(body) as Map<String, dynamic>;
      final url = (data['url'] ?? data['secure_url'] ?? data['path'])?.toString();
      if (url == null || url.isEmpty) {
        throw Exception('Respuesta sin URL: $body');
      }
      return url;
    } else {
      throw Exception('HTTP ${res.statusCode}: $body');
    }
  }


  final List<CartItem> _cart = [];
  List<CartItem> get cart => List.unmodifiable(_cart);

  void addToCart(Product p) {
    final idx = _cart.indexWhere((e) => e.product.id == p.id);
    if (idx >= 0) {
      _cart[idx].quantity += 1;
    } else {
      _cart.add(CartItem(product: p));
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cart.removeWhere((e) => e.product.id == productId);
    notifyListeners();
  }

  void updateQty(String productId, int qty) {
    final idx = _cart.indexWhere((e) => e.product.id == productId);
    if (idx >= 0) {
      _cart[idx].quantity = qty.clamp(1, 99).toInt();
      notifyListeners();
    }
  }

  double get cartTotal => _cart.fold(0, (sum, it) => sum + it.total);

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }



  final List<Order> _orders = [];
  bool _ordersLoading = false;
  String? _ordersError;

  List<Order> get orders => List.unmodifiable(_orders);
  bool get ordersLoading => _ordersLoading;
  String? get ordersError => _ordersError;

  Future<void> refreshOrders() async {
    _ordersLoading = true;
    _ordersError = null;
    notifyListeners();
    try {
      if (!isLoggedIn) {
        _orders.clear();
      } else if (isAdmin) {
        final list = await _api.fetchOrders(businessId: _current!.businessId);
        _orders
          ..clear()
          ..addAll(list);
      } else {
        final list = await _api.fetchOrders(userId: _current!.id);
        _orders
          ..clear()
          ..addAll(list);
      }
    } catch (e) {
      _ordersError = e.toString();
    } finally {
      _ordersLoading = false;
      notifyListeners();
    }
  }

  Future<Order?> createOrder({
    required PaymentMethod paymentMethod,
    String? note,
  }) async {
    if (_cart.isEmpty) return null;
    if (!isLoggedIn) {
      throw Exception('Debes iniciar sesión para hacer un pedido');
    }
    if (_selectedStoreId == null) {
      throw Exception('Selecciona una tienda antes de comprar');
    }

    final saved = await _api.createOrder(
      items: _cart,
      paymentMethod: paymentMethod,
      note: note,
      idUsuario: _current!.id,
      idNegocio: _selectedStoreId!,
    );
    _orders.insert(0, saved);
    clearCart();
    return saved;
  }

  Future<void> reloadOrder(String id) async {
    try {
      final fresh = await _api.fetchOrder(id);
      final ix = _orders.indexWhere((o) => o.id == id);
      if (ix >= 0) {
        _orders[ix] = fresh;
      } else {
        _orders.insert(0, fresh);
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> updateOrderStatus(String id, OrderStatus next) async {
    final estado = switch (next) {
      OrderStatus.pending => 'pendiente',
      OrderStatus.preparing => 'preparando',
      OrderStatus.ready => 'listo',
      OrderStatus.cancelled => 'cancelado',
    };
    try {
      final updated = await _api.updateOrderStatus(id, estado);
      final ix = _orders.indexWhere((o) => o.id == id);
      if (ix >= 0) _orders[ix] = updated;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> acceptOrder(String orderId) async {
    final updated = await _api.updateOrderStatus(orderId, 'preparando');
    final ix = _orders.indexWhere((o) => o.id == orderId);
    if (ix >= 0) {
      _orders[ix] = updated;
    } else {
      _orders.insert(0, updated);
    }
    notifyListeners();
  }

  Future<void> rejectOrder(String orderId) async {
    final updated = await _api.updateOrderStatus(orderId, 'cancelado');
    final ix = _orders.indexWhere((o) => o.id == orderId);
    if (ix >= 0) {
      _orders[ix] = updated;
    } else {
      _orders.insert(0, updated);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }
}
