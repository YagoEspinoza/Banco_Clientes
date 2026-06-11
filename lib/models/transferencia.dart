class Transferencia {
  final String id;
  final String userId;
  final String cuentaOrigenId;
  final String destinatario;
  final String banco;
  final String cuentaDestino;
  final double monto;
  final String tipo; // egreso | ingreso
  final String estado;
  final String referencia;
  final DateTime fecha;

  const Transferencia({
    required this.id,
    required this.userId,
    required this.cuentaOrigenId,
    required this.destinatario,
    required this.banco,
    required this.cuentaDestino,
    required this.monto,
    required this.tipo,
    this.estado = 'Exitosa',
    required this.referencia,
    required this.fecha,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'cuenta_origen_id': cuentaOrigenId,
        'destinatario': destinatario,
        'banco': banco,
        'cuenta_destino': cuentaDestino,
        'monto': monto,
        'tipo': tipo,
        'estado': estado,
        'referencia': referencia,
        'fecha': fecha.toIso8601String(),
      };

  factory Transferencia.fromJson(Map<String, dynamic> json) => Transferencia(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        cuentaOrigenId: json['cuenta_origen_id'] as String,
        destinatario: json['destinatario'] as String,
        banco: json['banco'] as String,
        cuentaDestino: json['cuenta_destino'] as String,
        monto: (json['monto'] as num).toDouble(),
        tipo: json['tipo'] as String,
        estado: json['estado'] as String? ?? 'Exitosa',
        referencia: json['referencia'] as String,
        fecha: DateTime.parse(json['fecha'] as String),
      );
}
