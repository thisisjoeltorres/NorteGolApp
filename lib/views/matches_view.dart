import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:nortegol_app/views/components/action_button.dart';
import 'package:nortegol_app/views/components/match_card.dart';
import 'package:nortegol_app/views/livematch_view.dart';
import 'package:nortegol_app/views/match_details_view.dart';
import 'package:nortegol_app/views/match_setup_view.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/services/auth_service.dart';
import 'package:nortegol_app/views/utils/services/match_service.dart';

class MatchesView extends StatefulWidget {
  final UsuarioSesion sesion;
  const MatchesView({super.key, required this.sesion});

  @override
  State<MatchesView> createState() => _MatchesViewState();
}

class _MatchesViewState extends State<MatchesView> {
  final _service = MatchService();
  late Future<List<Map<String, dynamic>>> _futurePartidos;
  bool _hayPartidoActivo = false;

  @override
  void initState() {
    super.initState();
    _cargarPartidos();
    _verificarActivo();
  }

  void _cargarPartidos() {
    setState(() {
      _futurePartidos = _service.listarPartidos();
    });
  }

  Future<void> _verificarActivo() async {
    final activo = await MatchService().hayPartidoEnCurso();
    if (mounted) setState(() => _hayPartidoActivo = activo);
  }

  Future<void> _abrirSetup() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MatchSetupView()),
    );
    // Al volver, recargamos la lista y verificamos si hay partido activo
    _cargarPartidos();
    _verificarActivo();
  }

  Future<void> _continuarPartido() async {
    final partido = await MatchService().obtenerPartidoEnCurso();
    if (!mounted || partido == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => LiveMatchView(partido: partido)),
    );
    // Al salir o finalizar el partido en vivo, actualizamos la vista
    _cargarPartidos();
    _verificarActivo();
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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32, left: 24, right: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado
          Text(
            AppLocalizations.of(context)!.matches,
            style: Theme.of(context).textTheme.displayMedium,
          ),
          VerticalSpacing(4),
          Text(
            AppLocalizations.of(context)!.historyAndMatches,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          VerticalSpacing(16),

          // Botón nuevo partido (solo staff)
          if (widget.sesion.esStaff)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ActionButton(
                  buttonText: _hayPartidoActivo ? AppLocalizations.of(context)!.continueMatch : AppLocalizations.of(context)!.newMatch,
                  onButtonPressed: _hayPartidoActivo ? () => _continuarPartido() : () => _abrirSetup(),
                ),
              ],
            ),

          if (widget.sesion.esStaff) VerticalSpacing(16),

          // Lista
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _futurePartidos,
              builder: (context, snapshot) {

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline_rounded,
                            size: 48,
                            color: Theme.of(context).colorScheme.error),
                        VerticalSpacing(12),
                        Text(AppLocalizations.of(context)!.errorLoadingMatches,
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.error)),
                        VerticalSpacing(8),
                        TextButton(
                          onPressed: _cargarPartidos,
                          child: Text(AppLocalizations.of(context)!.retry),
                        ),
                      ],
                    ),
                  );
                }

                final partidos = snapshot.data ?? [];

                if (partidos.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.sports_soccer_rounded,
                            size: 56,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.25)),
                        VerticalSpacing(16),
                        Text(
                          AppLocalizations.of(context)!.noRegisteredMatches,
                          style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.5)),
                        ),
                        if (widget.sesion.esStaff) ...[
                          VerticalSpacing(8),
                          TextButton.icon(
                            onPressed: _abrirSetup,
                            icon: const Icon(Icons.add_rounded),
                            label: Text(AppLocalizations.of(context)!.createFirstMatch),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    _cargarPartidos();
                    await _verificarActivo();
                  },
                  child: ListView.separated(
                    itemCount: partidos.length,
                    separatorBuilder: (_, __) => VerticalSpacing(8),
                    itemBuilder: (context, index) {
                      final p = partidos[index];
                      final eLocal    = p['equipo_local']     as Map<String, dynamic>?;
                      final eVisit    = p['equipo_visitante'] as Map<String, dynamic>?;
                      final idLocal   = p['fk_equipo_local']  as int?;
                      final goles     = p['_goles']           as List<Map<String, dynamic>>? ?? [];
                      final estado    = p['estado'] as String;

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
                            ?? p['nombre_equipo_visitante'] as String?
                            ?? 'Visitante',
                        localGoals:  p['marcador_local']      as int? ?? 0,
                        rivalGoals:  p['marcador_visitante']  as int? ?? 0,
                        localTeamId: idLocal,
                        goles:       goles,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}