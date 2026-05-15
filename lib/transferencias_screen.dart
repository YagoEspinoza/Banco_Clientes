import 'package:flutter/material.dart';

class TransferenciasScreen extends StatelessWidget {
  const TransferenciasScreen({super.key});

  // ── Datos hardcodeados ──
  static const List<Map<String, dynamic>> _historial = [
    {
      'destinatario': 'Marta Pérez López',
      'banco': 'BCP',
      'cuenta': '192-34567890-0-12',
      'monto': 500.00,
      'tipo': 'egreso',
      'fecha': '09 May 2024',
      'hora': '10:45 AM',
      'estado': 'Exitosa',
      'referencia': 'TRF-2024-00891',
    },
    {
      'destinatario': 'Carlos Quispe M.',
      'banco': 'Interbank',
      'cuenta': '200-30112345-1-14',
      'monto': 1200.00,
      'tipo': 'egreso',
      'fecha': '06 May 2024',
      'hora': '03:20 PM',
      'estado': 'Exitosa',
      'referencia': 'TRF-2024-00875',
    },
    {
      'destinatario': 'Empresa Proveedora SAC',
      'banco': 'BBVA',
      'cuenta': '0011-0243-0201234567',
      'monto': 3200.00,
      'tipo': 'ingreso',
      'fecha': '01 May 2024',
      'hora': '09:00 AM',
      'estado': 'Exitosa',
      'referencia': 'TRF-2024-00801',
    },
    {
      'destinatario': 'Ana Torres Vidal',
      'banco': 'Scotiabank',
      'cuenta': '000-1234567-00',
      'monto': 250.00,
      'tipo': 'egreso',
      'fecha': '28 Abr 2024',
      'hora': '11:15 AM',
      'estado': 'Exitosa',
      'referencia': 'TRF-2024-00743',
    },
    {
      'destinatario': 'Luis Mamani F.',
      'banco': 'Banco de la Nación',
      'cuenta': '0011-0242-0101122334',
      'monto': 800.00,
      'tipo': 'ingreso',
      'fecha': '22 Abr 2024',
      'hora': '02:30 PM',
      'estado': 'Exitosa',
      'referencia': 'TRF-2024-00698',
    },
    {
      'destinatario': 'Recibo Luz Enel',
      'banco': 'Pagos en línea',
      'cuenta': 'N/A',
      'monto': 145.00,
      'tipo': 'egreso',
      'fecha': '18 Abr 2024',
      'hora': '08:50 AM',
      'estado': 'Exitosa',
      'referencia': 'TRF-2024-00621',
    },
  ];

  static const List<Map<String, dynamic>> _contactosFrecuentes = [
    {'nombre': 'Marta P.', 'inicial': 'M', 'banco': 'BCP', 'color': 0xFF1565C0},
    {'nombre': 'Carlos Q.', 'inicial': 'C', 'banco': 'Interbank', 'color': 0xFF1B5E20},
    {'nombre': 'Ana T.', 'inicial': 'A', 'banco': 'Scotia', 'color': 0xFFB71C1C},
    {'nombre': 'Luis M.', 'inicial': 'L', 'banco': 'BN', 'color': 0xFF4A148C},
  ];

  double get _totalEnviado => _historial
      .where((t) => t['tipo'] == 'egreso')
      .fold(0, (s, t) => s + (t['monto'] as double));

  double get _totalRecibido => _historial
      .where((t) => t['tipo'] == 'ingreso')
      .fold(0, (s, t) => s + (t['monto'] as double));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        title: const Text('Transferencias', style: TextStyle(fontWeight: FontWeight.w800)),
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
            // ── Resumen del mes ──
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
                  const Text('Resumen del Mes', style: TextStyle(color: Colors.white60, fontSize: 12, letterSpacing: 1)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _resumenItem('Enviado', 'S/ ${_totalEnviado.toStringAsFixed(2)}', Icons.arrow_upward, Colors.redAccent)),
                      Container(width: 1, height: 50, color: Colors.white24),
                      Expanded(child: _resumenItem('Recibido', 'S/ ${_totalRecibido.toStringAsFixed(2)}', Icons.arrow_downward, Colors.greenAccent)),
                      Container(width: 1, height: 50, color: Colors.white24),
                      Expanded(child: _resumenItem('Operaciones', '${_historial.length}', Icons.swap_horiz, Colors.lightBlueAccent)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Opciones de transferencia ──
            _sectionTitle('Nueva Transferencia'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _opcionCard(context, Icons.account_balance, 'A mi mismo\nbanco', const Color(0xFF003087))),
                const SizedBox(width: 12),
                Expanded(child: _opcionCard(context, Icons.compare_arrows, 'Otros\nbancos', const Color(0xFF1A6B3C))),
                const SizedBox(width: 12),
                Expanded(child: _opcionCard(context, Icons.phone_android, 'Por número\nCelular', const Color(0xFF8B1A1A))),
              ],
            ),
            const SizedBox(height: 24),

            // ── Contactos frecuentes ──
            _sectionTitle('Contactos Frecuentes'),
            const SizedBox(height: 12),
            SizedBox(
              height: 90,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _contactosFrecuentes.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => _buildContacto(_contactosFrecuentes[i]),
              ),
            ),
            const SizedBox(height: 24),

            // ── Historial ──
            _sectionTitle('Historial de Transferencias'),
            const SizedBox(height: 12),
            ..._historial.map((t) => _buildTransferenciaCard(context, t)),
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

  Widget _resumenItem(String label, String valor, IconData icon, Color color) => Column(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 4),
          Text(valor, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
        ],
      );

  Widget _opcionCard(BuildContext context, IconData icon, String label, Color color) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Módulo "$label" próximamente'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, height: 1.3, color: Color(0xFF333355)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContacto(Map<String, dynamic> c) {
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: Color(c['color'] as int),
          child: Text(c['inicial'] as String, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 6),
        Text(c['nombre'] as String, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        Text(c['banco'] as String, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _buildTransferenciaCard(BuildContext context, Map<String, dynamic> t) {
    final esEgreso = t['tipo'] == 'egreso';
    final monto = t['monto'] as double;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: esEgreso ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            esEgreso ? Icons.arrow_upward : Icons.arrow_downward,
            color: esEgreso ? Colors.red : Colors.green,
            size: 20,
          ),
        ),
        title: Text(t['destinatario'] as String,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text('${t['banco']} • ${t['fecha']} ${t['hora']}',
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
            Text('Ref: ${t['referencia']}', style: const TextStyle(fontSize: 10, color: Colors.blueGrey)),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${esEgreso ? '-' : '+'}S/ ${monto.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: esEgreso ? Colors.red.shade600 : Colors.green.shade700,
              ),
            ),
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(t['estado'] as String,
                  style: const TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}