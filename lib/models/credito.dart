class Credito {
  final String id;
  final String userId;
  final String tipo;
  final String numero;
  final double montoTotal;
  final double saldoPendiente;
  final double cuotaMensual;
  final double tasaAnual;
  final int cuotasPagadas;
  final int cuotasTotales;
  final String estado;
  final DateTime proxVencimiento;
  final int color;

  const Credito({
    required this.id,
    required this.userId,
    required this.tipo,
    required this.numero,
    required this.montoTotal,
    required this.saldoPendiente,
    required this.cuotaMensual,
    required this.tasaAnual,
    this.cuotasPagadas = 0,
    required this.cuotasTotales,
    this.estado = 'Al día',
    required this.proxVencimiento,
    this.color = 0xFF003087,
  });

  Credito copyWith({
    double? saldoPendiente,
    int? cuotasPagadas,
    String? estado,
  }) =>
      Credito(
        id: id,
        userId: userId,
        tipo: tipo,
        numero: numero,
        montoTotal: montoTotal,
        saldoPendiente: saldoPendiente ?? this.saldoPendiente,
        cuotaMensual: cuotaMensual,
        tasaAnual: tasaAnual,
        cuotasPagadas: cuotasPagadas ?? this.cuotasPagadas,
        cuotasTotales: cuotasTotales,
        estado: estado ?? this.estado,
        proxVencimiento: proxVencimiento,
        color: color,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'tipo': tipo,
        'numero': numero,
        'monto_total': montoTotal,
        'saldo_pendiente': saldoPendiente,
        'cuota_mensual': cuotaMensual,
        'tasa_anual': tasaAnual,
        'cuotas_pagadas': cuotasPagadas,
        'cuotas_totales': cuotasTotales,
        'estado': estado,
        'prox_vencimiento': proxVencimiento.toIso8601String(),
        'color': color,
      };

  factory Credito.fromJson(Map<String, dynamic> json) => Credito(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        tipo: json['tipo'] as String,
        numero: json['numero'] as String,
        montoTotal: (json['monto_total'] as num).toDouble(),
        saldoPendiente: (json['saldo_pendiente'] as num).toDouble(),
        cuotaMensual: (json['cuota_mensual'] as num).toDouble(),
        tasaAnual: (json['tasa_anual'] as num).toDouble(),
        cuotasPagadas: json['cuotas_pagadas'] as int? ?? 0,
        cuotasTotales: json['cuotas_totales'] as int,
        estado: json['estado'] as String? ?? 'Al día',
        proxVencimiento: DateTime.parse(json['prox_vencimiento'] as String),
        color: json['color'] as int? ?? 0xFF003087,
      );
}
