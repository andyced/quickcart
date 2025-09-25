import 'package:flutter/foundation.dart';

enum UserRole { customer, business }

class User {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final UserRole role;
  final int? businessId;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.role = UserRole.customer,
    this.businessId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final int id = _toInt(
      json['id'] ??
          json['id_usuario'] ??
          json['id_negocio'] ??
          json['_id'] ??
          json['userId'] ??
          json['pk'],
      field: 'id',
    );

    return User(
      id: id,
      name: _toNonEmptyString(
        json['nombre'] ?? json['name'] ?? json['full_name'] ?? json['displayName'],
        fallbackField: 'nombre',
      ),
      email: _toNonEmptyString(
        json['email'] ?? json['correo'] ?? json['mail'],
        fallbackField: 'email',
      ),
      phone: _toStringOrNull(
        json['telefono'] ?? json['phone'] ?? json['tel'],
      ),
      address: _toStringOrNull(
        json['direccion'] ?? json['address'],
      ),
      role: _roleFrom(json['rol'] ?? json['role'] ?? json['tipo']),
      businessId: _toIntOrNull(
        json['id_negocio'] ?? json['businessId'] ?? json['negocio_id'],
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': name,        
        'email': email,
        if (phone != null) 'telefono': phone,
        if (address != null) 'direccion': address,
        'role': describeEnum(role),
        if (businessId != null) 'id_negocio': businessId,
      };

  Map<String, dynamic> toPrefs() => {
        'id': id,
        'nombre': name,
        'email': email,
        if (phone != null) 'telefono': phone,
        if (address != null) 'direccion': address,
        'role': describeEnum(role),
        if (businessId != null) 'id_negocio': businessId,
      };

  factory User.fromPrefs(Map<String, dynamic> json) {
    return User(
      id: _toInt(json['id'], field: 'id'),
      name: _toNonEmptyString(json['nombre'] ?? json['name'], fallbackField: 'nombre'),
      email: _toNonEmptyString(json['email'], fallbackField: 'email'),
      phone: _toStringOrNull(json['telefono'] ?? json['phone']),
      address: _toStringOrNull(json['direccion'] ?? json['address']),
      role: _roleFrom(json['role']),
      businessId: _toIntOrNull(json['id_negocio'] ?? json['businessId']),
    );
  }
}

int _toInt(dynamic v, {required String field}) {
  if (v is int) return v;
  if (v is double) return v.toInt();
  final s = v?.toString();
  final n = (s == null || s.isEmpty) ? null : int.tryParse(s);
  if (n != null) return n;
  throw FormatException('Campo "$field" no es un entero válido: $v');
}

int? _toIntOrNull(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is double) return v.toInt();
  return int.tryParse(v.toString());
}

String _toNonEmptyString(dynamic v, {required String fallbackField}) {
  final s = v?.toString().trim();
  if (s == null || s.isEmpty) {
    return '';
  }
  return s;
}

String? _toStringOrNull(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}

UserRole _roleFrom(dynamic raw) {
  final s = raw?.toString().toLowerCase().trim();
  switch (s) {
    case 'business':
    case 'negocio':
    case 'admin':
    case 'commerce':
      return UserRole.business;
    case 'customer':
    case 'cliente':
    case 'user':
    case null:
    default:
      return UserRole.customer;
  }
}
