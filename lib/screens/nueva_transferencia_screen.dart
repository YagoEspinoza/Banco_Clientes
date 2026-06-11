import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cuenta.dart';
import '../providers/auth_provider.dart';
import '../providers/banking_provider.dart';
import '../widgets/bn_page_scaffold.dart';
import '../widgets/bn_widgets.dart';

class NuevaTransferenciaScreen extends StatefulWidget {
  final String? destinatarioPre;
  final String? bancoPre;

  const NuevaTransferenciaScreen({super.key, this.destinatarioPre, this.bancoPre});

  @override
  State<NuevaTransferenciaScreen> createState() => _NuevaTransferenciaScreenState();
}

class _NuevaTransferenciaScreenState extends State<NuevaTransferenciaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _destCtrl = TextEditingController();
  final _cuentaCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();
  String _banco = 'Banco de la Nación';
  Cuenta? _cuentaSeleccionada;
  bool _loading = false;

  static const _bancos = [
    'Banco de la Nación',
    'BCP',
    'Interbank',
    'BBVA',
    'Scotiabank',
    'BanBif',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.destinatarioPre != null) _destCtrl.text = widget.destinatarioPre!;
    if (widget.bancoPre != null) _banco = widget.bancoPre!;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_cuentaSeleccionada == null) {
      final cuentas = context.read<BankingProvider>().cuentas.where((c) => c.activa).toList();
      if (cuentas.isNotEmpty) _cuentaSeleccionada = cuentas.first;
    }
  }

  @override
  void dispose() {
    _destCtrl.dispose();
    _cuentaCtrl.dispose();
    _montoCtrl.dispose();
    super.dispose();
  }

  Future<void> _transferir() async {
    if (!_formKey.currentState!.validate() || _cuentaSeleccionada == null) return;

    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final banking = context.read<BankingProvider>();
    final monto = double.parse(_montoCtrl.text);

    final ok = await banking.transferir(
      userId: auth.cliente!.id,
      cuentaOrigenId: _cuentaSeleccionada!.id,
      destinatario: _destCtrl.text.trim(),
      banco: _banco,
      cuentaDestino: _cuentaCtrl.text.trim(),
      monto: monto,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Transferencia de S/ ${monto.toStringAsFixed(2)} realizada con éxito'),
          backgroundColor: Colors.green.shade700,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(banking.error ?? 'Error en la transferencia'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cuentas = context.watch<BankingProvider>().cuentas.where((c) => c.activa).toList();

    return BnPageScaffold(
      title: 'Nueva Transferencia',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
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
                        subtitle: Text(c.numero, style: const TextStyle(fontSize: 11)),
                        value: c,
                        groupValue: _cuentaSeleccionada,
                        onChanged: (v) => setState(() => _cuentaSeleccionada = v),
                      )).toList(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _destCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre del destinatario',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Ingresa el destinatario' : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _banco,
                decoration: const InputDecoration(
                  labelText: 'Banco destino',
                  prefixIcon: Icon(Icons.account_balance),
                ),
                items: _bancos.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                onChanged: (v) => setState(() => _banco = v!),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _cuentaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Número de cuenta destino',
                  prefixIcon: Icon(Icons.credit_card),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Ingresa la cuenta destino' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _montoCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Monto (S/)',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Ingresa el monto';
                  final m = double.tryParse(v);
                  if (m == null || m <= 0) return 'Monto inválido';
                  if (_cuentaSeleccionada != null && m > _cuentaSeleccionada!.saldo) {
                    return 'Saldo insuficiente';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _transferir,
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Text('Confirmar Transferencia'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
