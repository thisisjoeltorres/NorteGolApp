import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ── Modelo de sesión local ────────────────────────────────────
class UsuarioSesion {
  final String id;
  final String email;
  final String nombreCompleto;
  final String numeroDocumento;
  final RolUsuario rol;

  const UsuarioSesion({
    required this.id,
    required this.email,
    required this.nombreCompleto,
    required this.numeroDocumento,
    required this.rol,
  });

  bool get esEntrenador => rol == RolUsuario.entrenador;
  bool get esArbitro    => rol == RolUsuario.arbitro;
  bool get esJugador    => rol == RolUsuario.jugador;
  bool get esStaff      => esEntrenador || esArbitro;

  Map<String, String> toMap() => {
    'id':               id,
    'email':            email,
    'nombre_completo':  nombreCompleto,
    'numero_documento': numeroDocumento,
    'rol':              rol.name,
  };

  factory UsuarioSesion.fromMap(Map<String, String> map) => UsuarioSesion(
    id:               map['id']!,
    email:            map['email']!,
    nombreCompleto:   map['nombre_completo']!,
    numeroDocumento:  map['numero_documento']!,
    rol:              RolUsuario.fromString(map['rol']!),
  );
}

enum RolUsuario {
  entrenador,
  arbitro,
  jugador;

  static RolUsuario fromString(String value) {
    return RolUsuario.values.firstWhere(
          (r) => r.name == value,
      orElse: () => RolUsuario.jugador,
    );
  }
}

// ── Claves de SharedPreferences ───────────────────────────────
abstract class _PrefsKeys {
  static const String id              = 'ng_user_id';
  static const String email           = 'ng_user_email';
  static const String nombreCompleto  = 'ng_user_nombre';
  static const String documento       = 'ng_user_documento';
  static const String rol             = 'ng_user_rol';
}

// ── Servicio principal ────────────────────────────────────────
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;

  // Flujo completo de login:
  //  1. Llama a fn_email_por_documento(documento) → obtiene email
  //  2. Hace signInWithPassword(email, password)
  //  3. Consulta public.usuarios para obtener rol y nombre
  //  4. Guarda todo en SharedPreferences
  //  5. Devuelve el UsuarioSesion
  //
  Future<UsuarioSesion> login({
    required String documento,
    required String password,
  }) async {
    // Paso 1: obtener email a partir del documento
    final emailResult = await _supabase
        .rpc('fn_email_por_documento', params: {'p_documento': documento.trim()});

    if (emailResult == null) {
      throw const AuthException(
        'No existe un usuario con ese número de documento.',
      );
    }

    final String email = emailResult as String;

    // Paso 2: autenticar con Supabase Auth
    final AuthResponse authResponse = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    if (authResponse.user == null) {
      throw const AuthException('Credenciales incorrectas.');
    }

    // Paso 3: obtener datos completos del usuario desde public.usuarios
    final List<dynamic> rows = await _supabase
        .from('usuarios')
        .select('id, email, nombre_completo, numero_documento, rol')
        .eq('id', authResponse.user!.id)
        .limit(1);

    if (rows.isEmpty) {
      throw const AuthException(
        'Usuario autenticado pero sin perfil en la base de datos. '
            'Contacta al administrador.',
      );
    }

    final Map<String, dynamic> userData = rows.first;

    final sesion = UsuarioSesion(
      id:               userData['id'] as String,
      email:            userData['email'] as String,
      nombreCompleto:   userData['nombre_completo'] as String,
      numeroDocumento:  userData['numero_documento'] as String,
      rol:              RolUsuario.fromString(userData['rol'] as String),
    );

    // Paso 4: guardar en SharedPreferences
    await _guardarSesion(sesion);

    return sesion;
  }

  // ── Logout ─────────────────────────────────────────────────
  Future<void> logout() async {
    await _supabase.auth.signOut();
    await _borrarSesion();
  }

  // Sesión guardada (para auto-login al abrir la app)
  Future<UsuarioSesion?> sesionGuardada() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_PrefsKeys.id);
    if (id == null) return null;

    // Verificar que la sesión de Supabase sigue activa
    final session = _supabase.auth.currentSession;
    if (session == null || session.isExpired) {
      await _borrarSesion();
      return null;
    }

    return UsuarioSesion.fromMap({
      'id':               id,
      'email':            prefs.getString(_PrefsKeys.email)!,
      'nombre_completo':  prefs.getString(_PrefsKeys.nombreCompleto)!,
      'numero_documento': prefs.getString(_PrefsKeys.documento)!,
      'rol':              prefs.getString(_PrefsKeys.rol)!,
    });
  }

  // Privados
  Future<void> _guardarSesion(UsuarioSesion sesion) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_PrefsKeys.id,             sesion.id);
    await prefs.setString(_PrefsKeys.email,          sesion.email);
    await prefs.setString(_PrefsKeys.nombreCompleto, sesion.nombreCompleto);
    await prefs.setString(_PrefsKeys.documento,      sesion.numeroDocumento);
    await prefs.setString(_PrefsKeys.rol,            sesion.rol.name);
  }

  Future<void> _borrarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_PrefsKeys.id);
    await prefs.remove(_PrefsKeys.email);
    await prefs.remove(_PrefsKeys.nombreCompleto);
    await prefs.remove(_PrefsKeys.documento);
    await prefs.remove(_PrefsKeys.rol);
  }
}