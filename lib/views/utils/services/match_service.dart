import 'package:supabase_flutter/supabase_flutter.dart';

class MatchService {
  static final MatchService _instance = MatchService._internal();
  factory MatchService() => _instance;
  MatchService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;

  // Verificar si hay un partido en curso
  Future<bool> hayPartidoEnCurso() async {
    final data = await _supabase
        .from('partidos')
        .select('pk_id_partido')
        .eq('estado', 'en_curso')
        .limit(1);
    return (data as List).isNotEmpty;
  }

  // Crear e iniciar partido
  Future<int> iniciarPartido({
    required int      idEquipoLocal,
    int?              idEquipoVisitante,
    String?           nombreEquipoVisitante,
    required DateTime fechaHora,
  }) async {
    final now = DateTime.now().toUtc();

    final response = await _supabase
        .from('partidos')
        .insert({
      'fk_equipo_local':         idEquipoLocal,
      'fk_equipo_visitante':     idEquipoVisitante,
      'nombre_equipo_visitante': nombreEquipoVisitante,
      'estado':                  'en_curso',
      'fecha_hora':              fechaHora.toIso8601String(),
      'hora_inicio':             now.toIso8601String(),
      'tiempo_transcurrido':     0,
      'marcador_local':          0,
      'marcador_visitante':      0,
    })
        .select('pk_id_partido')
        .single();

    return response['pk_id_partido'] as int;
  }

  // Registrar evento
  Future<void> registrarEvento({
    required int    idPartido,
    required int    idMiembro,
    required int    idEquipo,
    required int    minuto,
    required String tipoEvento,
    int?            idAsistidor,
  }) async {
    await _supabase.from('eventos_partido').insert({
      'fk_id_partido':   idPartido,
      'fk_id_miembro':   idMiembro,
      'fk_id_equipo':    idEquipo,
      'minuto':          minuto,
      'tipo_evento':     tipoEvento,
      if (idAsistidor != null) 'fk_id_asistidor': idAsistidor,
    });
  }

  // Guardar tiempo transcurrido (periódico cada 60s)
  Future<void> guardarTiempo({
    required int idPartido,
    required int segundos,
  }) async {
    await _supabase
        .from('partidos')
        .update({'tiempo_transcurrido': segundos ~/ 60})
        .eq('pk_id_partido', idPartido);
  }

  // Finalizar partido
  Future<void> finalizarPartido({
    required int idPartido,
    required int tiempoFinalSegundos,
  }) async {
    await _supabase
        .from('partidos')
        .update({
      'estado':              'finalizado',
      'tiempo_transcurrido': tiempoFinalSegundos ~/ 60,
    })
        .eq('pk_id_partido', idPartido);
  }

  // Obtener partido activo con datos completos
  Future<Map<String, dynamic>?> obtenerPartidoEnCurso() async {
    final data = await _supabase
        .from('partidos')
        .select('''
          pk_id_partido,
          marcador_local,
          marcador_visitante,
          tiempo_transcurrido,
          hora_inicio,
          estado,
          nombre_equipo_visitante,
          fk_equipo_local,
          fk_equipo_visitante,
          equipo_local:equipos!fk_equipo_local ( pk_id_equipo, nombre_equipo ),
          equipo_visitante:equipos!fk_equipo_visitante ( pk_id_equipo, nombre_equipo )
        ''')
        .eq('estado', 'en_curso')
        .limit(1)
        .maybeSingle();

    return data;
  }

