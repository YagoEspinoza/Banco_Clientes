import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cliente.dart';

class AuthService {
  static const emailDomain = '@clientes.banconacion.pe';

  /// Credenciales de prueba
  static const String demoDni = '12345678';
  static const String demoPassword = '1234';

  SupabaseClient get _db => Supabase.instance.client;

  /// Email del banco generado desde el DNI (ej: 74185296 → 74185296@clientes.banconacion.pe)
  static String emailFromDni(String dni) => '$dni$emailDomain';

  String _emailFromDni(String dni) => emailFromDni(dni);

  Future<void> ensureLocalDemoUser() async {}

  Future<Cliente> register({
    required String dni,
    required String nombre,
    required String apellidos,
    required String password,
    String? telefono,
  }) async {
    if (dni.length != 8) throw Exception('El DNI debe tener 8 dígitos');
    if (password.length < 4) {
      throw Exception('La clave debe tener al menos 4 caracteres');
    }

    final email = _emailFromDni(dni);

    final response = await _db.auth.signUp(
      email: email,
      password: password,
      data: {'dni': dni, 'nombre': nombre, 'apellidos': apellidos},
    );

    final user = response.user;
    if (user == null) throw Exception('No se pudo crear la cuenta');

    if (response.session == null) {
      throw Exception(
        'Cuenta creada pero no puedes entrar aún. '
        'En Supabase: Authentication → Providers → Email → desactiva "Confirm email".',
      );
    }

    final cliente = Cliente(
      id: user.id,
      dni: dni,
      nombre: nombre,
      apellidos: apellidos,
      telefono: telefono,
      email: email,
      createdAt: DateTime.now(),
    );

    await _db.from('clientes').upsert(cliente.toJson());
    return cliente;
  }

  Future<Cliente> login({required String dni, required String password}) async {
    final response = await _db.auth.signInWithPassword(
      email: _emailFromDni(dni),
      password: password,
    );

    final user = response.user;
    if (user == null) throw Exception('Credenciales incorrectas');

    return _loadOrCreateCliente(user, fallbackDni: dni);
  }

  Future<void> logout() async {
    await _db.auth.signOut();
  }

  Future<Cliente?> getCurrentUser() async {
    final session = _db.auth.currentSession;
    if (session == null) return null;

    final data = await _db
        .from('clientes')
        .select()
        .eq('id', session.user.id)
        .maybeSingle();

    if (data == null) return null;
    return Cliente.fromJson(Map<String, dynamic>.from(data));
  }

  Future<Cliente> _loadOrCreateCliente(User user, {String? fallbackDni}) async {
    final data = await _db
        .from('clientes')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (data != null) {
      return Cliente.fromJson(Map<String, dynamic>.from(data));
    }

    final meta = user.userMetadata ?? {};
    final dni = meta['dni'] as String? ?? fallbackDni ?? user.email?.split('@').first ?? '';

    final cliente = Cliente(
      id: user.id,
      dni: dni,
      nombre: meta['nombre'] as String? ?? '',
      apellidos: meta['apellidos'] as String? ?? '',
      email: user.email,
      createdAt: DateTime.now(),
    );

    await _db.from('clientes').upsert(cliente.toJson());
    return cliente;
  }
}
