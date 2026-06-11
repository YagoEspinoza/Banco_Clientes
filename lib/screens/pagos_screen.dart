import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cuenta.dart';
import '../providers/auth_provider.dart';
import '../providers/banking_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/bn_page_scaffold.dart';
import '../widgets/bn_widgets.dart';

class PagosScreen extends StatefulWidget {
  const PagosScreen({super.key});

  @override
  State<PagosScreen> createState() => _PagosScreenState();
}

class _PagosScreenState extends State<PagosScreen> {
  static const _servicios = [
    {'nombre': 'SEDAPAL (Agua)', 'monto': 85.0, 'icon': Icons.water_drop},
    {'nombre': 'ENEL (Luz)', 'monto': 145.0, 'icon': Icons.lightbulb},
    {'nombre': 'Movistar', 'monto': 49.90, 'icon': Icons.phone_android},
    {'nombre': 'Claro', 'monto': 39.90, 'icon': Icons.wifi},
    {'nombre': 'SUNAT', 'monto': 320.0, 'icon': Icons.account_balance},
  ];

  Cuenta? _cuentaSeleccionada;
  bool _loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_cuentaSeleccionada == null) {
      final cuentas = context.read<BankingProvider>().cuentas.where((c) => c.activa).toList();
      if (cuentas.isNotEmpty) _cuentaSeleccionada = cuentas.first;
    }
  }

  Future<void> _pagar(String servicio, double monto) async {
    if (_cuentaSeleccionada == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar pago'),
        content: Text('¿Pagar S/ ${monto.toStringAsFixed(2)} de $servicio?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Pagar')),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final ok = await context.read<BankingProvider>().pagarServicio(
          userId: auth.cliente!.id,
          cuentaOrigenId: _cuentaSeleccionada!.id,
          servicio: servicio,
          monto: monto,
        );
    if (!mounted) return;
    setState(() => _loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Pago de $servicio realizado' : 'Error: saldo insuficiente'),
        backgroundColor: ok ? Colors.green.shade700 : Colors.red.shade700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cuentas = context.watch<BankingProvider>().cuentas.where((c) => c.activa).toList();

    return BnPageScaffold(
      title: 'Pagos de Servicios',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BnSectionTitle('Cuenta de origen'),
            const SizedBox(height: 8),
            BnCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: cuentas.map((c) => RadioListTile<Cuenta>(
                      title: Text('${c.tipo} - S/ ${c.saldo.toStringAsFixed(2)}'),
                      value: c,
                      groupValue: _cuentaSeleccionada,
                      onChanged: (v) => setState(() => _cuentaSeleccionada = v),
                    )).toList(),
              ),
            ),
            const SizedBox(height: 20),
            const BnSectionTitle('Servicios disponibles'),
            const SizedBox(height: 12),
            if (_loading) const Center(child: CircularProgressIndicator()),
            ..._servicios.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: BnCard(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: context.primaryColor.withValues(alpha: 0.12),
                        child: Icon(s['icon'] as IconData, color: context.primaryColor),
                      ),
                      title: Text(s['nombre'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
                      trailing: ElevatedButton(
                        onPressed: _loading
                            ? null
                            : () => _pagar(s['nombre'] as String, s['monto'] as double),
                        child: Text('S/ ${(s['monto'] as double).toStringAsFixed(2)}'),
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
