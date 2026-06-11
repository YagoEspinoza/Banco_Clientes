import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/banking_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/bn_page_scaffold.dart';
import '../widgets/bn_widgets.dart';

class SolicitarPrestamoScreen extends StatefulWidget {
  const SolicitarPrestamoScreen({super.key});

  @override
  State<SolicitarPrestamoScreen> createState() => _SolicitarPrestamoScreenState();
}

class _SolicitarPrestamoScreenState extends State<SolicitarPrestamoScreen> {
  final _pageCtrl = PageController();
  int _paso = 0;
  final _montoCtrl = TextEditingController();
  final _motivoCtrl = TextEditingController();
  String _tipoPrestamo = 'Préstamo Personal';
  bool _procesando = false;
  double? _montoAprobado;

  static const _tipos = [
    'Préstamo Personal',
    'Préstamo de Consumo',
    'Préstamo Rápido',
    'Microcrédito',
  ];

  @override
  void dispose() {
    _pageCtrl.dispose();
    _montoCtrl.dispose();
    _motivoCtrl.dispose();
    super.dispose();
  }

  void _siguiente() {
    if (_paso == 0) {
      final monto = double.tryParse(_montoCtrl.text);
      if (monto == null || monto < 100) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ingresa un monto mínimo de S/ 100')),
        );
        return;
      }
      if (_motivoCtrl.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Describe el motivo del préstamo')),
        );
        return;
      }
    }
    if (_paso < 3) {
      setState(() => _paso++);
      _pageCtrl.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
      if (_paso == 2) _procesarSolicitud();
    }
  }

  Future<void> _procesarSolicitud() async {
    final auth = context.read<AuthProvider>();
    final banking = context.read<BankingProvider>();
    final monto = double.parse(_montoCtrl.text);
    final motivo = _motivoCtrl.text.trim();

    setState(() => _procesando = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final credito = await banking.solicitarPrestamo(
          userId: auth.cliente!.id,
          monto: monto,
          motivo: motivo,
          tipo: _tipoPrestamo,
        );

    if (!mounted) return;
    setState(() {
      _procesando = false;
      _montoAprobado = credito?.montoTotal;
      _paso = 3;
    });
    _pageCtrl.animateToPage(3, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    final cliente = context.watch<AuthProvider>().cliente;

    return BnPageScaffold(
      title: 'Solicitar Préstamo',
      body: Column(
        children: [
          _indicadorPasos(),
          Expanded(
            child: PageView(
              controller: _pageCtrl,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _pasoMonto(),
                _pasoConfirmacion(cliente?.nombreCompleto ?? ''),
                _pasoProcesando(),
                _pasoAprobado(),
              ],
            ),
          ),
          if (_paso < 2)
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _siguiente,
                  child: Text(_paso == 0 ? 'Continuar' : 'Solicitar préstamo',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          if (_paso == 3)
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Volver al inicio',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _indicadorPasos() {
    const labels = ['Monto', 'Confirmar', 'Evaluar', 'Aprobado'];
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: List.generate(4, (i) {
          final activo = i <= _paso;
          return Expanded(
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: activo ? context.primaryColor : context.borderColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: activo
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : Text('${i + 1}', style: const TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(labels[i], style: TextStyle(fontSize: 9, color: activo ? context.primaryColor : context.textSecondary)),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _pasoMonto() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('¿Cuánto necesitas?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.textPrimary)),
          const SizedBox(height: 8),
          Text('Solicita un préstamo y recibe el dinero al instante en tu cuenta',
              style: TextStyle(color: context.textSecondary)),
          const SizedBox(height: 24),
          DropdownButtonFormField<String>(
            initialValue: _tipoPrestamo,
            decoration: const InputDecoration(
              labelText: 'Tipo de préstamo',
            ),
            items: _tipos.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
            onChanged: (v) => setState(() => _tipoPrestamo = v!),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _montoCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Monto solicitado (S/)',
              hintText: 'Ej: 1000',
              prefixIcon: Icon(Icons.attach_money),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _motivoCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Motivo del préstamo',
              hintText: 'Ej: Compra en línea, emergencia médica...',
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.orange),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Monto mínimo: S/ 100 | Máximo: S/ 50,000. Evaluación instantánea.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pasoConfirmacion(String nombre) {
    final monto = double.tryParse(_montoCtrl.text) ?? 0;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Confirma tu solicitud', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          _resumenRow('Solicitante', nombre),
          _resumenRow('Tipo', _tipoPrestamo),
          _resumenRow('Monto', formatSoles(monto)),
          _resumenRow('Motivo', _motivoCtrl.text),
          const SizedBox(height: 20),
            BnCard(
              child: Column(
                children: [
                  Icon(Icons.verified_user, color: context.primaryColor, size: 40),
                  const SizedBox(height: 8),
                  Text(
                    'Al confirmar, evaluaremos tu solicitud de forma instantánea',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: context.textSecondary),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _pasoProcesando() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 80,
            height: 80,
            child: CircularProgressIndicator(strokeWidth: 6),
          ),
          const SizedBox(height: 24),
          Text(
            _procesando ? 'Evaluando tu solicitud...' : 'Procesando...',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text('Verificando historial crediticio', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _pasoAprobado() {
    final saldo = context.watch<BankingProvider>().saldoTotal;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_circle, color: Colors.green.shade600, size: 60),
            ),
            const SizedBox(height: 24),
            const Text('¡Préstamo Aprobado!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            Text(
              formatSoles(_montoAprobado ?? 0),
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w900,
                color: context.primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text('El monto ha sido acreditado en tu cuenta de Ahorros',
                textAlign: TextAlign.center, style: TextStyle(color: context.textSecondary)),
            const SizedBox(height: 24),
            BnCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Saldo actual: ', style: TextStyle(color: context.textSecondary)),
                  Text(
                    formatSoles(saldo),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.primaryColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resumenRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: context.textSecondary)),
            Flexible(
              child: Text(value, textAlign: TextAlign.end,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );
}
