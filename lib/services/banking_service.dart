import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/credito.dart';
import '../models/cuenta.dart';
import '../models/transaccion.dart';
import '../models/transferencia.dart';
import '../utils/formatters.dart';

class BankingService {
  SupabaseClient get _db => Supabase.instance.client;

  Future<List<Cuenta>> getCuentas(String userId) async {
    final data = await _db
        .from('cuentas')
        .select()
        .eq('user_id', userId)
        .order('created_at');
    return data.map((e) => Cuenta.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<List<Transaccion>> getTransacciones(String userId) async {
    final data = await _db
        .from('transacciones')
        .select()
        .eq('user_id', userId)
        .order('fecha', ascending: false);
    return data.map((e) => Transaccion.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<List<Transferencia>> getTransferencias(String userId) async {
    final data = await _db
        .from('transferencias')
        .select()
        .eq('user_id', userId)
        .order('fecha', ascending: false);
    return data.map((e) => Transferencia.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<List<Credito>> getCreditos(String userId) async {
    final data = await _db
        .from('creditos')
        .select()
        .eq('user_id', userId)
        .order('prox_vencimiento');
    return data.map((e) => Credito.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  /// Crea cuentas Ahorros + Corriente con saldo 0 si el trigger de Supabase no las creó.
  Future<void> initializeNewUser(String userId) async {
    final existing = await getCuentas(userId);
    if (existing.isNotEmpty) return;

    final now = DateTime.now();
    final cuentas = [
      Cuenta(
        id: const Uuid().v4(),
        userId: userId,
        tipo: 'Ahorros',
        numero: generateAccountNumber(),
        saldo: 0,
        activa: true,
        createdAt: now,
      ),
      Cuenta(
        id: const Uuid().v4(),
        userId: userId,
        tipo: 'Corriente',
        numero: generateAccountNumber(),
        saldo: 0,
        activa: true,
        createdAt: now,
      ),
    ];

    for (final cuenta in cuentas) {
      await _saveCuenta(cuenta);
    }
  }

  Future<void> ensureDemoBankingData(String userId) async {}

  Future<Transferencia> realizarTransferencia({
    required String userId,
    required String cuentaOrigenId,
    required String destinatario,
    required String banco,
    required String cuentaDestino,
    required double monto,
  }) async {
    if (monto <= 0) throw Exception('El monto debe ser mayor a 0');

    final cuentas = await getCuentas(userId);
    final cuenta = cuentas.firstWhere(
      (c) => c.id == cuentaOrigenId,
      orElse: () => throw Exception('Cuenta no encontrada'),
    );

    if (!cuenta.activa) throw Exception('La cuenta no está activa');
    if (cuenta.saldo < monto) throw Exception('Saldo insuficiente');

    await _saveCuenta(cuenta.copyWith(saldo: cuenta.saldo - monto));

    final referencia = generateReference('TRF');
    final now = DateTime.now();

    final transferencia = Transferencia(
      id: const Uuid().v4(),
      userId: userId,
      cuentaOrigenId: cuentaOrigenId,
      destinatario: destinatario,
      banco: banco,
      cuentaDestino: cuentaDestino,
      monto: monto,
      tipo: 'egreso',
      referencia: referencia,
      fecha: now,
    );

    await _saveTransferencia(transferencia);

    await _saveTransaccion(Transaccion(
      id: const Uuid().v4(),
      userId: userId,
      cuentaId: cuentaOrigenId,
      descripcion: 'Transferencia a $destinatario',
      monto: monto,
      tipo: 'egreso',
      fecha: now,
      referencia: referencia,
    ));

    return transferencia;
  }

  Future<void> pagarCuotaCredito({
    required String userId,
    required String creditoId,
    required String cuentaOrigenId,
  }) async {
    final creditos = await getCreditos(userId);
    final credito = creditos.firstWhere(
      (c) => c.id == creditoId,
      orElse: () => throw Exception('Crédito no encontrado'),
    );

    final cuentas = await getCuentas(userId);
    final cuenta = cuentas.firstWhere(
      (c) => c.id == cuentaOrigenId,
      orElse: () => throw Exception('Cuenta no encontrada'),
    );

    if (cuenta.saldo < credito.cuotaMensual) {
      throw Exception('Saldo insuficiente para pagar la cuota');
    }

    await _saveCuenta(cuenta.copyWith(saldo: cuenta.saldo - credito.cuotaMensual));

    final nuevoSaldo = max(0.0, credito.saldoPendiente - credito.cuotaMensual);
    final nuevasCuotas = min(credito.cuotasTotales, credito.cuotasPagadas + 1);
    await _saveCredito(credito.copyWith(
      saldoPendiente: nuevoSaldo,
      cuotasPagadas: nuevasCuotas,
      estado: nuevoSaldo <= 0 ? 'Pagado' : 'Al día',
    ));

    await _saveTransaccion(Transaccion(
      id: const Uuid().v4(),
      userId: userId,
      cuentaId: cuentaOrigenId,
      descripcion: 'Pago cuota ${credito.tipo}',
      monto: credito.cuotaMensual,
      tipo: 'egreso',
      fecha: DateTime.now(),
      referencia: generateReference('PAG'),
    ));
  }

  Future<Credito> solicitarPrestamo({
    required String userId,
    required double montoSolicitado,
    required String motivo,
    required String tipoPrestamo,
  }) async {
    if (montoSolicitado < 100) throw Exception('El monto mínimo es S/ 100');
    if (montoSolicitado > 50000) throw Exception('El monto máximo es S/ 50,000');

    final montoAprobado = montoSolicitado;
    const tasaAnual = 12.5;
    final cuotasTotales = _calcularCuotas(montoAprobado);
    final cuotaMensual = _calcularCuotaMensual(montoAprobado, tasaAnual, cuotasTotales);
    final now = DateTime.now();

    final credito = Credito(
      id: const Uuid().v4(),
      userId: userId,
      tipo: tipoPrestamo,
      numero: generateReference('PREST'),
      montoTotal: montoAprobado,
      saldoPendiente: montoAprobado,
      cuotaMensual: cuotaMensual,
      tasaAnual: tasaAnual,
      cuotasTotales: cuotasTotales,
      proxVencimiento: DateTime(now.year, now.month + 1, now.day),
      color: 0xFF003087,
    );

    await _saveCredito(credito);

    final cuentas = await getCuentas(userId);
    final ahorros = cuentas.firstWhere(
      (c) => c.tipo == 'Ahorros',
      orElse: () => cuentas.first,
    );

    await _saveCuenta(ahorros.copyWith(saldo: ahorros.saldo + montoAprobado));

    await _saveTransaccion(Transaccion(
      id: const Uuid().v4(),
      userId: userId,
      cuentaId: ahorros.id,
      descripcion: 'Préstamo aprobado: $motivo',
      monto: montoAprobado,
      tipo: 'ingreso',
      fecha: now,
      referencia: credito.numero,
    ));

    return credito;
  }

  Future<String> crearSolicitudDeposito({
    required String userId,
    required double monto,
    required String agenteId,
  }) async {
    if (monto <= 0) throw Exception('El monto debe ser mayor a 0');

    final codigo = 'DEP-${DateTime.now().millisecondsSinceEpoch % 1000000}';
    await _db.from('depositos').insert({
      'id': const Uuid().v4(),
      'user_id': userId,
      'monto': monto,
      'agente_id': agenteId,
      'codigo': codigo,
      'estado': 'pendiente',
      'fecha': DateTime.now().toIso8601String(),
    });

    return codigo;
  }

  Future<void> confirmarDeposito({
    required String userId,
    required String codigo,
    required double monto,
  }) async {
    final cuentas = await getCuentas(userId);
    final ahorros = cuentas.firstWhere(
      (c) => c.tipo == 'Ahorros',
      orElse: () => cuentas.first,
    );

    await _saveCuenta(ahorros.copyWith(saldo: ahorros.saldo + monto));

    await _saveTransaccion(Transaccion(
      id: const Uuid().v4(),
      userId: userId,
      cuentaId: ahorros.id,
      descripcion: 'Depósito en agente BN',
      monto: monto,
      tipo: 'ingreso',
      fecha: DateTime.now(),
      referencia: codigo,
    ));

    await _db
        .from('depositos')
        .update({'estado': 'completado'})
        .eq('codigo', codigo)
        .eq('user_id', userId);
  }

  Future<void> pagarServicio({
    required String userId,
    required String cuentaOrigenId,
    required String servicio,
    required double monto,
  }) async {
    if (monto <= 0) throw Exception('El monto debe ser mayor a 0');

    final cuentas = await getCuentas(userId);
    final cuenta = cuentas.firstWhere((c) => c.id == cuentaOrigenId);
    if (cuenta.saldo < monto) throw Exception('Saldo insuficiente');

    await _saveCuenta(cuenta.copyWith(saldo: cuenta.saldo - monto));

    await _saveTransaccion(Transaccion(
      id: const Uuid().v4(),
      userId: userId,
      cuentaId: cuentaOrigenId,
      descripcion: 'Pago $servicio',
      monto: monto,
      tipo: 'egreso',
      fecha: DateTime.now(),
      referencia: generateReference('SRV'),
    ));
  }

  double getSaldoTotal(List<Cuenta> cuentas) =>
      cuentas.where((c) => c.activa).fold(0.0, (s, c) => s + c.saldo);

  int _calcularCuotas(double monto) {
    if (monto <= 1000) return 6;
    if (monto <= 5000) return 12;
    if (monto <= 15000) return 24;
    return 36;
  }

  double _calcularCuotaMensual(double monto, double tasaAnual, int cuotas) {
    final tasaMensual = tasaAnual / 100 / 12;
    if (tasaMensual == 0) return monto / cuotas;
    final factor = pow(1 + tasaMensual, cuotas);
    return monto * tasaMensual * factor / (factor - 1);
  }

  Future<void> _saveCuenta(Cuenta cuenta) async {
    await _db.from('cuentas').upsert(cuenta.toJson());
  }

  Future<void> _saveTransaccion(Transaccion t) async {
    await _db.from('transacciones').insert(t.toJson());
  }

  Future<void> _saveTransferencia(Transferencia t) async {
    await _db.from('transferencias').insert(t.toJson());
  }

  Future<void> _saveCredito(Credito c) async {
    await _db.from('creditos').upsert(c.toJson());
  }
}
