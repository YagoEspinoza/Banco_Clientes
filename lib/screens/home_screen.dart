import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/banking_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/bn_widgets.dart';
import '../widgets/theme_toggle.dart';
import 'cuentas_screen.dart';
import 'creditos_screen.dart';
import 'deposito_screen.dart';
import 'pagos_screen.dart';
import 'solicitar_prestamo_screen.dart';
import 'transferencias_screen.dart';
import 'welcome_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureDataLoaded());
  }

  Future<void> _ensureDataLoaded() async {
    final auth = context.read<AuthProvider>();
    final banking = context.read<BankingProvider>();
    if (auth.cliente != null && !banking.loading && banking.cuentas.isEmpty) {
      await banking.loadData(auth.cliente!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final banking = context.watch<BankingProvider>();
    final nombre = auth.cliente?.nombreCompleto ?? 'Cliente';
    final saldoCero = banking.saldoTotal == 0;

    return Scaffold(
      body: banking.loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: () async {
                if (auth.cliente != null) {
                  await banking.loadData(auth.cliente!.id);
                }
              },
              child: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 210,
                    pinned: true,
                    automaticallyImplyLeading: false,
                    backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
                    actions: [
                      const ThemeToggleButton(iconColor: Colors.white),
                      IconButton(
                        icon: const Icon(Icons.logout, color: Colors.white),
                        tooltip: 'Cerrar sesión',
                        onPressed: () async {
                          final bankingProv = context.read<BankingProvider>();
                          await auth.logout(bankingProv);
                          if (!context.mounted) return;
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                            (_) => false,
                          );
                        },
                      ),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        decoration: BoxDecoration(gradient: AppTheme.headerGradient(context)),
                        child: SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 48, 20, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Bienvenido,',
                                              style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13)),
                                          Text(nombre,
                                              style: const TextStyle(
                                                  color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                                        ],
                                      ),
                                    ),
                                    CircleAvatar(
                                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                                      radius: 26,
                                      child: Text(nombre[0],
                                          style: const TextStyle(
                                              color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text('Saldo total disponible',
                                    style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
                                Text(
                                  formatSoles(banking.saldoTotal),
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900),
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
                          if (saldoCero) ...[
                            _bannerSaldoCero(context),
                            const SizedBox(height: 20),
                          ],
                          const BnSectionTitle('Servicios'),
                          const SizedBox(height: 12),
                          GridView.count(
                            crossAxisCount: 3,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.9,
                            children: [
                              BnQuickAction(
                                icon: Icons.account_balance_wallet_rounded,
                                label: 'Cuentas',
                                color: Colors.blue,
                                onTap: () => _nav(context, const CuentasScreen()),
                              ),
                              BnQuickAction(
                                icon: Icons.swap_horiz_rounded,
                                label: 'Transferir',
                                color: Colors.green,
                                onTap: () => _nav(context, const TransferenciasScreen()),
                              ),
                              BnQuickAction(
                                icon: Icons.receipt_long_rounded,
                                label: 'Pagos',
                                color: Colors.purple,
                                onTap: () => _nav(context, const PagosScreen()),
                              ),
                              BnQuickAction(
                                icon: Icons.credit_score_rounded,
                                label: 'Créditos',
                                color: Colors.orange,
                                onTap: () => _nav(context, const CreditosScreen()),
                              ),
                              BnQuickAction(
                                icon: Icons.location_on_rounded,
                                label: 'Depositar',
                                color: Colors.teal,
                                onTap: () => _nav(context, const DepositoScreen()),
                              ),
                              BnQuickAction(
                                icon: Icons.monetization_on_rounded,
                                label: 'Préstamo',
                                color: Colors.amber.shade800,
                                onTap: () => _nav(context, const SolicitarPrestamoScreen()),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          const BnSectionTitle('Mis cuentas'),
                          const SizedBox(height: 12),
                          if (banking.cuentas.isEmpty)
                            BnCard(
                              child: Text('No hay cuentas', style: TextStyle(color: context.textSecondary)),
                            )
                          else
                            SizedBox(
                              height: 130,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: banking.cuentas.length,
                                separatorBuilder: (_, __) => const SizedBox(width: 12),
                                itemBuilder: (_, i) => _cuentaCard(banking.cuentas[i]),
                              ),
                            ),
                          const SizedBox(height: 24),
                          const BnSectionTitle('Resumen del mes'),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                  child: _resumenCard(context, 'Ingresos',
                                      formatSoles(banking.ingresosMes), Colors.green, Icons.trending_up)),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: _resumenCard(context, 'Egresos',
                                      formatSoles(banking.egresosMes), Colors.red, Icons.trending_down)),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: _resumenCard(context, 'Créditos',
                                      '${banking.creditos.length}', Colors.orange, Icons.credit_card)),
                            ],
                          ),
                          const SizedBox(height: 24),
                          const BnSectionTitle('Últimos movimientos'),
                          const SizedBox(height: 12),
                          if (banking.transacciones.isEmpty)
                            BnCard(
                              child: Text(
                                'Sin movimientos aún.\nDeposita en un agente BN o solicita un préstamo.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: context.textSecondary, height: 1.5),
                              ),
                            )
                          else
                            ...banking.transacciones.take(5).map((t) => _movimientoTile(context, t)),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  void _nav(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget _bannerSaldoCero(BuildContext context) {
    return BnGradientHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('¿Necesitas dinero?',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('Deposita en una agencia BN o solicita un préstamo',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _nav(context, const DepositoScreen()),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white70)),
                  icon: const Icon(Icons.map, size: 18),
                  label: const Text('Ver agentes'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _nav(context, const SolicitarPrestamoScreen()),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primary),
                  child: const Text('Préstamo'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cuentaCard(dynamic cuenta) {
    return Container(
      width: 190,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: cuenta.activa
              ? [AppColors.primaryDark, AppColors.primaryLight]
              : [Colors.grey.shade600, Colors.grey.shade800],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(cuenta.tipo, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(formatSoles(cuenta.saldo),
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
              Text(maskAccountNumber(cuenta.numero),
                  style: const TextStyle(color: Colors.white54, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _resumenCard(BuildContext context, String label, String valor, Color color, IconData icon) {
    return BnCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(valor, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 10, color: context.textSecondary)),
        ],
      ),
    );
  }

  Widget _movimientoTile(BuildContext context, dynamic t) {
    final esIngreso = t.tipo == 'ingreso';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: BnCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: (esIngreso ? Colors.green : Colors.red).withValues(alpha: 0.12),
              child: Icon(esIngreso ? Icons.south_west : Icons.north_east,
                  color: esIngreso ? Colors.green : Colors.red, size: 16),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.descripcion, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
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