  // Obtener eventos de un partido
  Future<List<Map<String, dynamic>>> obtenerEventos(int idPartido) async {
    final data = await _supabase
        .from('eventos_partido')
        .select('''
          pk_id_evento,
          minuto,
          tipo_evento,
          fk_id_equipo,
          miembro:miembros!fk_id_miembro ( nombre, numero_dorsal )
        ''')
        .eq('fk_id_partido', idPartido)
        .order('minuto', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  // Obtener jugadores de un equipo
  Future<List<Map<String, dynamic>>> obtenerJugadoresEquipo(int idEquipo) async {
    final data = await _supabase
        .from('miembros')
        .select('pk_id_miembro, nombre, numero_dorsal, posicion')
        .eq('fk_id_equipo', idEquipo)
        .order('numero_dorsal', ascending: true);

    return List<Map<String, dynamic>>.from(data);
  }

  // Listar equipos (para el setup del partido)
  Future<List<Map<String, dynamic>>> listarEquipos() async {
    final data = await _supabase
        .from('equipos')
        .select('pk_id_equipo, nombre_equipo, clubes(nombre_club)')
        .order('nombre_equipo', ascending: true);
    return List<Map<String, dynamic>>.from(data);
  }

  // Listar partidos finalizados y en curso
  // Trae los últimos 20 ordenados por fecha descendente.
  // Incluye los últimos 3 goles de cada partido para el MatchCard.
  Future<List<Map<String, dynamic>>> listarPartidos() async {
    final data = await _supabase
        .from('partidos')
        .select('''
          pk_id_partido,
          fk_equipo_local,
          marcador_local,
          marcador_visitante,
          estado,
          fecha_hora,
          nombre_equipo_visitante,
          equipo_local:equipos!fk_equipo_local ( nombre_equipo ),
          equipo_visitante:equipos!fk_equipo_visitante ( nombre_equipo )
        ''')
        .inFilter('estado', ['en_curso', 'finalizado'])
        .order('fecha_hora', ascending: false)
        .limit(20);

    final partidos = List<Map<String, dynamic>>.from(data);

    // Para cada partido, traer los últimos 3 goles
    for (int i = 0; i < partidos.length; i++) {
      final idPartido = partidos[i]['pk_id_partido'] as int;
      try {
        final goles = await _supabase
            .from('eventos_partido')
            .select('''
              minuto,
              fk_id_equipo,
              tipo_evento,
              miembro:miembros!fk_id_miembro ( nombre )
            ''')
            .eq('fk_id_partido', idPartido)
            .inFilter('tipo_evento', ['gol', 'autogol']) // <-- CORREGIDO: incluye autogol
            .order('minuto', ascending: false)
            .limit(3);

        partidos[i] = {
          ...partidos[i],
          '_goles': List<Map<String, dynamic>>.from(goles),
        };
      } catch (_) {
        partidos[i] = {
          ...partidos[i],
          '_goles': <Map<String, dynamic>>[],
        };
      }
    }
    return partidos;
  }

  // Registrar salida de un jugador específico en sustitución
  Future<void> registrarSalidaJugador({
    required int idPartido,
    required int idMiembro,
    required int minutoSalida,
  }) async {
    await _supabase
        .from('alineaciones')
        .update({'minuto_salida': minutoSalida})
        .eq('fk_id_partido', idPartido)
        .eq('fk_id_miembro', idMiembro);
  }

  // Al finalizar partido, actualizar solo a los jugadores que terminaron en cancha (minuto_salida IS NULL)
  Future<void> actualizarMinutoSalidaAlineaciones({
    required int idPartido,
    required int minutoSalida,
  }) async {
    await _supabase
        .from('alineaciones')
        .update({'minuto_salida': minutoSalida})
        .eq('fk_id_partido', idPartido)
        .isFilter('minuto_salida', null); // <-- CORREGIDO: solo afecta a quienes no salieron antes
  }

  // Actualizar el marcador del equipo visitante
  Future<void> actualizarMarcadorVisitante({
    required int idPartido,
    required int marcadorVisitante,
  }) async {
    await _supabase
        .from('partidos')
        .update({'marcador_visitante': marcadorVisitante})
        .eq('pk_id_partido', idPartido);
  }

  // Actualizar el marcador del equipo local
  Future<void> actualizarMarcadorLocal({
    required int idPartido,
    required int marcadorLocal,
  }) async {
    await _supabase
        .from('partidos')
        .update({'marcador_local': marcadorLocal})
        .eq('pk_id_partido', idPartido);
  }

  // Registrar o actualizar alineación (upsert)
  Future<void> registrarAlineacion({
    required int idPartido,
    required int idMiembro,
    required int idEquipo,
    bool esTitular = false,
    int minutoEntrada = 0,
  }) async {
    await _supabase.from('alineaciones').upsert({
      'fk_id_partido':  idPartido,
      'fk_id_miembro':  idMiembro,
      'fk_id_equipo':   idEquipo,
      'es_titular':     esTitular,
      'minuto_entrada': minutoEntrada,
    }, onConflict: 'fk_id_partido,fk_id_miembro');
  }
}