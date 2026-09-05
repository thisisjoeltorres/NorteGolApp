import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:nortegol_app/views/components/action_button.dart';
import 'package:nortegol_app/views/components/player_card.dart';
import 'package:nortegol_app/views/player_form_view.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/services/player_service.dart';

class PlayersView extends StatefulWidget {
  const PlayersView({super.key});

  @override
  State<PlayersView> createState() => _PlayersViewState();
}

class _PlayersViewState extends State<PlayersView> {
  final _service = PlayerService();
  late Future<List<Map<String, dynamic>>> _futureJugadores;

  @override
  void initState() {
    super.initState();
    _cargarJugadores();
  }

  void _cargarJugadores() {
    setState(() {
      _futureJugadores = _service.listarMiembros();
    });
  }

  Future<void> _confirmarEliminar(Map<String, dynamic> j) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppLocalizations.of(context)!.deletePlayer),
        content: Text(
          '${AppLocalizations.of(context)!.youSureDelete} ${j['nombre']}?\n\n'
              '${AppLocalizations.of(context)!.accountWillBeDeleted}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(AppLocalizations.of(context)!.delete,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await _service.eliminarJugador(
        idMiembro: j['pk_id_miembro'] as int,
        fkUsuario: j['fk_usuario'] as String,
      );
      _cargarJugadores();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${AppLocalizations.of(context)!.errorOnDeletion}: ${e.toString()}'),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Future<void> _abrirFormulario({Map<String, dynamic>? playerData}) async {
    final hubocambios = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PlayerFormView(playerData: playerData),
      ),
    );
    if (hubocambios == true) _cargarJugadores();
  }

  String _labelPosicion(String? p) => switch (p) {
    'portero'       => AppLocalizations.of(context)!.goalkeeper,
    'defensa'       => AppLocalizations.of(context)!.defender,
    'mediocampista' => AppLocalizations.of(context)!.midfielder,
    'delantero'     => AppLocalizations.of(context)!.forward,
    _               => AppLocalizations.of(context)!.noPosition,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32, left: 24, right: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            AppLocalizations.of(context)!.players,
            style: Theme.of(context).textTheme.displayMedium,
          ),
          VerticalSpacing(4),
          Text(
            AppLocalizations.of(context)!.playersDescription,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          VerticalSpacing(16),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ActionButton(
                  buttonText: AppLocalizations.of(context)!.addAPlayer,
                  onButtonPressed: () => _abrirFormulario(),
              ),
            ],
          ),

          VerticalSpacing(16),

          // Lista de jugadores

          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _futureJugadores,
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
                        Text(AppLocalizations.of(context)!.errorLoadingPlayers,
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.error)),
                        VerticalSpacing(8),
                        TextButton(
                          onPressed: _cargarJugadores,
                          child: Text(AppLocalizations.of(context)!.retry),
                        ),
                      ],
                    ),
                  );
                }

                final jugadores = snapshot.data ?? [];

                if (jugadores.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person_off_rounded,
                            size: 48,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.3)),
                        VerticalSpacing(12),
                        Text(
                          AppLocalizations.of(context)!.noRegisteredPlayers,
                          style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.5)),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => _cargarJugadores(),
                  child: ListView.separated(
                    itemCount: jugadores.length,
                    separatorBuilder: (_, __) => VerticalSpacing(8),
                    itemBuilder: (context, index) {
                      final j = jugadores[index];
                      final equipo = j['equipos'];
                      final teamName = equipo?['nombre_equipo'] as String? ?? AppLocalizations.of(context)!.noTeam;
                  
                      return PlayerCard(
                        onCardTap:    () {},
                        onEditTap: () {
                          final pass = j['password_temporal'] as String?;
                          if (pass != null) {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text(j['nombre'] as String),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Usuario: ${j['numero_documento']}'),
                                    const SizedBox(height: 8),
                                    Text('Contraseña: $pass'),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(),
                                    child: const Text('Cerrar'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(ctx).pop();
                                      _abrirFormulario(playerData: j);
                                    },
                                    child: const Text('Editar jugador'),
                                  ),
                                ],
                              ),
                            );
                          } else {
                            _abrirFormulario(playerData: j);
                          }
                        },
                        onDeleteTap:  () => _confirmarEliminar(j),
                        playerName:   j['nombre'] as String,
                        playerNumber: j['numero_dorsal']?.toString() ?? '—',
                        teamName:     teamName,
                        position:     _labelPosicion(j['posicion'] as String?),
                        enabled:      j['fk_usuario'] != null,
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