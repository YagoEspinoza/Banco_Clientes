import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cuenta.dart';
import '../providers/auth_provider.dart';
import '../providers/banking_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/bn_page_scaffold.dart';
import '../widgets/bn_widgets.dart';
import 'solicitar_prestamo_screen.dart';

class CreditosScreen extends StatelessWidget {
  const CreditosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final banking = context.watch<BankingProvider>();

    return BnPageScaffold(
      title: 'Mis Créditos',
      extraActions: [
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          tooltip: 'Solicitar préstamo',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SolicitarPrestamoScreen()),
          ),
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SolicitarPrestamoScreen()),
        ),
        icon: const Icon(Icons.monetization_on),
        label: const Text('Solicitar Préstamo'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BnGradientHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Deuda Total', style: TextStyle(color: Colors.white60, fontSize: 12)),
                  Text(
                    formatSoles(banking.totalDeuda),
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
                  ),
                  Text('${banking.creditos.length} créditos activos',
                      style: const TextStyle(color: Colors.white54, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const BnSectionTitle('Créditos activos'),
            const SizedBox(height: 12),
            if (banking.creditos.isEmpty)
              BnCard(
                child: Column(
                  children: [
                    Icon(Icons.credit_score, size: 48, color: context.textSecondary),
                    const SizedBox(height: 12),
                    Text('No tienes créditos activos', style: TextStyle(color: context.textSecondary)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SolicitarPrestamoScreen()),
                      ),
                      child: const Text('Solicitar un préstamo'),
                    ),
                  ],
                ),
              )
            else
              ...banking.creditos.map((c) => _creditoCard(context, c)),
          ],
        ),
      ),
    );
  }

  Widget _creditoCard(BuildContext context, dynamic c) {
    final progreso = c.montoTotal > 0 ? (c.montoTotal - c.saldoPendiente) / c.montoTotal : 0.0;
    final baseColor = Color(c.color);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: BnCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: baseColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(c.tipo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  Text(c.estado, style: const TextStyle(color: Colors.greenAccent, fontSize: 11)),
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
                      _col(context, 'Saldo pendiente', formatSoles(c.saldoPendiente)),
                      _col(context, 'Cuota mensual', formatSoles(c.cuotaMensual)),
                      _col(context, 'Tasa', '${c.tasaAnual}%'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progreso,
                      backgroundColor: context.isDark ? AppColors.darkBorder : Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation(baseColor),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('${c.cuotasPagadas}/${c.cuotasTotales} cuotas pagadas',
                      style: TextStyle(fontSize: 11, color: context.textSecondary)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => _pagarCuota(context, c),
                      child: Text('Pagar cuota ${formatSoles(c.cuotaMensual)}'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _col(BuildContext context, String label, String val) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 10, color: context.textSecondary)),
          Text(val, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: context.textPrimary)),
        ],
      );

  Future<void> _pagarCuota(BuildContext context, dynamic credito) async {
    final banking = context.read<BankingProvider>();
    final cuentas = banking.cuentas.where((c) => c.activa).toList();
    if (cuentas.isEmpty) return;

    Cuenta? cuenta = cuentas.first;
    if (cuentas.length > 1) {
      cuenta = await showDialog<Cuenta>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: const Text('Selecciona cuenta'),
          children: cuentas
              .map((c) => SimpleDialogOption(
                    onPressed: () => Navigator.pop(ctx, c),
                    child: Text('${c.tipo} - ${formatSoles(c.saldo)}'),
                  ))
              .toList(),
        ),
      );
    }
    if (cuenta == null || !context.mounted) return;

    final auth = context.read<AuthProvider>();
    final ok = await banking.pagarCredito(
      userId: auth.cliente!.id,
      creditoId: credito.id,
      cuentaOrigenId: cuenta.id,
    );

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Cuota pagada exitosamente' : (banking.error ?? 'Error al pagar')),
        backgroundColor: ok ? Colors.green.shade700 : Colors.red.shade700,
      ),
    );
  }
}
