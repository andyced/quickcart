class Business {
  final int id;
  final String name;
  final String? category;
  final String? address;
  final String? openingHour;
  final String? closingHour;
  final String imageUrl;

  const Business({
    required this.id,
    required this.name,
    this.category,
    this.address,
    this.openingHour,
    this.closingHour,
    this.imageUrl = '',
  });

  factory Business.fromJson(Map<String, dynamic> json) {
    final rawId = json['id_negocio'] ?? json['id'] ?? json['_id'];
    final parsedId = (rawId is int) ? rawId : int.tryParse('$rawId') ?? 0;

    final name = (json['nombre'] ?? json['name'] ?? '').toString();

    
    final rawImg = (json['imagen_url'] ??
                    json['logo_url'] ??
                    json['image_url'] ??
                    json['imageUrl'] ??
                    json['logo'] ??
                    json['imagen'] ??
                    json['foto'])
        ?.toString();

    final imgUrl = (rawImg != null && rawImg.trim().isNotEmpty)
        ? rawImg
        : 'https://picsum.photos/seed/biz_$parsedId/200/200';

    return Business(
      id: parsedId,
      name: name,
      category: (json['categoria'] ?? json['category'])?.toString(),
      address: (json['direccion'] ?? json['address'])?.toString(),
      openingHour: (json['horario_apertura'] ?? json['open'])?.toString(),
      closingHour: (json['horario_cierre'] ?? json['close'])?.toString(),
      imageUrl: imgUrl,
    );
  }

  Map<String, dynamic> toJson() => {
        'id_negocio': id,
        'nombre': name,
        'categoria': category,
        'direccion': address,
        'horario_apertura': openingHour,
        'horario_cierre': closingHour,
        'imagen_url': imageUrl,
      };
}
