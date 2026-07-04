import 'package:supabase_flutter/supabase_flutter.dart';

class PlayerService {
  static final PlayerService _instance = PlayerService._internal();
  factory PlayerService() => _instance;
  PlayerService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;

  // Responsabilidades:
  //   - Crear jugador: Auth + fila en miembros
  //   - Listar miembros
  //   - Actualizar miembro

  // Flujo que se sigue para crear un jugador:
  //   1. Genera email: {documento}@nortegol.com
  //   2. Crea usuario en Supabase Auth (password = documento)
  //   3. El trigger fn_sync_nuevo_usuario inserta en public.usuarios
  //      con rol 'jugador' automáticamente
  //   4. Inserta fila en miembros con fk_usuario apuntando al nuevo user
  //
  // IMPORTANTE: requiere service_role key para createUser desde el cliente.
  // En producción esto debería ir en una Edge Function o backend.
  // Para desarrollo, usa la Admin API via RPC que definimos abajo.

  Future<void> crearJugador({
    required String numeroDocumento,
    required String nombre,
    int? numeroDorsal,
    String? posicion,
    // Biométricos — todos opcionales al crear
    double? masaCorporal,
    double? talla,
    int? edad,
    int? fcReposo,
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
    int? fcDuranteTest,
    double? pctFcDuranteTest,
  }) async {
    final email    = '$numeroDocumento@nortegol.com';
    final password = numeroDocumento; // Contraseña inicial = documento

    // Paso 1 y 2: crear en Auth via RPC (evita necesitar service_role en cliente)
    // La función fn_crear_jugador_auth es una Edge Function o RPC SECURITY DEFINER
    // que crea el usuario en auth.users con la Admin API desde el servidor.
    final authResult = await _supabase.rpc(
      'fn_crear_usuario_auth',
      params: {
        'p_email':            email,
        'p_password':         password,
        'p_nombre_completo':  nombre,
        'p_documento':        numeroDocumento,
      },
    );

    if (authResult == null) {
      throw Exception('Error al crear las credenciales del jugador.');
    }

    final String nuevoUserId = authResult as String;

    // Paso 3: insertar en miembros
    // fk_id_equipo = NULL (se asigna luego desde Equipos)
    await _supabase.from('miembros').insert({
      'numero_documento':              numeroDocumento,
      'nombre':                        nombre,
      'fk_usuario':                    nuevoUserId,
      if (numeroDorsal  != null) 'numero_dorsal': numeroDorsal,
      if (posicion      != null) 'posicion':       posicion,
      if (masaCorporal  != null) 'masa_corporal':  masaCorporal,
      if (talla         != null) 'talla':          talla,
      if (edad          != null) 'edad':           edad,
      if (fcReposo      != null) 'fc_reposo':      fcReposo,
      if (presionArterial       != null) 'presion_arterial':              presionArterial,
      if (saturacionOxigeno     != null) 'saturacion_oxigeno':            saturacionOxigeno,
      if (porcentajeGrasa       != null) 'porcentaje_grasa':              porcentajeGrasa,
      if (indiceCinturaCadera   != null) 'indice_cintura_cadera':         indiceCinturaCadera,
      if (fuerzaPresilDer       != null) 'fuerza_presil_mano_derecha':    fuerzaPresilDer,
      if (fuerzaPresilIzq       != null) 'fuerza_presil_mano_izquierda':  fuerzaPresilIzq,
      if (flexibilidad          != null) 'flexibilidad':                  flexibilidad,
      if (vo2Maximo             != null) 'vo2_maximo':                    vo2Maximo,
      if (metEsfuerzo           != null) 'met_esfuerzo':                  metEsfuerzo,
      if (clasificacionEsfuerzo != null) 'clasificacion_esfuerzo':        clasificacionEsfuerzo,
      if (recuperacionPostEsfuerzoFc != null) 'recuperacion_post_esfuerzo_fc': recuperacionPostEsfuerzoFc,
      if (porcentajeRecuperacion     != null) 'porcentaje_recuperacion':       porcentajeRecuperacion,
      if (vatiosMovidos   != null) 'vatios_movidos':      vatiosMovidos,
      if (fcDuranteTest   != null) 'fc_durante_test':     fcDuranteTest,
      if (pctFcDuranteTest != null) 'pct_fc_durante_test': pctFcDuranteTest,
    });
  }

  // Listar miembros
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

  // Actualizar miembro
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