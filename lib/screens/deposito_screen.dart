import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/agente.dart';
import '../providers/auth_provider.dart';
import '../providers/banking_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/bn_widgets.dart';
import '../widgets/theme_toggle.dart';

class DepositoScreen extends StatefulWidget {
  const DepositoScreen({super.key});

  @override
  State<DepositoScreen> createState() => _DepositoScreenState();
}

class _DepositoScreenState extends State<DepositoScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _montoCtrl = TextEditingController();
  AgenteBN? _agenteSeleccionado;
  String? _codigoGenerado;
  double? _montoDeposito;
  bool _loading = false;
  String _filtroDepto = 'Todos';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _agenteSeleccionado = AgenteBN.todos.first;
  }

  @override
  void dispose() {
    _tabs.dispose();
    _montoCtrl.dispose();
    super.dispose();
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir Google Maps')),
      );
    }
  }

  Future<void> _generarCodigo() async {
    final monto = double.tryParse(_montoCtrl.text);
    if (monto == null || monto <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un monto válido')),
      );
      return;
    }
    if (_agenteSeleccionado == null) return;

    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final codigo = await context.read<BankingProvider>().crearDeposito(
          userId: auth.cliente!.id,
          monto: monto,
          agenteId: _agenteSeleccionado!.id,
        );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _codigoGenerado = codigo;
      _montoDeposito = monto;
    });
  }

  Future<void> _confirmarDeposito() async {
    if (_codigoGenerado == null || _montoDeposito == null) return;
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final ok = await context.read<BankingProvider>().confirmarDeposito(
          userId: auth.cliente!.id,
          codigo: _codigoGenerado!,
          monto: _montoDeposito!,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Depósito de ${formatSoles(_montoDeposito!)} acreditado!'),
          backgroundColor: Colors.green.shade700,
        ),
      );
      setState(() {
        _codigoGenerado = null;
        _montoDeposito = null;
        _montoCtrl.clear();
      });
    }
  }

  List<AgenteBN> get _filtrados => AgenteBN.porDepartamento(_filtroDepto);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Depositar Efectivo'),
        actions: const [ThemeToggleButton()],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(icon: Icon(Icons.list_alt), text: 'Puntos BN'),
            Tab(icon: Icon(Icons.map_outlined), text: 'Mapa'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _tabLista(context),
          _tabMapa(context),
        ],
      ),
    );
  }

  Widget _tabLista(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _pasosDeposito(context),
          const SizedBox(height: 20),
          _filtroChips(),
          const SizedBox(height: 12),
          BnSectionTitle('${_filtrados.length} puntos de atención'),
          const SizedBox(height: 10),
          ..._filtrados.map(_agenteCard),
          const SizedBox(height: 20),
          _seccionMonto(context),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _tabMapa(BuildContext context) {
    final agente = _agenteSeleccionado ?? AgenteBN.todos.first;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BnGradientHeader(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.map, color: Colors.white, size: 28),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Ubicaciones oficiales BN',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Agencias y agentes autorizados del Banco de la Nación en Perú',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _mapaPreview(context, agente),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _launchUrl(agente.directionsUrl),
                  icon: const Icon(Icons.directions),
                  label: const Text('Cómo llegar'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _launchUrl(agente.mapsUrl),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Abrir Maps'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          BnSectionTitle('Selecciona punto cercano'),
          const SizedBox(height: 10),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filtrados.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final a = _filtrados[i];
                final sel = _agenteSeleccionado?.id == a.id;
                return GestureDetector(
                  onTap: () => setState(() => _agenteSeleccionado = a),
                  child: Container(
                    width: 160,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary : context.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: sel ? AppColors.primary : context.borderColor,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.distrito,
                          style: TextStyle(
                            color: sel ? Colors.white70 : context.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          a.nombre,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: sel ? Colors.white : context.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          ..._filtrados.take(6).map((a) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: const Icon(Icons.account_balance, color: AppColors.primary, size: 20),
                ),
                title: Text(a.nombre, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                subtitle: Text('${a.direccion}\n${a.horario}', style: const TextStyle(fontSize: 11)),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(Icons.navigation, color: AppColors.primary),
                  onPressed: () => _launchUrl(a.directionsUrl),
                ),
              )),
        ],
      ),
    );
  }

  Widget _mapaPreview(BuildContext context, AgenteBN agente) {
    return BnCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              gradient: LinearGradient(
                colors: context.isDark
                    ? [const Color(0xFF1A3A5C), const Color(0xFF0D2137)]
                    : [const Color(0xFFE3F2FD), const Color(0xFFBBDEFB)],
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Icon(Icons.map, size: 80, color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_pin, color: Colors.red, size: 40),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: context.cardBg,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8),
                          ],
                        ),
                        child: Text(
                          agente.distrito,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                        ),
                      ),
                    ],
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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        agente.tipo,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(agente.departamento, style: TextStyle(color: context.textSecondary, fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(agente.nombre, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 4),
                Text(agente.direccion, style: TextStyle(color: context.textSecondary, fontSize: 13)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.schedule, size: 14, color: context.textSecondary),
                    const SizedBox(width: 4),
                    Text(agente.horario, style: TextStyle(color: context.textSecondary, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pasosDeposito(BuildContext context) {
    return BnCard(
      color: AppColors.primary.withValues(alpha: context.isDark ? 0.2 : 0.06),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('¿Cómo depositar?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          SizedBox(height: 12),
          _Paso(num: '1', text: 'Elige un agente o agencia BN cercana'),
          _Paso(num: '2', text: 'Genera tu código con el monto a depositar'),
          _Paso(num: '3', text: 'Ve al punto y presenta tu código'),
          _Paso(num: '4', text: 'Confirma el depósito en la app'),
        ],
      ),
    );
  }

  Widget _filtroChips() {
    final deptos = ['Todos', ...AgenteBN.departamentos];
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: deptos.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final d = deptos[i];
          final sel = _filtroDepto == d;
          return FilterChip(
            label: Text(d, style: const TextStyle(fontSize: 12)),
            selected: sel,
            onSelected: (_) => setState(() => _filtroDepto = d),
          );
        },
      ),
    );
  }

  Widget _seccionMonto(BuildContext context) {
    return BnCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BnSectionTitle('Monto a depositar'),
          const SizedBox(height: 12),
          TextField(
            controller: _montoCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Monto (S/)',
              prefixIcon: Icon(Icons.payments_outlined),
            ),
          ),
          const SizedBox(height: 16),
          if (_codigoGenerado != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.green.shade300),
              ),
              child: Column(
                children: [
                  const Icon(Icons.qr_code_2, size: 48, color: AppColors.primary),
                  const SizedBox(height: 8),
                  Text('Código: $_codigoGenerado',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 2)),
                  const SizedBox(height: 4),
                  Text('En: ${_agenteSeleccionado?.nombre ?? ""}',
                      textAlign: TextAlign.center, style: TextStyle(color: context.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _confirmarDeposito,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
                icon: const Icon(Icons.check_circle),
                label: const Text('Confirmar depósito recibido'),
              ),
            ),
          ] else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _generarCodigo,
                icon: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.qr_code),
                label: const Text('Generar código de depósito'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _agenteCard(AgenteBN agente) {
    final selected = _agenteSeleccionado?.id == agente.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: BnCard(
      onTap: () => setState(() => _agenteSeleccionado = agente),
      padding: const EdgeInsets.all(14),
      border: Border.all(
        color: selected ? AppColors.primary : Colors.transparent,
        width: 2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primary
                  : AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              agente.tipo == 'Agencia' ? Icons.account_balance : Icons.storefront,
              color: selected ? Colors.white : AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(agente.tipo,
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    ),
                    const SizedBox(width: 6),
                    Text(agente.departamento, style: TextStyle(fontSize: 10, color: context.textSecondary)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(agente.nombre, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                Text(agente.direccion, style: TextStyle(fontSize: 11, color: context.textSecondary)),
                Text(agente.horario, style: TextStyle(fontSize: 10, color: context.textSecondary)),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                icon: const Icon(Icons.navigation, color: AppColors.primary, size: 22),
                tooltip: 'Cómo llegar',
                onPressed: () => _launchUrl(agente.directionsUrl),
              ),
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? AppColors.primary : Colors.grey,
                size: 20,
              ),
            ],
          ),
        ],
      ),
    ),
    );
  }
}

class _Paso extends StatelessWidget {
  final String num;
  final String text;

  const _Paso({required this.num, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: AppColors.primary,
            child: Text(num, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }
}
