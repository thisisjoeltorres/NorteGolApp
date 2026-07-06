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
      final equiposCount = (club['equipos'] as List?)?.length ?? 0;

      // miembros está anidado dentro de equipos, sumamos todos
      int miembrosCount = 0;
      final equiposData = club['miembros'] as List? ?? [];
      for (final eq in equiposData) {
        final mList = eq['miembros'] as List? ?? [];
        miembrosCount += mList.length;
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