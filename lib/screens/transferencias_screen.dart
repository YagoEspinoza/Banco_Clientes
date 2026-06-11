import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/banking_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/bn_page_scaffold.dart';
import '../widgets/bn_widgets.dart';
import 'nueva_transferencia_screen.dart';

class TransferenciasScreen extends StatelessWidget {
  const TransferenciasScreen({super.key});

  static const _contactos = [
    {'nombre': 'Marta P.', 'inicial': 'M', 'banco': 'BCP', 'color': 0xFF1565C0},
    {'nombre': 'Carlos Q.', 'inicial': 'C', 'banco': 'Interbank', 'color': 0xFF1B5E20},
    {'nombre': 'Ana T.', 'inicial': 'A', 'banco': 'Scotia', 'color': 0xFFB71C1C},
    {'nombre': 'Luis M.', 'inicial': 'L', 'banco': 'BN', 'color': 0xFF4A148C},
  ];

  @override
  Widget build(BuildContext context) {
    final banking = context.watch<BankingProvider>();
    final historial = banking.transferencias;
    final totalEnviado = historial.where((t) => t.tipo == 'egreso').fold(0.0, (s, t) => s + t.monto);
    final totalRecibido = historial.where((t) => t.tipo == 'ingreso').fold(0.0, (s, t) => s + t.monto);

    return BnPageScaffold(
      title: 'Transferencias',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NuevaTransferenciaScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Nueva'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BnGradientHeader(
              child: Row(
                children: [
                  Expanded(child: _resumen('Enviado', formatSoles(totalEnviado), Icons.arrow_upward, Colors.redAccent)),
                  Expanded(child: _resumen('Recibido', formatSoles(totalRecibido), Icons.arrow_downward, Colors.greenAccent)),
                  Expanded(child: _resumen('Ops.', '${historial.length}', Icons.swap_horiz, Colors.lightBlueAccent)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const BnSectionTitle('Nueva transferencia'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _opcion(context, Icons.account_balance, 'Mismo\nbanco', 'Banco de la Nación')),
                const SizedBox(width: 12),
                Expanded(child: _opcion(context, Icons.compare_arrows, 'Otros\nbancos', 'BCP')),
                const SizedBox(width: 12),
                Expanded(child: _opcion(context, Icons.phone_android, 'Por\ncelular', 'Interbank')),
              ],
            ),
            const SizedBox(height: 24),
            const BnSectionTitle('Contactos frecuentes'),
            const SizedBox(height: 12),
            SizedBox(
              height: 90,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _contactos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) {
                  final c = _contactos[i];
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NuevaTransferenciaScreen(
                          destinatarioPre: c['nombre'] as String,
                          bancoPre: c['banco'] as String,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Color(c['color'] as int),
                          child: Text(c['inicial'] as String,
                              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 6),
                        Text(c['nombre'] as String,
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: context.textPrimary)),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            const BnSectionTitle('Historial'),
            const SizedBox(height: 12),
            if (historial.isEmpty)
              BnCard(
                child: Text('No hay transferencias aún',
                    textAlign: TextAlign.center, style: TextStyle(color: context.textSecondary)),
              )
            else
              ...historial.map((t) => _card(context, t)),
          ],
        ),
      ),
    );
  }

  Widget _resumen(String label, String val, IconData icon, Color color) => Column(
        children: [
          Icon(icon, color: color, size: 18),
          Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
        ],
      );

  Widget _opcion(BuildContext context, IconData icon, String label, String banco) {
    return BnCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => NuevaTransferenciaScreen(bancoPre: banco)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Icon(icon, color: context.primaryColor, size: 28),
          const SizedBox(height: 6),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, dynamic t) {
    final esEgreso = t.tipo == 'egreso';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: BnCard(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: (esEgreso ? Colors.red : Colors.green).withValues(alpha: 0.12),
            child: Icon(esEgreso ? Icons.arrow_upward : Icons.arrow_downward,
                color: esEgreso ? Colors.red : Colors.green, size: 20),
          ),
          title: Text(t.destinatario, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          subtitle: Text('${t.banco} • ${formatDateTime(t.fecha)}', style: const TextStyle(fontSize: 11)),
          trailing: Text(
            '${esEgreso ? '-' : '+'}${formatSoles(t.monto)}',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: esEgreso ? Colors.red.shade500 : Colors.green.shade600,
            ),
          ),
        ),
      ),
    );
  }
}
