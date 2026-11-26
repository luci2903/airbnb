enum UserRole { cliente, arrendatario }

class UserModel {
  final int? id;
  final String nombre;
  final String email;
  final String? telefono;
  final String? token;
  final UserRole role;

  UserModel({
    this.id,
    required this.nombre,
    required this.email,
    this.telefono,
    this.token,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json, {UserRole role = UserRole.cliente}) {
    // Tolerancia a diferentes convenciones de nombres del backend
    final rawId = json['id'] ?? json['id_usuario'] ?? json['userId'] ?? json['id_cliente'] ?? json['id_arrendatario'];
    int? parsedId;
    if (rawId is int) {
      parsedId = rawId;
    } else if (rawId is String) {
      parsedId = int.tryParse(rawId);
    }

    final rawName = json['nombrecompleto'] ?? json['nombre'] ?? json['nombre_completo'] ?? json['name'] ?? json['fullName'] ?? '';
    final rawEmail = json['email'] ?? json['correo'] ?? '';
    final rawPhone = json['telefono'] ?? json['phone'] ?? json['celular'];
    final rawToken = json['token'] ?? json['access_token'];

    return UserModel(
      id: parsedId,
      nombre: rawName.toString(),
      email: rawEmail.toString(),
      telefono: rawPhone?.toString(),
      token: rawToken?.toString(),
      role: role,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'nombrecompleto': nombre,
      'nombre_completo': nombre,
      'email': email,
      'telefono': telefono,
      'role': role == UserRole.cliente ? 'cliente' : 'arrendatario',
    };
  }

  UserModel copyWith({
    int? id,
    String? nombre,
    String? email,
    String? telefono,
    String? token,
    UserRole? role,
  }) {
    return UserModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      token: token ?? this.token,
      role: role ?? this.role,
    );
  }
}
