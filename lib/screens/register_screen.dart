import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../providers/banking_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/bn_page_scaffold.dart';
import '../widgets/bn_widgets.dart';
import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dniCtrl = TextEditingController();
  final _nombreCtrl = TextEditingController();
  final _apellidosCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _dniCtrl.addListener(() => setState(() {}));
  }

  String get _correoBanco {
    final dni = _dniCtrl.text.trim();
    if (dni.length != 8) return '—';
    return AuthService.emailFromDni(dni);
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      dni: _dniCtrl.text.trim(),
      nombre: _nombreCtrl.text.trim(),
      apellidos: _apellidosCtrl.text.trim(),
      password: _passCtrl.text,
      telefono: _telefonoCtrl.text.trim().isEmpty ? null : _telefonoCtrl.text.trim(),
    );
    if (!mounted) return;

    if (ok) {
      await context.read<BankingProvider>().loadData(auth.cliente!.id);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Cuenta creada! Tu saldo inicial es S/ 0.00')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.error ?? 'Error al crear la cuenta'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  void dispose() {
    _dniCtrl.dispose();
    _nombreCtrl.dispose();
    _apellidosCtrl.dispose();
    _telefonoCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthProvider>().loading;

    return BnPageScaffold(
      title: 'Crear Cuenta',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BnCard(
                color: context.primaryColor.withValues(alpha: context.isDark ? 0.15 : 0.08),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: context.primaryColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Tu cuenta iniciará con S/ 0.00. Podrás depositar en un agente BN o solicitar un préstamo.',
                        style: TextStyle(fontSize: 13, color: context.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _field(_dniCtrl, 'DNI (8 dígitos)', Icons.badge_outlined,
                  keyboard: TextInputType.number, maxLen: 8, validator: (v) {
                if (v == null || v.length != 8) return 'Ingresa un DNI válido de 8 dígitos';
                return null;
              }),
              const SizedBox(height: 10),
              BnCard(
                color: context.primaryColor.withValues(alpha: context.isDark ? 0.12 : 0.06),
                child: Row(
                  children: [
                    Icon(Icons.email_outlined, color: context.primaryColor, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Correo del banco (automático)',
                            style: TextStyle(fontSize: 11, color: context.textSecondary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _correoBanco,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: context.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _field(_nombreCtrl, 'Nombres', Icons.person_outline, validator: (v) {
                if (v == null || v.isEmpty) return 'Ingresa tus nombres';
                return null;
              }),
              const SizedBox(height: 14),
              _field(_apellidosCtrl, 'Apellidos', Icons.person_outline, validator: (v) {
                if (v == null || v.isEmpty) return 'Ingresa tus apellidos';
                return null;
              }),
              const SizedBox(height: 14),
              _field(_telefonoCtrl, 'Teléfono (opcional)', Icons.phone_outlined,
                  keyboard: TextInputType.phone),
              const SizedBox(height: 14),
              _field(_passCtrl, 'Clave de acceso', Icons.lock_outline,
                  obscure: _obscure,
                  suffix: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  validator: (v) {
                if (v == null || v.length < 4) return 'Mínimo 4 caracteres';
                return null;
              }),
              const SizedBox(height: 14),
              _field(_confirmCtrl, 'Confirmar clave', Icons.lock_outline, obscure: true,
                  validator: (v) {
                if (v != _passCtrl.text) return 'Las claves no coinciden';
                return null;
              }),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: loading ? null : _register,
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)
                      : const Text('Crear mi cuenta'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType? keyboard,
    int? maxLen,
    bool obscure = false,
    Widget? suffix,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      maxLength: maxLen,
      obscureText: obscure,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
      ),
    );
  }
}
