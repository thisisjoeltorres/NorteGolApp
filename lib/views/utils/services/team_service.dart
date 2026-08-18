import 'package:supabase_flutter/supabase_flutter.dart';

class TeamService {
  static final TeamService _instance = TeamService._internal();
  factory TeamService() => _instance;
  TeamService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;

  // Listar equipos con nombre del club y conteo de miembros
  Future<List<Map<String, dynamic>>> listarEquipos() async {
    final data = await _supabase
        .from('equipos')
        .select('''
          pk_id_equipo,
          nombre_equipo,
          fk_id_club,
          created_at,
          clubes ( nombre_club ),
          miembros ( count )
        ''')
        .order('nombre_equipo', ascending: true);

    return List<Map<String, dynamic>>.from(data).map((equipo) {
      // Extraemos el valor de la llave 'count' del primer elemento
      final mList = equipo['miembros'] as List?;
      final miembrosCount = (mList != null && mList.isNotEmpty)
          ? (mList.first['count'] as int? ?? 0)
          : 0;

      return {
        ...equipo,
        '_miembros_count': miembrosCount,
      };
    }).toList();
  }

  // Listar clubes (para el dropdown del formulario)
  Future<List<Map<String, dynamic>>> listarClubes() async {
    final data = await _supabase
        .from('clubes')
        .select('pk_id_club, nombre_club')
        .order('nombre_club', ascending: true);
    return List<Map<String, dynamic>>.from(data);
  }

  // Jugadores asignados a un equipo específico
  Future<List<Map<String, dynamic>>> listarJugadoresDeEquipo(int idEquipo) async {
    final data = await _supabase
        .from('miembros')
        .select('pk_id_miembro, nombre, numero_dorsal, posicion, numero_documento')
        .eq('fk_id_equipo', idEquipo)
        .order('numero_dorsal', ascending: true);
    return List<Map<String, dynamic>>.from(data);
  }

  // Jugadores sin equipo asignado (disponibles para agregar)
  Future<List<Map<String, dynamic>>> listarJugadoresSinEquipo() async {
    final data = await _supabase
        .from('miembros')
        .select('pk_id_miembro, nombre, numero_dorsal, posicion, numero_documento')
        .isFilter('fk_id_equipo', null)
        .order('nombre', ascending: true);
    return List<Map<String, dynamic>>.from(data);
  }

  // Asignar jugador a equipo
  Future<void> asignarJugadorAEquipo({
    required int idMiembro,
    required int idEquipo,
  }) async {
    await _supabase
        .from('miembros')
        .update({'fk_id_equipo': idEquipo})
        .eq('pk_id_miembro', idMiembro);
  }

  // Quitar jugador de su equipo (fk_id_equipo = NULL)
  Future<void> quitarJugadorDeEquipo({required int idMiembro}) async {
    await _supabase
        .from('miembros')
        .update({'fk_id_equipo': null})
        .eq('pk_id_miembro', idMiembro);
  }

  // Crear equipo
  Future<void> crearEquipo({
    required String nombreEquipo,
    required int idClub,
  }) async {
    await _supabase.from('equipos').insert({
      'nombre_equipo': nombreEquipo.trim(),
      'fk_id_club':    idClub,
    });
  }

  // Actualizar equipo
  Future<void> actualizarEquipo({
    required int    idEquipo,
    required String nombreEquipo,
    required int    idClub,
  }) async {
    await _supabase
        .from('equipos')
        .update({
      'nombre_equipo': nombreEquipo.trim(),
      'fk_id_club':    idClub,
    })
        .eq('pk_id_equipo', idEquipo);
  }

  Future<void> eliminarEquipo({required int idEquipo}) async {
    await _supabase
        .from('equipos')
        .delete()
        .eq('pk_id_equipo', idEquipo);
  }
}