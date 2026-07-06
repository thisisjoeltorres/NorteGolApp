import 'package:supabase_flutter/supabase_flutter.dart';

class TeamService {
  static final TeamService _instance = TeamService._internal();
  factory TeamService() => _instance;
  TeamService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;

  // Listar equipos con nombre del club y conteo de miembro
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
      final miembrosCount = (equipo['miembros'] as List?)?.length ?? 0;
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

  Future<void> crearEquipo({
    required String nombreEquipo,
    required int idClub,
  }) async {
    await _supabase.from('equipos').insert({
      'nombre_equipo': nombreEquipo.trim(),
      'fk_id_club':    idClub,
    });
  }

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

  // ON DELETE SET NULL en miembros: los jugadores no se eliminan,
  // quedan sin equipo asignado.
  Future<void> eliminarEquipo({required int idEquipo}) async {
    await _supabase
        .from('equipos')
        .delete()
        .eq('pk_id_equipo', idEquipo);
  }
}