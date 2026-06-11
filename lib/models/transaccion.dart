class Transaccion {
  final String id;
  final String userId;
  final String? cuentaId;
  final String descripcion;
  final double monto;
  final String tipo; // ingreso | egreso
  final DateTime fecha;
  final String? referencia;

  const Transaccion({
    required this.id,
    required this.userId,
    this.cuentaId,
    required this.descripcion,
    required this.monto,
    required this.tipo,
    required this.fecha,
    this.referencia,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'cuenta_id': cuentaId,
        'descripcion': descripcion,
        'monto': monto,
        'tipo': tipo,
        'fecha': fecha.toIso8601String(),
        'referencia': referencia,
      };

  factory Transaccion.fromJson(Map<String, dynamic> json) => Transaccion(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        cuentaId: json['cuenta_id'] as String?,
        descripcion: json['descripcion'] as String,
        monto: (json['monto'] as num).toDouble(),
        tipo: json['tipo'] as String,
        fecha: DateTime.parse(json['fecha'] as String),
        referencia: json['referencia'] as String?,
      );
}
