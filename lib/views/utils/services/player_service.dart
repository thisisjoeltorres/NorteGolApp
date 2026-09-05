import 'dart:convert';
import 'dart:math';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class PlayerService {
  static final PlayerService _instance = PlayerService._internal();
  factory PlayerService() => _instance;
  PlayerService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;

  // URL base del proyecto (sin /rest/v1)

  // Para desarrollo, utilizar estas variables.
  String get _projectUrl => dotenv.env['SUPABASE_URL']!;
  String get _serviceKey => dotenv.env['SUPABASE_SERVICE_ROLE_KEY']!;

  // Para el build, usar estas.
  // String get _projectUrl => const String.fromEnvironment('SUPABASE_URL');
  // String get _serviceKey => const String.fromEnvironment('SUPABASE_SERVICE_ROLE_KEY');

  String _generarPassword() {
    const upper  = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const lower  = 'abcdefghjkmnpqrstuvwxyz';
    const digits = '23456789';
    const all    = upper + lower + digits;
    final rng    = Random.secure();
    final chars  = [
      upper [rng.nextInt(upper.length)],
      lower [rng.nextInt(lower.length)],
      digits[rng.nextInt(digits.length)],
      for (int i = 0; i < 7; i++) all[rng.nextInt(all.length)],
    ]..shuffle(rng);
    return chars.join();
  }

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

    // Crear usuario via Admin API (evita problemas con GoTrue)
    final response = await http.post(
      Uri.parse('$_projectUrl/auth/v1/admin/users'),
      headers: {
        'Content-Type':  'application/json',
        'apikey':        _serviceKey,
        'Authorization': 'Bearer $_serviceKey',
      },
      body: jsonEncode({
        'email':            email,
        'password':         password,
        'email_confirm':    true,
        'user_metadata': {
          'nombre_completo': nombre,
          'rol':             'jugador',
        },
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Error al crear usuario en Auth.');
    }

    final authUser = jsonDecode(response.body);
    final String nuevoUserId = authUser['id'] as String;

    // Actualizar numero_documento en public.usuarios
    // (el trigger ya creó la fila, solo falta el documento)
    await _supabase
        .from('usuarios')
        .update({'numero_documento': numeroDocumento})
        .eq('id', nuevoUserId);

    // Insertar en miembros
    await _supabase.from('miembros').insert({
      'numero_documento': numeroDocumento,
      'nombre':           nombre,
      'fk_usuario':       nuevoUserId,
      'password_temporal': password,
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
          password_temporal,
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

  Future<void> eliminarJugador({
    required int     idMiembro,
    required String? fkUsuario,
  }) async {
    await _supabase
        .from('miembros')
        .delete()
        .eq('pk_id_miembro', idMiembro);

    if (fkUsuario != null) {
      // Eliminar via Admin API
      await http.delete(
        Uri.parse('$_projectUrl/auth/v1/admin/users/$fkUsuario'),
        headers: {
          'apikey':        _serviceKey,
          'Authorization': 'Bearer $_serviceKey',
        },
      );
    }
  }
}