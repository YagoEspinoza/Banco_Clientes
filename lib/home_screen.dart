import 'package:flutter/material.dart';
import 'cuentas_screen.dart';
import 'creditos_screen.dart';
import 'transferencias_screen.dart';

class HomeScreen extends StatelessWidget {
  final String nombreCliente;
  const HomeScreen({super.key, required this.nombreCliente});

  // ── Datos hardcodeados del cliente ──
  static const _saldoTotal = 'S/ 12,450.80';
  static const _cuentas = [
    {'numero': '0011-0242-0100456789', 'tipo': 'Ahorros', 'saldo': 'S/ 8,200.50', 'activa': true},
    {'numero': '0011-0242-0100789012', 'tipo': 'Corriente', 'saldo': 'S/ 3,100.30', 'activa': true},
    {'numero': '0011-0242-0100234567', 'tipo': 'CTS', 'saldo': 'S/ 1,150.00', 'activa': false},
  ];

  static const _ultimosMovimientos = [
    {'desc': 'Pago de servicios SEDAPAL', 'monto': '-S/ 85.00', 'fecha': '12 May', 'tipo': 'egreso'},
    {'desc': 'Depósito sueldo BCP', 'monto': '+S/ 3,200.00', 'fecha': '10 May', 'tipo': 'ingreso'},
    {'desc': 'Transferencia a Marta P.', 'monto': '-S/ 500.00', 'fecha': '09 May', 'tipo': 'egreso'},
    {'desc': 'Pago cuota préstamo', 'monto': '-S/ 420.00', 'fecha': '08 May', 'tipo': 'egreso'},
    {'desc': 'Reintegro SUNAT', 'monto': '+S/ 760.00', 'fecha': '05 May', 'tipo': 'ingreso'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: CustomScrollView(
        slivers: [
          // ── AppBar con gradiente ──
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: const Color(0xFF003087),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF001A4E), Color(0xFF003087), Color(0xFF0052CC)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Bienvenido,', style: TextStyle(color: Colors.white60, fontSize: 13)),
                                Text(
                                  nombreCliente,
                                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                            CircleAvatar(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              radius: 24,
                              child: Text(
                                nombreCliente[0],
                                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text('Saldo Total', style: TextStyle(color: Colors.white60, fontSize: 12, letterSpacing: 1)),
                        const Text(
                          _saldoTotal,
                          style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Accesos rápidos ──
                  _sectionTitle('Accesos Rápidos'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _quickAction(context, Icons.account_balance_wallet, 'Cuentas', Colors.blue,
                          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CuentasScreen(nombreCliente: 'Juan Carlos Pérez')))),
                      const SizedBox(width: 12),
                      _quickAction(context, Icons.credit_score, 'Créditos', Colors.orange,
                          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreditosScreen()))),
                      const SizedBox(width: 12),
                      _quickAction(context, Icons.swap_horiz, 'Transferir', Colors.green,
                          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransferenciasScreen()))),
                      const SizedBox(width: 12),
                      _quickAction(context, Icons.receipt_long, 'Pagos', Colors.purple, () {}),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Mis Cuentas ──
                  _sectionTitle('Mis Cuentas'),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 140,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _cuentas.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) => _cuentaCard(_cuentas[i]),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Resumen financiero ──
                  _sectionTitle('Resumen Financiero'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _resumenCard('Ingresos\nMes', '+S/ 3,960', Colors.green.shade700, Icons.trending_up)),
                      const SizedBox(width: 12),
                      Expanded(child: _resumenCard('Egresos\nMes', '-S/ 1,005', Colors.red.shade600, Icons.trending_down)),
                      const SizedBox(width: 12),
                      Expanded(child: _resumenCard('Créditos\nActivos', '2', Colors.orange.shade700, Icons.credit_card)),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Últimos movimientos ──
                  _sectionTitle('Últimos Movimientos'),
                  const SizedBox(height: 12),
                  ..._ultimosMovimientos.map((m) => _movimientoTile(m)),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E)),
      );

  Widget _quickAction(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF333355))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cuentaCard(Map<String, dynamic> cuenta) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: cuenta['activa'] as bool
              ? [const Color(0xFF003087), const Color(0xFF0052CC)]
              : [Colors.grey.shade600, Colors.grey.shade800],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(cuenta['tipo'] as String, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (cuenta['activa'] as bool) ? Colors.green.withOpacity(0.25) : Colors.red.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  (cuenta['activa'] as bool) ? 'Activa' : 'Inactiva',
                  style: TextStyle(
                    color: (cuenta['activa'] as bool) ? Colors.greenAccent : Colors.redAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(cuenta['saldo'] as String,
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(
                (cuenta['numero'] as String).replaceRange(0, 14, '••••-••••-••••'),
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _resumenCard(String label, String valor, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(valor, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey, height: 1.3)),
        ],
      ),
    );
  }

  Widget _movimientoTile(Map<String, dynamic> m) {
    final esIngreso = m['tipo'] == 'ingreso';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: esIngreso ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(esIngreso ? Icons.arrow_downward : Icons.arrow_upward,
                color: esIngreso ? Colors.green : Colors.red, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m['desc'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E))),
                Text(m['fecha'] as String, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          Text(
            m['monto'] as String,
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