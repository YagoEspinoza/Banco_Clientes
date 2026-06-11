class Cuenta {
  final String id;
  final String userId;
  final String tipo;
  final String numero;
  final double saldo;
  final bool activa;
  final DateTime createdAt;

  const Cuenta({
    required this.id,
    required this.userId,
    required this.tipo,
    required this.numero,
    required this.saldo,
    this.activa = true,
    required this.createdAt,
  });

  Cuenta copyWith({double? saldo, bool? activa}) => Cuenta(
        id: id,
        userId: userId,
        tipo: tipo,
        numero: numero,
        saldo: saldo ?? this.saldo,
        activa: activa ?? this.activa,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'tipo': tipo,
        'numero': numero,
        'saldo': saldo,
        'activa': activa,
        'created_at': createdAt.toIso8601String(),
      };

  factory Cuenta.fromJson(Map<String, dynamic> json) => Cuenta(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        tipo: json['tipo'] as String,
        numero: json['numero'] as String,
        saldo: (json['saldo'] as num).toDouble(),
        activa: json['activa'] as bool? ?? true,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
