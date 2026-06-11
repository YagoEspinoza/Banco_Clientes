import 'package:flutter/foundation.dart';

import '../models/credito.dart';
import '../models/cuenta.dart';
import '../models/transaccion.dart';
import '../models/transferencia.dart';
import '../services/banking_service.dart';
import '../utils/supabase_errors.dart';

class BankingProvider extends ChangeNotifier {
  final BankingService _service = BankingService();

  List<Cuenta> _cuentas = [];
  List<Transaccion> _transacciones = [];
  List<Transferencia> _transferencias = [];
  List<Credito> _creditos = [];
  bool _loading = false;
  String? _error;

  List<Cuenta> get cuentas => _cuentas;
  List<Transaccion> get transacciones => _transacciones;
  List<Transferencia> get transferencias => _transferencias;
  List<Credito> get creditos => _creditos;
  bool get loading => _loading;
  String? get error => _error;

  double get saldoTotal => _service.getSaldoTotal(_cuentas);

  double get totalDeuda => _creditos.fold(0.0, (s, c) => s + c.saldoPendiente);

  double get ingresosMes {
    final now = DateTime.now();
    return _transacciones
        .where((t) =>
            t.tipo == 'ingreso' && t.fecha.month == now.month && t.fecha.year == now.year)
        .fold(0.0, (s, t) => s + t.monto);
  }

  double get egresosMes {
    final now = DateTime.now();
    return _transacciones
        .where((t) =>
            t.tipo == 'egreso' && t.fecha.month == now.month && t.fecha.year == now.year)
        .fold(0.0, (s, t) => s + t.monto);
  }

  Future<void> loadData(String userId) async {
    _loading = true;
    notifyListeners();
    try {
      await _service.initializeNewUser(userId);
      await _service.ensureDemoBankingData(userId);
      _cuentas = await _service.getCuentas(userId);
      _transacciones = await _service.getTransacciones(userId);
      _transferencias = await _service.getTransferencias(userId);
      _creditos = await _service.getCreditos(userId);
      _error = null;
    } catch (e) {
      _error = formatSupabaseError(e);
    }
    _loading = false;
    notifyListeners();
  }

  void reset() {
    _cuentas = [];
    _transacciones = [];
    _transferencias = [];
    _creditos = [];
    _loading = false;
    _error = null;
    notifyListeners();
  }

  Future<bool> transferir({
    required String userId,
    required String cuentaOrigenId,
    required String destinatario,
    required String banco,
    required String cuentaDestino,
    required double monto,
  }) async {
    try {
      await _service.realizarTransferencia(
        userId: userId,
        cuentaOrigenId: cuentaOrigenId,
        destinatario: destinatario,
        banco: banco,
        cuentaDestino: cuentaDestino,
        monto: monto,
      );
      await loadData(userId);
      return true;
    } catch (e) {
      _error = formatSupabaseError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> pagarCredito({
    required String userId,
    required String creditoId,
    required String cuentaOrigenId,
  }) async {
    try {
      await _service.pagarCuotaCredito(
        userId: userId,
        creditoId: creditoId,
        cuentaOrigenId: cuentaOrigenId,
      );
      await loadData(userId);
      return true;
    } catch (e) {
      _error = formatSupabaseError(e);
      notifyListeners();
      return false;
    }
  }

  Future<Credito?> solicitarPrestamo({
    required String userId,
    required double monto,
    required String motivo,
    required String tipo,
  }) async {
    try {
      final credito = await _service.solicitarPrestamo(
        userId: userId,
        montoSolicitado: monto,
        motivo: motivo,
        tipoPrestamo: tipo,
      );
      await loadData(userId);
      return credito;
    } catch (e) {
      _error = formatSupabaseError(e);
      notifyListeners();
      return null;
    }
  }

  Future<String?> crearDeposito({
    required String userId,
    required double monto,
    required String agenteId,
  }) async {
    try {
      return await _service.crearSolicitudDeposito(
        userId: userId,
        monto: monto,
        agenteId: agenteId,
      );
    } catch (e) {
      _error = formatSupabaseError(e);
      notifyListeners();
      return null;
    }
  }

  Future<bool> confirmarDeposito({
    required String userId,
    required String codigo,
    required double monto,
  }) async {
    try {
      await _service.confirmarDeposito(userId: userId, codigo: codigo, monto: monto);
      await loadData(userId);
      return true;
    } catch (e) {
      _error = formatSupabaseError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> pagarServicio({
    required String userId,
    required String cuentaOrigenId,
    required String servicio,
    required double monto,
  }) async {
    try {
      await _service.pagarServicio(
        userId: userId,
        cuentaOrigenId: cuentaOrigenId,
        servicio: servicio,
        monto: monto,
      );
      await loadData(userId);
      return true;
    } catch (e) {
      _error = formatSupabaseError(e);
      notifyListeners();
      return false;
    }
  }
}
