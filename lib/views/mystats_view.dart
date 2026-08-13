import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyStatsView extends StatefulWidget {
  final UsuarioSesion sesion;
  const MyStatsView({super.key, required this.sesion});

  @override
  State<MyStatsView> createState() => _MyStatsViewState();
}

class _MyStatsViewState extends State<MyStatsView> {
  final _supabase = Supabase.instance.client;

  late Future<Map<String, dynamic>?> _futureStats;
  late Future<Map<String, dynamic>?> _futurePerfil;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    _futureStats  = _cargarEstadisticas();
    _futurePerfil = _cargarPerfil();
  }

  // Estadísticas de partido (desde la vista v_estadisticas_miembro)
  Future<Map<String, dynamic>?> _cargarEstadisticas() async {
    // Primero obtener el pk_id_miembro del usuario
    final miembro = await _supabase
        .from('miembros')
        .select('pk_id_miembro')
        .eq('fk_usuario', widget.sesion.id)
        .maybeSingle();

    if (miembro == null) return null;

    final data = await _supabase
        .from('v_estadisticas_miembro')
        .select()
        .eq('pk_id_miembro', miembro['pk_id_miembro'] as int)
        .maybeSingle();

    return data;
  }

  // Perfil biométrico completo
  Future<Map<String, dynamic>?> _cargarPerfil() async {
    final data = await _supabase
        .from('miembros')
        .select('''
          nombre, posicion, numero_dorsal,
          edad, masa_corporal, talla, indice_masa_corporal,
          fc_reposo, fc_maxima_teorica, fc_al_80_pct, fc_al_85_pct,
          presion_arterial, saturacion_oxigeno,
          porcentaje_grasa, indice_cintura_cadera,
          fuerza_presil_mano_derecha, fuerza_presil_mano_izquierda,
          flexibilidad, vo2_maximo, met_esfuerzo,
          clasificacion_esfuerzo, recuperacion_post_esfuerzo_fc,
          porcentaje_recuperacion
        ''')
        .eq('fk_usuario', widget.sesion.id)
        .maybeSingle();
    return data;
  }

  String _labelPosicion(String? p) => switch (p) {
    'portero'       => AppLocalizations.of(context)!.goalkeeper,
    'defensa'       => AppLocalizations.of(context)!.defender,
    'mediocampista' => AppLocalizations.of(context)!.midfielder,
    'delantero'     => AppLocalizations.of(context)!.forward,
    _               => '—',
  };

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.wait([_futureStats, _futurePerfil]),
      builder: (context, AsyncSnapshot<List<dynamic>> snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snap.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline_rounded,
                    size: 48, color: Theme.of(context).colorScheme.error),
                VerticalSpacing(12),
                TextButton(
                  onPressed: () => setState(_cargar),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        final stats  = snap.data?[0] as Map<String, dynamic>?;
        final perfil = snap.data?[1] as Map<String, dynamic>?;

        if (perfil == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.person_search_rounded,
                      size: 56,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.25)),
                  VerticalSpacing(16),
                  Text(
                    AppLocalizations.of(context)!.profileNotSet,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15),
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => setState(_cargar),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              _HeaderJugador(
                nombre:   perfil['nombre']         as String? ?? widget.sesion.nombreCompleto,
                dorsal:   perfil['numero_dorsal']?.toString() ?? '—',
                posicion: _labelPosicion(perfil['posicion'] as String?),
                equipo:   stats?['nombre_equipo']  as String? ?? '—',
              ),

              VerticalSpacing(24),

              // Estadísticas de partido
              _Seccion(titulo: AppLocalizations.of(context)!.matchPerformance),
              VerticalSpacing(12),
              _GridStats(items: [
                _StatItem(
                  icon:  Icons.sports_soccer_rounded,
                  label: AppLocalizations.of(context)!.matches,
                  valor: (stats?['partidos_jugados'] ?? 0).toString(),
                  color: Theme.of(context).colorScheme.primary,
                ),
                _StatItem(
                  icon:  Icons.star_rounded,
                  label: AppLocalizations.of(context)!.titles,
                  valor: (stats?['partidos_como_titular'] ?? 0).toString(),
                  color: const Color(0xFFF59E0B),
                ),
                _StatItem(
                  icon:  Icons.timer_rounded,
                  label: AppLocalizations.of(context)!.minutes,
                  valor: (stats?['minutos_jugados'] ?? 0).toString(),
                  color: const Color(0xFF287D00),
                ),
                _StatItem(
                  icon:  Icons.sports_soccer_rounded,
                  label: AppLocalizations.of(context)!.goals,
                  valor: (stats?['goles'] ?? 0).toString(),
                  color: const Color(0xFF287D00),
                ),
                _StatItem(
                  icon:  Icons.handshake_rounded,
                  label: AppLocalizations.of(context)!.assists,
                  valor: (stats?['asistencias'] ?? 0).toString(),
                  color: Theme.of(context).colorScheme.primary,
                ),
                _StatItem(
                  icon:  Icons.square_rounded,
                  label: AppLocalizations.of(context)!.yellowCards,
                  valor: (stats?['tarjetas_amarillas'] ?? 0).toString(),
                  color: const Color(0xFFF59E0B),
                ),
                _StatItem(
                  icon:  Icons.square_rounded,
                  label: AppLocalizations.of(context)!.redCards,
                  valor: (stats?['tarjetas_rojas'] ?? 0).toString(),
                  color: Theme.of(context).colorScheme.error,
                ),
              ]),

              VerticalSpacing(28),

              // Datos biométricos
              _Seccion(titulo: AppLocalizations.of(context)!.biometricData),
              VerticalSpacing(12),
              _TarjetaDatos(filas: [
                _Fila(AppLocalizations.of(context)!.age,             '${perfil['edad'] ?? '—'} años'),
                _Fila(AppLocalizations.of(context)!.bodyMass,    '${perfil['masa_corporal'] ?? '—'} kg'),
                _Fila(AppLocalizations.of(context)!.size,            '${perfil['talla'] ?? '—'} cm'),
                _Fila(AppLocalizations.of(context)!.bmi,              (perfil['indice_masa_corporal'] ?? '—').toString()),
                _Fila('% Grasa',          '${perfil['porcentaje_grasa'] ?? '—'} %'),
                _Fila('Índice C/C',       (perfil['indice_cintura_cadera'] ?? '—').toString()),
                _Fila(AppLocalizations.of(context)!.bloodPressure,  perfil['presion_arterial'] ?? '—'),
                _Fila('Sat. O₂',          '${perfil['saturacion_oxigeno'] ?? '—'} %'),
              ]),

              VerticalSpacing(28),

              // Cardiovascular
              _Seccion(titulo: 'Frecuencia cardíaca'),
              VerticalSpacing(12),
              _TarjetaDatos(filas: [
                _Fila('FC reposo',        '${perfil['fc_reposo'] ?? '—'} lpm'),
                _Fila('FC máx. teórica',  '${perfil['fc_maxima_teorica'] ?? '—'} lpm'),
                _Fila('80% FC máx.',      '${perfil['fc_al_80_pct'] ?? '—'} lpm'),
                _Fila('85% FC máx.',      '${perfil['fc_al_85_pct'] ?? '—'} lpm'),
              ]),

              VerticalSpacing(28),

              // Fuerza y flexibilidad
              _Seccion(titulo: 'Fuerza y flexibilidad'),
              VerticalSpacing(12),
              _TarjetaDatos(filas: [
                _Fila('Presil der.',  '${perfil['fuerza_presil_mano_derecha'] ?? '—'} kg'),
                _Fila('Presil izq.',  '${perfil['fuerza_presil_mano_izquierda'] ?? '—'} kg'),
                _Fila('Flexibilidad', '${perfil['flexibilidad'] ?? '—'} cm'),
              ]),

              VerticalSpacing(28),

              // VO₂ y esfuerzo
              _Seccion(titulo: 'Capacidad aeróbica'),
              VerticalSpacing(12),
              _TarjetaDatos(filas: [
                _Fila(AppLocalizations.of(context)!.vo2Max,         '${perfil['vo2_maximo'] ?? '—'} ml/kg/min'),
                _Fila(AppLocalizations.of(context)!.mets,        (perfil['met_esfuerzo'] ?? '—').toString()),
                _Fila(AppLocalizations.of(context)!.classification,       perfil['clasificacion_esfuerzo'] ?? '—'),
                _Fila('Rec. post-esfuerzo', '${perfil['recuperacion_post_esfuerzo_fc'] ?? '—'} lpm'),
                _Fila('% ${AppLocalizations.of(context)!.recovery}',     '${perfil['porcentaje_recuperacion'] ?? '—'} %'),
              ]),
            ],
          ),
        );
      },
    );
  }
}

