import 'package:flutter/foundation.dart';

import '../models/cliente.dart';
import 'banking_provider.dart';
import '../services/auth_service.dart';
import '../services/banking_service.dart';
import '../utils/supabase_errors.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final BankingService _bankingService = BankingService();

  Cliente? _cliente;
  bool _loading = false;
  String? _error;

  Cliente? get cliente => _cliente;
  bool get isLoggedIn => _cliente != null;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> checkSession() async {
    try {
      await _authService.ensureLocalDemoUser();
      _cliente = await _authService.getCurrentUser();
    } catch (_) {
      _cliente = null;
    }
    notifyListeners();
  }

  Future<bool> login(String dni, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _cliente = await _authService.login(dni: dni, password: password);
      await _bankingService.initializeNewUser(_cliente!.id);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = formatSupabaseError(e);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String dni,
    required String nombre,
    required String apellidos,
    required String password,
    String? telefono,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _cliente = await _authService.register(
        dni: dni,
        nombre: nombre,
        apellidos: apellidos,
        password: password,
        telefono: telefono,
      );
      await _bankingService.initializeNewUser(_cliente!.id);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = formatSupabaseError(e);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout(BankingProvider banking) async {
    await _authService.logout();
    _cliente = null;
    banking.reset();
    notifyListeners();
  }
}
