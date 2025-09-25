import 'dart:convert';

class Product {
  final String id;
  final int? businessId;
  final String name;
  final String? description;
  final double price;
  final bool available;
  final String? category;
  final String? imageUrl;

  final List<String> images;

  Product({
    required this.id,
    required this.name,
    required this.price,
    this.businessId,
    this.description,
    this.available = true,
    this.category,
    this.imageUrl,
    List<String>? images,
  }) : images = images ?? (imageUrl != null && imageUrl!.isNotEmpty ? [imageUrl!] : []);

  
  String? get primaryImage {
    if (images.isNotEmpty) return images.first;
    return imageUrl;
  }

  factory Product.fromApi(Map<String, dynamic> json) {
    final precio = json['precio'];
    final disp = json['disponibilidad'];

    return Product(
      id: '${json['id_producto'] ?? json['id'] ?? ''}',
      businessId: json['id_negocio'] is int ? json['id_negocio'] as int
                 : int.tryParse('${json['id_negocio'] ?? ''}'),
      name: '${json['nombre'] ?? ''}',
      description: json['descripcion']?.toString(),
      price: (precio is num) ? precio.toDouble() : double.tryParse('${precio ?? 0}') ?? 0,
      available: (disp is num) ? disp == 1 : ['1','true','si','sí'].contains('${disp}'.toLowerCase()),
      category: json['categoria']?.toString(),
      imageUrl: json['imagen_url']?.toString(),
    );
  }


  Map<String, dynamic> toApi() {
    return {
      'id_negocio': businessId,
      'nombre': name,
      'descripcion': description,
      'precio': price,
      'disponibilidad': available ? 1 : 0,
      'categoria': category,
      'imagen_url': (images.isNotEmpty ? images.first : imageUrl),
    };
  }
}