// Widgets auxiliares (OJO!: Toca pasar esto a un componente a parte.)

class _HeaderJugador extends StatelessWidget {
  final String nombre;
  final String dorsal;
  final String posicion;
  final String equipo;

  const _HeaderJugador({
    required this.nombre,
    required this.dorsal,
    required this.posicion,
    required this.equipo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          // Dorsal grande
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Text(
              dorsal,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          HorizontalSpacing(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nombre,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                VerticalSpacing(4),
                Text(posicion,
                    style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.8))),
                Text(equipo,
                    style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.7)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Seccion extends StatelessWidget {
  final String titulo;
  const _Seccion({required this.titulo});

  @override
  Widget build(BuildContext context) => Text(titulo,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700));
}

class _GridStats extends StatelessWidget {
  final List<_StatItem> items;
  const _GridStats({required this.items});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount:   3,
      shrinkWrap:       true,
      physics:          const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing:  10,
      childAspectRatio: 0.95,
      children: items,
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   valor;
  final Color    color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.valor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: color),
          VerticalSpacing(6.0),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              valor,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.55)),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _TarjetaDatos extends StatelessWidget {
  final List<_Fila> filas;
  const _TarjetaDatos({required this.filas});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: filas.asMap().entries.map((e) {
          final last = e.key == filas.length - 1;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 13),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(e.value.label,
                        style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.55))),
                    Text(e.value.valor,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              if (!last)
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: Theme.of(context)
                      .colorScheme
                      .outline
                      .withOpacity(0.15),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _Fila {
  final String label;
  final String valor;
  const _Fila(this.label, this.valor);
}