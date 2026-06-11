import 'package:supabase_flutter/supabase_flutter.dart';

String formatSupabaseError(Object error) {
  if (error is AuthException) {
    return _mapAuthError(error);
  }
  if (error is PostgrestException) {
    return _mapPostgrestError(error);
  }

  final raw = error.toString().replaceFirst('Exception: ', '');
  if (raw.contains('Invalid login credentials') ||
      raw.contains('invalid_credentials')) {
    return 'DNI o clave incorrectos. Si es tu primera vez, regístrate primero.';
  }
  if (raw.contains('Email not confirmed') || raw.contains('email_not_confirmed')) {
    return 'Debes confirmar tu correo. En Supabase: Authentication → Providers → Email → desactiva "Confirm email".';
  }
  return raw;
}

String _mapAuthError(AuthException e) {
  switch (e.code) {
    case 'invalid_credentials':
      return 'DNI o clave incorrectos. Si es tu primera vez, regístrate primero.';
    case 'email_not_confirmed':
      return 'Tu cuenta aún no está confirmada. Desactiva "Confirm email" en Supabase o confirma el correo.';
    case 'weak_password':
      return 'La clave es muy corta. En Supabase pon mínimo 4 caracteres '
          '(Authentication → Settings) o usa una clave de 6+ caracteres.';
    case 'user_already_exists':
    case 'email_exists':
      return 'Ya existe una cuenta con este DNI.';
    case 'over_email_send_rate_limit':
      return 'Demasiados intentos de registro. Espera 30-60 minutos o desactiva '
          '"Confirm email" en Supabase → Authentication → Providers → Email.';
    case 'unexpected_failure':
      return 'Error en la base de datos de Supabase (usuarios Auth corruptos). '
          'Ejecuta el script de reparación en el SQL Editor de Supabase.';
    default:
      break;
  }

  final msg = e.message.toLowerCase();
  if (msg.contains('database error querying schema') ||
      msg.contains('querying schema')) {
    return 'Los usuarios de Auth en Supabase están mal configurados. '
        'Ejecuta el script de reparación en Supabase → SQL Editor.';
  }
  if (msg.contains('rate limit') || msg.contains('too many')) {
    return 'Demasiados intentos. Espera 30-60 minutos e inténtalo de nuevo.';
  }
  if (msg.contains('invalid login') || msg.contains('invalid_credentials')) {
    return 'DNI o clave incorrectos. Si es tu primera vez, regístrate primero.';
  }
  if (msg.contains('email not confirmed')) {
    return 'Tu cuenta aún no está confirmada. Desactiva "Confirm email" en Supabase.';
  }
  if (msg.contains('password')) {
    return 'La clave debe tener al menos 6 caracteres (requerido por Supabase).';
  }
  return e.message;
}

String _mapPostgrestError(PostgrestException e) {
  if (e.code == 'PGRST116') {
    return 'Perfil de cliente no encontrado. Intenta registrarte de nuevo.';
  }
  if (e.code == '42P01') {
    return 'Faltan tablas en Supabase. Ejecuta el script SQL en el SQL Editor.';
  }
  if (e.code == '23505') {
    return 'Ya existe un registro con esos datos.';
  }
  return e.message;
}
