import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/banking_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/bn_page_scaffold.dart';
import '../widgets/bn_widgets.dart';

class CuentasScreen extends StatelessWidget {
  const CuentasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final banking = context.watch<BankingProvider>();
    final nombre = auth.cliente?.nombreCompleto ?? 'Cliente';

    return BnPageScaffold(
      title: 'Mis Cuentas',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BnGradientHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hola, $nombre 👋', style: const TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 6),
                  const Text('Saldo Total Consolidado', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  Text(
                    formatSoles(banking.saldoTotal),
                    style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const BnSectionTitle('Cuentas registradas'),
            const SizedBox(height: 12),
            ...banking.cuentas.map((c) => _cuentaCard(context, c)),
            const SizedBox(height: 24),
            const BnSectionTitle('Últimos movimientos'),
            const SizedBox(height: 12),
            if (banking.transacciones.isEmpty)
              BnCard(child: Text('Sin movimientos', style: TextStyle(color: context.textSecondary)))
            else
              ...banking.transacciones.take(10).map((t) => _movRow(context, t)),
          ],
        ),
      ),
    );
  }

  Widget _cuentaCard(BuildContext context, dynamic cuenta) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: BnCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cuenta.activa ? context.primaryColor : Colors.grey.shade700,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(cuenta.tipo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  Text(
                    cuenta.activa ? '● Activa' : '● Inactiva',
                    style: TextStyle(
                      color: cuenta.activa ? Colors.greenAccent : Colors.redAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatSoles(cuenta.saldo),
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: cuenta.activa ? context.primaryColor : context.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(cuenta.numero, style: TextStyle(fontSize: 11, color: context.textSecondary)),
                  Text('Creada: ${formatDate(cuenta.createdAt)}',
                      style: TextStyle(fontSize: 11, color: context.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _movRow(BuildContext context, dynamic t) {
    final esIngreso = t.tipo == 'ingreso';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: BnCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(esIngreso ? Icons.arrow_downward : Icons.arrow_upward,
                color: esIngreso ? Colors.green : Colors.red, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.descripcion, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  Text(formatDate(t.fecha), style: TextStyle(fontSize: 11, color: context.textSecondary)),
                ],
              ),
            ),
            Text(
              '${esIngreso ? '+' : '-'}${formatSoles(t.monto)}',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: esIngreso ? Colors.green.shade600 : Colors.red.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
