import 'package:flutter/material.dart';

class CuentasScreen extends StatelessWidget {
  final String nombreCliente;
  const CuentasScreen({super.key, required this.nombreCliente});

  // ── Datos hardcodeados ──
  static const List<Map<String, dynamic>> _cuentas = [
    {
      'numero': '0011-0242-0100456789',
      'tipo': 'Ahorros',
      'saldo': 8200.50,
      'activa': true,
      'fechaCreacion': '15 Ene 2022',
      'moneda': 'Soles (PEN)',
    },
    {
      'numero': '0011-0242-0100789012',
      'tipo': 'Corriente',
      'saldo': 3100.30,
      'activa': true,
      'fechaCreacion': '03 Mar 2021',
      'moneda': 'Soles (PEN)',
    },
    {
      'numero': '0011-0242-0100234567',
      'tipo': 'CTS',
      'saldo': 1150.00,
      'activa': false,
      'fechaCreacion': '20 Jul 2020',
      'moneda': 'Soles (PEN)',
    },
    {
      'numero': '0011-0242-0100990011',
      'tipo': 'Plazo fijo',
      'saldo': 5000.00,
      'activa': true,
      'fechaCreacion': '01 Ene 2024',
      'moneda': 'Soles (PEN)',
    },
  ];

  static const List<Map<String, dynamic>> _movimientos = [
    {'cuenta': 'Ahorros', 'desc': 'Depósito sueldo', 'monto': 3200.00, 'tipo': 'ingreso', 'fecha': '10 May 2024'},
    {'cuenta': 'Corriente', 'desc': 'Pago SEDAPAL', 'monto': -85.00, 'tipo': 'egreso', 'fecha': '12 May 2024'},
    {'cuenta': 'Ahorros', 'desc': 'Transferencia recibida', 'monto': 760.00, 'tipo': 'ingreso', 'fecha': '05 May 2024'},
    {'cuenta': 'Corriente', 'desc': 'Compra METRO', 'monto': -230.00, 'tipo': 'egreso', 'fecha': '04 May 2024'},
    {'cuenta': 'Ahorros', 'desc': 'Reintegro SUNAT', 'monto': 420.00, 'tipo': 'ingreso', 'fecha': '01 May 2024'},
  ];

  double get _saldoTotal => _cuentas.fold(0, (sum, c) => sum + (c['saldo'] as double));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        title: const Text('Mis Cuentas', style: TextStyle(fontWeight: FontWeight.w800)),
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
            // ── Banner saludo + saldo total ──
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
                boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.35), blurRadius: 16, offset: const Offset(0, 6))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hola, $nombreCliente 👋',
                      style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 6),
                  const Text('Saldo Total Consolidado',
                      style: TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 0.8)),
                  Text(
                    'S/ ${_saldoTotal.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _statChip('${_cuentas.where((c) => c['activa'] == true).length} Activas', Colors.greenAccent),
                      const SizedBox(width: 10),
                      _statChip('${_cuentas.where((c) => c['activa'] == false).length} Inactivas', Colors.redAccent),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Tarjetas de cuentas ──
            _sectionTitle('Cuentas Registradas'),
            const SizedBox(height: 12),
            ..._cuentas.map((cuenta) => _buildCuentaCard(context, cuenta)),
            const SizedBox(height: 24),

            // ── Últimos movimientos ──
            _sectionTitle('Últimos Movimientos'),
            const SizedBox(height: 12),
            ..._movimientos.map((m) => _buildMovimientoRow(m)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _statChip(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
      );

  Widget _sectionTitle(String title) => Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E)),
      );

  Widget _buildCuentaCard(BuildContext context, Map<String, dynamic> cuenta) {
    final activa = cuenta['activa'] as bool;
    final saldo = cuenta['saldo'] as double;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          // Header de la tarjeta
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: activa ? const Color(0xFF003087) : Colors.grey.shade700,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.savings, color: Colors.white70, size: 20),
                    const SizedBox(width: 8),
                    Text(cuenta['tipo'] as String,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: activa ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: activa ? Colors.greenAccent : Colors.redAccent, width: 1),
                  ),
                  child: Text(activa ? '● Activa' : '● Inactiva',
                      style: TextStyle(
                          color: activa ? Colors.greenAccent : Colors.redAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          // Cuerpo
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Saldo disponible', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        Text(
                          'S/ ${saldo.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: activa ? const Color(0xFF003087) : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Moneda', style: TextStyle(color: Colors.grey, fontSize: 11)),
                        Text(cuenta['moneda'] as String,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 20, thickness: 0.8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _infoChip(Icons.credit_card, cuenta['numero'] as String),
                    _infoChip(Icons.calendar_today, cuenta['fechaCreacion'] as String),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) => Row(
        children: [
          Icon(icon, size: 13, color: Colors.grey),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      );

  Widget _buildMovimientoRow(Map<String, dynamic> m) {
    final monto = m['monto'] as double;
    final esIngreso = monto > 0;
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
            decoration: BoxDecoration(
              color: esIngreso ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(esIngreso ? Icons.arrow_downward : Icons.arrow_upward,
                color: esIngreso ? Colors.green : Colors.red, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m['desc'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                Text('${m['cuenta']} • ${m['fecha']}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          Text(
            '${esIngreso ? '+' : ''}S/ ${monto.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: esIngreso ? Colors.green.shade700 : Colors.red.shade600,
            ),
          ),
        ],
      ),
    );
  }
}