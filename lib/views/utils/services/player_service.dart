import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';

class PlayerService {
  static final PlayerService _instance = PlayerService._internal();
  factory PlayerService() => _instance;
  PlayerService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;

  // Generador de contraseña segura
  // 10 caracteres: letras mayúsculas, minúsculas y dígitos.
  // Sin símbolos raros para que sea fácil de dictar/escribir.
  // Siempre garantiza al menos 1 mayúscula, 1 minúscula y 1 dígito.
  String _generarPassword() {
    const upper   = 'ABCDEFGHJKLMNPQRSTUVWXYZ';   // sin I y O (confunden con 1 y 0)
    const lower   = 'abcdefghjkmnpqrstuvwxyz';     // sin i, l, o
    const digits  = '23456789';                     // sin 0 y 1
    const all     = upper + lower + digits;

    final rng = Random.secure();

    // Garantizar al menos uno de cada tipo
    final chars = [
      upper [rng.nextInt(upper.length)],
      lower [rng.nextInt(lower.length)],
      digits[rng.nextInt(digits.length)],
      // 7 caracteres adicionales aleatorios
      for (int i = 0; i < 7; i++) all[rng.nextInt(all.length)],
    ]..shuffle(rng);

    return chars.join();
  }

  // Devuelve las credenciales generadas para mostrarlas al entrenador.
  Future<({String email, String password})> crearJugador({
    required String numeroDocumento,
    required String nombre,
    int?    numeroDorsal,
    String? posicion,
    double? masaCorporal,
    double? talla,
    int?    edad,
    int?    fcReposo,
    String? presionArterial,
    double? saturacionOxigeno,
    double? porcentajeGrasa,
    double? indiceCinturaCadera,
    double? fuerzaPresilDer,
    double? fuerzaPresilIzq,
    double? flexibilidad,
    double? vo2Maximo,
    double? metEsfuerzo,
    String? clasificacionEsfuerzo,
    double? recuperacionPostEsfuerzoFc,
    double? porcentajeRecuperacion,
    double? vatiosMovidos,
    int?    fcDuranteTest,
    double? pctFcDuranteTest,
  }) async {
    final email    = '$numeroDocumento@nortegol.com';
    final password = _generarPassword();

    // Crear en Auth via RPC
    final authResult = await _supabase.rpc(
      'fn_crear_usuario_auth',
      params: {
        'p_email':           email,
        'p_password':        password,
        'p_nombre_completo': nombre,
        'p_documento':       numeroDocumento,
      },
    );

    if (authResult == null) {
      throw Exception('Error al crear las credenciales del jugador.');
    }

    final String nuevoUserId = authResult as String;

    // Insertar en miembros
    await _supabase.from('miembros').insert({
      'numero_documento': numeroDocumento,
      'nombre':           nombre,
      'fk_usuario':       nuevoUserId,
      if (numeroDorsal  != null) 'numero_dorsal': numeroDorsal,
      if (posicion      != null) 'posicion':       posicion,
      if (masaCorporal  != null) 'masa_corporal':  masaCorporal,
      if (talla         != null) 'talla':          talla,
      if (edad          != null) 'edad':           edad,
      if (fcReposo      != null) 'fc_reposo':      fcReposo,
      if (presionArterial       != null) 'presion_arterial':             presionArterial,
      if (saturacionOxigeno     != null) 'saturacion_oxigeno':           saturacionOxigeno,
      if (porcentajeGrasa       != null) 'porcentaje_grasa':             porcentajeGrasa,
      if (indiceCinturaCadera   != null) 'indice_cintura_cadera':        indiceCinturaCadera,
      if (fuerzaPresilDer       != null) 'fuerza_presil_mano_derecha':   fuerzaPresilDer,
      if (fuerzaPresilIzq       != null) 'fuerza_presil_mano_izquierda': fuerzaPresilIzq,
      if (flexibilidad          != null) 'flexibilidad':                 flexibilidad,
      if (vo2Maximo             != null) 'vo2_maximo':                   vo2Maximo,
      if (metEsfuerzo           != null) 'met_esfuerzo':                 metEsfuerzo,
      if (clasificacionEsfuerzo != null) 'clasificacion_esfuerzo':       clasificacionEsfuerzo,
      if (recuperacionPostEsfuerzoFc != null) 'recuperacion_post_esfuerzo_fc': recuperacionPostEsfuerzoFc,
      if (porcentajeRecuperacion     != null) 'porcentaje_recuperacion':       porcentajeRecuperacion,
      if (vatiosMovidos    != null) 'vatios_movidos':      vatiosMovidos,
      if (fcDuranteTest    != null) 'fc_durante_test':     fcDuranteTest,
      if (pctFcDuranteTest != null) 'pct_fc_durante_test': pctFcDuranteTest,
    });

    // Devolver credenciales para mostrar al entrenador
    return (email: email, password: password);
  }

  Future<List<Map<String, dynamic>>> listarMiembros() async {
    final data = await _supabase
        .from('miembros')
        .select('''
          pk_id_miembro,
          numero_documento,
          nombre,
          numero_dorsal,
          posicion,
          fk_id_equipo,
          fk_usuario,
          equipos ( nombre_equipo, clubes ( nombre_club ) )
        ''')
        .order('nombre', ascending: true);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> actualizarMiembro({
    required int idMiembro,
    required Map<String, dynamic> campos,
  }) async {
    await _supabase
        .from('miembros')
        .update(campos)
        .eq('pk_id_miembro', idMiembro);
  }
}