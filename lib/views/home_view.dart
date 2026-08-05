import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:nortegol_app/views/components/match_card.dart';
import 'package:nortegol_app/views/match_details_view.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/services/auth_service.dart';
import 'package:nortegol_app/views/utils/services/match_service.dart';

class HomeView extends StatefulWidget {
  final UsuarioSesion sesion;
  const HomeView({super.key, required this.sesion});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _matchService = MatchService();
  late Future<List<Map<String, dynamic>>> _futurePartidos;

  @override
  void initState() {
    super.initState();
    _futurePartidos = _matchService.listarPartidos();
  }

  String _formatearFecha(String? iso) {
    if (iso == null) return '—';
    try {
      final dt = DateTime.parse(iso).toLocal();
      return DateFormat('d MMM yyyy', 'es').format(dt);
    } catch (_) {
      return '—';
    }
  }

  // Saludo según la hora del día
  String _saludo(BuildContext context) {
    final hour = DateTime.now().hour;
    if (hour > 12 && hour < 18) return AppLocalizations.of(context)!.goodAfternoon;
    if (hour >= 18)              return AppLocalizations.of(context)!.goodEvening;
    return AppLocalizations.of(context)!.goodMorning;
  }

  // Solo el primer nombre para el saludo
  String get _primerNombre {
    final partes = widget.sesion.nombreCompleto.trim().split(' ');
    return partes.isNotEmpty ? partes.first : widget.sesion.nombreCompleto;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth  = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return SizedBox(
      height: screenHeight,
      width:  screenWidth,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 32.0, left: 24.0, right: 24.0),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  CustomScrollView(
                    slivers: [
                      SliverList(
                        delegate: SliverChildListDelegate([
                          VerticalSpacing(8.0),

                          // Saludo
                          Text(
                            _saludo(context),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 16.0,
                            ),
                          ),
                          VerticalSpacing(4.0),
                          Text(
                            _primerNombre,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize:   24.0,
                              fontFamily: 'DMSans',
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),

                          // VerticalSpacing(24.0),

                          // Mis equipos (placeholder)
                          // Row(
                          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          //   children: [
                          //     Text(
                          //       AppLocalizations.of(context)!.myTeams,
                          //       style: Theme.of(context).textTheme.labelSmall,
                          //     ),
                          //     ChipButton(
                          //       buttonText: AppLocalizations.of(context)!.seeAll,
                          //     ),
                          //   ],
                          // ),

                          VerticalSpacing(24.0),

                          // Partidos recientes
                          Text(
                            AppLocalizations.of(context)!.recentMatches,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          VerticalSpacing(12.0),

                          FutureBuilder<List<Map<String, dynamic>>>(
                            future: _futurePartidos,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 32),
                                  child: Center(
                                      child: CircularProgressIndicator()),
                                );
                              }

                              if (snapshot.hasError) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 16),
                                  child: Text(
                                    AppLocalizations.of(context)!.errorLoadingMatches,
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .error),
                                  ),
                                );
                              }

                              final partidos = snapshot.data ?? [];

                              if (partidos.isEmpty) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 32),
                                  child: Center(
                                    child: Text(
                                      AppLocalizations.of(context)!.noRecentMatches,
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withOpacity(0.45),
                                      ),
                                    ),
                                  ),
                                );
                              }

                              // Mostrar máximo 3 en el home
                              final recientes = partidos.take(3).toList();

                              return Column(
                                children: [
                                  for (int i = 0;
                                  i < recientes.length;
                                  i++) ...[
                                    _buildMatchCard(recientes[i]),
                                    if (i < recientes.length - 1)
                                      VerticalSpacing(8.0),
                                  ],
                                ],
                              );
                            },
                          ),

                          VerticalSpacing(24.0),
                        ]),
                      ),
                    ],
                  ),

                  // Gradiente fade inferior
                  Positioned(
                    bottom: -1.0,
                    child: SizedBox(
                      width:  screenWidth,
                      height: 24.0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end:   Alignment.bottomCenter,
                            colors: [
                              Theme.of(context)
                                  .colorScheme
                                  .surface
                                  .withOpacity(0.0),
                              Theme.of(context)
                                  .colorScheme
                                  .surface
                                  .withOpacity(1.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchCard(Map<String, dynamic> p) {
    final eLocal  = p['equipo_local']     as Map<String, dynamic>?;
    final eVisit  = p['equipo_visitante'] as Map<String, dynamic>?;
    final idLocal = p['fk_equipo_local']  as int?;
    final goles   = p['_goles']           as List<Map<String, dynamic>>? ?? [];
    final estado  = p['estado']           as String;

    return MatchCard(
      onCardTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MatchDetailsView(partido: p),
        ),
      ),
      isFinished:  estado == 'finalizado',
      date:        _formatearFecha(p['fecha_hora'] as String?),
      localTeam:   eLocal?['nombre_equipo']  as String? ?? 'Local',
      rivalTeam:   eVisit?['nombre_equipo']  as String?
          ?? p['nombre_equipo_visitante']    as String?
          ?? 'Visitante',
      localGoals:  p['marcador_local']       as int? ?? 0,
      rivalGoals:  p['marcador_visitante']   as int? ?? 0,
      localTeamId: idLocal,
      goles:       goles,
    );
  }
}