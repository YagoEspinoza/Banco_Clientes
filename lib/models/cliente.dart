class Cliente {
  final String id;
  final String dni;
  final String nombre;
  final String apellidos;
  final String? telefono;
  final String? email;
  final DateTime createdAt;

  const Cliente({
    required this.id,
    required this.dni,
    required this.nombre,
    required this.apellidos,
    this.telefono,
    this.email,
    required this.createdAt,
  });

  String get nombreCompleto => '$nombre $apellidos';

  Map<String, dynamic> toJson() => {
        'id': id,
        'dni': dni,
        'nombre': nombre,
        'apellidos': apellidos,
        'telefono': telefono,
        'email': email,
        'created_at': createdAt.toIso8601String(),
      };

  factory Cliente.fromJson(Map<String, dynamic> json) => Cliente(
        id: json['id'] as String,
        dni: json['dni'] as String,
        nombre: json['nombre'] as String,
        apellidos: json['apellidos'] as String,
        telefono: json['telefono'] as String?,
        email: json['email'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
