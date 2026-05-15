import 'package:flutter/material.dart';

class CreditosScreen extends StatelessWidget {
  const CreditosScreen({super.key});

  // ── Datos hardcodeados ──
  static const List<Map<String, dynamic>> _creditos = [
    {
      'tipo': 'Préstamo Personal',
      'numero': 'PREST-2024-0042',
      'montoTotal': 15000.00,
      'saldoPendiente': 9800.00,
      'cuotaMensual': 420.00,
      'tasaAnual': 12.5,
      'cuotasPagadas': 14,
      'cuotasTotales': 36,
      'proxVencimiento': '10 Jun 2024',
      'estado': 'Al día',
      'color': 0xFF003087,
    },
    {
      'tipo': 'Préstamo Vehicular',
      'numero': 'VEHI-2023-0015',
      'montoTotal': 35000.00,
      'saldoPendiente': 22500.00,
      'cuotaMensual': 850.00,
      'tasaAnual': 10.8,
      'cuotasPagadas': 18,
      'cuotasTotales': 48,
      'proxVencimiento': '15 Jun 2024',
      'estado': 'Al día',
      'color': 0xFF1A6B3C,
    },
    {
      'tipo': 'Préstamo Hipotecario',
      'numero': 'HIPO-2020-0003',
      'montoTotal': 180000.00,
      'saldoPendiente': 152000.00,
      'cuotaMensual': 1200.00,
      'tasaAnual': 8.2,
      'cuotasPagadas': 48,
      'cuotasTotales': 240,
      'proxVencimiento': '05 Jun 2024',
      'estado': 'Al día',
      'color': 0xFF7B2D8B,
    },
  ];

  static const List<Map<String, dynamic>> _historialPagos = [
    {'credito': 'Préstamo Personal', 'monto': 420.00, 'fecha': '10 May 2024', 'estado': 'Pagado'},
    {'credito': 'Préstamo Vehicular', 'monto': 850.00, 'fecha': '15 May 2024', 'estado': 'Pagado'},
    {'credito': 'Préstamo Hipotecario', 'monto': 1200.00, 'fecha': '05 May 2024', 'estado': 'Pagado'},
    {'credito': 'Préstamo Personal', 'monto': 420.00, 'fecha': '10 Abr 2024', 'estado': 'Pagado'},
    {'credito': 'Préstamo Vehicular', 'monto': 850.00, 'fecha': '15 Abr 2024', 'estado': 'Pagado'},
  ];

  double get _totalDeuda => _creditos.fold(0, (s, c) => s + (c['saldoPendiente'] as double));
  double get _cuotasMes => _creditos.fold(0, (s, c) => s + (c['cuotaMensual'] as double));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        title: const Text('Mis Créditos', style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: const Color(0xFF003087),
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Resumen general ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF001A4E), Color(0xFF0052CC)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Deuda Total', style: TextStyle(color: Colors.white60, fontSize: 12, letterSpacing: 1)),
                  Text(
                    'S/ ${_totalDeuda.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _metricaTile('Créditos activos', '${_creditos.length}', Icons.credit_score),
                      const SizedBox(width: 20),
                      _metricaTile('Cuota mensual total', 'S/ ${_cuotasMes.toStringAsFixed(0)}', Icons.calendar_month),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Calificación crediticia ──
            _sectionTitle('Calificación Crediticia'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Row(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF00C853), Color(0xFF69F0AE)]),
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))],
                    ),
                    child: const Center(
                      child: Text('A+', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Excelente Historial', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
                        const Text('Score: 820 / 850 pts', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: 820 / 850,
                            backgroundColor: Colors.green.shade100,
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00C853)),
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Mis créditos ──
            _sectionTitle('Créditos Activos'),
            const SizedBox(height: 12),
            ..._creditos.map((c) => _buildCreditoCard(c)),
            const SizedBox(height: 24),

            // ── Historial de pagos ──
            _sectionTitle('Historial de Pagos'),
            const SizedBox(height: 12),
            ..._historialPagos.map((p) => _buildPagoRow(p)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E)),
      );

  Widget _metricaTile(String label, String valor, IconData icon) => Row(
        children: [
          Icon(icon, color: Colors.white60, size: 18),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
              Text(valor, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
            ],
          ),
        ],
      );

  Widget _buildCreditoCard(Map<String, dynamic> c) {
    final saldo = c['saldoPendiente'] as double;
    final total = c['montoTotal'] as double;
    final progreso = (total - saldo) / total;
    final pagadas = c['cuotasPagadas'] as int;
    final totales = c['cuotasTotales'] as int;
    final baseColor = Color(c['color'] as int);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: baseColor,
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(c['tipo'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.greenAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                  child: Text(c['estado'] as String, style: const TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _dataCol('Saldo pendiente', 'S/ ${saldo.toStringAsFixed(2)}'),
                    _dataCol('Cuota mensual', 'S/ ${(c['cuotaMensual'] as double).toStringAsFixed(2)}'),
                    _dataCol('Tasa anual', '${c['tasaAnual']}%'),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Progreso de pago: $pagadas/$totales cuotas',
                        style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    Text('${(progreso * 100).toStringAsFixed(0)}%',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: baseColor)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progreso,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(baseColor),
                    minHeight: 10,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 13, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text('Próximo vencimiento: ${c['proxVencimiento']}',
                        style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dataCol(String label, String valor) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
          const SizedBox(height: 2),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF1A1A2E))),
        ],
      );

  Widget _buildPagoRow(Map<String, dynamic> p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.check_circle, color: Colors.green, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p['credito'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                Text(p['fecha'] as String, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('-S/ ${(p['monto'] as double).toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF003087))),
              Text(p['estado'] as String,
                  style: const TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}