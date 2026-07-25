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
        title: const Text('Eliminar jugador'),
        content: Text(
          '¿Seguro que quieres eliminar a ${j['nombre']}?\n\n'
              'Se eliminará su cuenta de acceso a la app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Eliminar',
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
        content: Text('Error al eliminar: ${e.toString()}'),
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
    'portero'       => 'Portero',
    'defensa'       => 'Defensa',
    'mediocampista' => 'Mediocampista',
    'delantero'     => 'Delantero',
    _               => 'Sin posición',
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
                        Text('Error al cargar jugadores.',
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.error)),
                        VerticalSpacing(8),
                        TextButton(
                          onPressed: _cargarJugadores,
                          child: const Text('Reintentar'),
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
                          'Aún no hay jugadores registrados.',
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

                return ListView.separated(
                  itemCount: jugadores.length,
                  separatorBuilder: (_, __) => VerticalSpacing(8),
                  itemBuilder: (context, index) {
                    final j = jugadores[index];
                    final equipo = j['equipos'];
                    final teamName = equipo?['nombre_equipo'] as String? ?? 'Sin equipo';

                    return PlayerCard(
                      onCardTap:    () {},
                      onEditTap:    () => _abrirFormulario(playerData: j),
                      onDeleteTap:  () => _confirmarEliminar(j),
                      playerName:   j['nombre'] as String,
                      playerNumber: j['numero_dorsal']?.toString() ?? '—',
                      teamName:     teamName,
                      position:     _labelPosicion(j['posicion'] as String?),
                      enabled:      j['fk_usuario'] != null,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}