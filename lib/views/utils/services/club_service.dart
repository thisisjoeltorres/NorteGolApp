import 'package:supabase_flutter/supabase_flutter.dart';

class ClubService {
  static final ClubService _instance = ClubService._internal();
  factory ClubService() => _instance;
  ClubService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;

  // Listar clubes con conteo de equipos y miembros
  // Supabase permite agregados embebidos con !inner y count
  Future<List<Map<String, dynamic>>> listarClubes() async {
    final data = await _supabase
        .from('clubes')
        .select('''
          pk_id_club,
          nombre_club,
          created_at,
          equipos ( count ),
          miembros:equipos ( miembros ( count ) )
        ''')
        .order('nombre_club', ascending: true);

    // Aplanar conteos del JOIN anidado
    return List<Map<String, dynamic>>.from(data).map((club) {

      // Extraemos el valor 'count' del primer elemento de la lista devuelta por Supabase
      final eqList = club['equipos'] as List?;
      final equiposCount = (eqList != null && eqList.isNotEmpty)
          ? (eqList.first['count'] as int? ?? 0)
          : 0;

      // Extraemos el 'count' de miembros sumando el de cada equipo
      int miembrosCount = 0;
      final equiposData = club['miembros'] as List? ?? [];
      for (final eq in equiposData) {
        final mList = eq['miembros'] as List?;
        if (mList != null && mList.isNotEmpty) {
          miembrosCount += (mList.first['count'] as int? ?? 0);
        }
      }

      return {
        ...club,
        '_equipos_count':  equiposCount,
        '_miembros_count': miembrosCount,
      };
    }).toList();
  }

  Future<void> crearClub({required String nombreClub}) async {
    await _supabase.from('clubes').insert({
      'nombre_club': nombreClub.trim(),
    });
  }

  Future<void> actualizarClub({
    required int idClub,
    required String nombreClub,
  }) async {
    await _supabase
        .from('clubes')
        .update({'nombre_club': nombreClub.trim()})
        .eq('pk_id_club', idClub);
  }

  // ON DELETE CASCADE en el schema elimina equipos y miembros asociados
  Future<void> eliminarClub({required int idClub}) async {
    await _supabase
        .from('clubes')
        .delete()
        .eq('pk_id_club', idClub);
  }
}