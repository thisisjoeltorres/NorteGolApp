import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:nortegol_app/views/components/action_button.dart';
import 'package:nortegol_app/views/components/team_card.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/team_detail_view.dart';
import 'package:nortegol_app/views/team_form_view.dart';
import 'package:nortegol_app/views/utils/services/team_service.dart';

class TeamsView extends StatefulWidget {
  const TeamsView({super.key});

  @override
  State<TeamsView> createState() => _TeamsViewState();
}

class _TeamsViewState extends State<TeamsView> {
  final _service = TeamService();
  late Future<List<Map<String, dynamic>>> _futureEquipos;

  @override
  void initState() {
    super.initState();
    _cargarEquipos();
  }

  void _cargarEquipos() {
    setState(() {
      _futureEquipos = _service.listarEquipos();
    });
  }

  Future<void> _abrirFormulario({Map<String, dynamic>? teamData}) async {
    final huboCambios = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => TeamFormView(teamData: teamData)),
    );
    if (huboCambios == true) _cargarEquipos();
  }

  Future<void> _confirmarEliminar(int idEquipo, String nombre) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppLocalizations.of(context)!.deleteTeam),
        content: Text(
          '${AppLocalizations.of(context)!.areYouSureDelete} "$nombre"?\n\n'
              '${AppLocalizations.of(context)!.playersWillBe}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              AppLocalizations.of(context)!.delete,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await _service.eliminarEquipo(idEquipo: idEquipo);
      _cargarEquipos();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${AppLocalizations.of(context)!.errorOnDeletion}: ${e.toString()}'),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ));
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
            AppLocalizations.of(context)!.teams,
            style: Theme.of(context).textTheme.displayMedium,
          ),
          VerticalSpacing(4),
          Text(
            AppLocalizations.of(context)!.teamsDescription,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          VerticalSpacing(16),

          // Botón agregar
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ActionButton(
                buttonText: AppLocalizations.of(context)!.addATeam,
                onButtonPressed: () => _abrirFormulario(),
              ),
            ],
          ),

          VerticalSpacing(16),

          // Lista
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _futureEquipos,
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
                        Text(AppLocalizations.of(context)!.errorLoadingTeams,
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.error)),
                        VerticalSpacing(8),
                        TextButton(
                          onPressed: _cargarEquipos,
                          child: Text(AppLocalizations.of(context)!.retry),
                        ),
                      ],
                    ),
                  );
                }

                final equipos = snapshot.data ?? [];

                if (equipos.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.groups_outlined,
                            size: 48,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.3)),
                        VerticalSpacing(12),
                        Text(
                          AppLocalizations.of(context)!.noRegisteredTeams,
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
                  itemCount: equipos.length,
                  separatorBuilder: (_, __) => VerticalSpacing(8),
                  itemBuilder: (context, index) {
                    final e = equipos[index];
                    final club = e['clubes'] as Map<String, dynamic>?;

                    return TeamCard(
                      teamName:    e['nombre_equipo'] as String,
                      clubName:    club?['nombre_club'] as String? ?? AppLocalizations.of(context)!.noClub,
                      players:     e['_miembros_count'] as int,
                      onCardTap: () async {
                        final huboCambios = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(builder: (_) => TeamDetailView(equipo: e)),
                        );
                        if (huboCambios == true) _cargarEquipos();
                      },
                      onEditTap:   () => _abrirFormulario(teamData: e),
                      onDeleteTap: () => _confirmarEliminar(
                        e['pk_id_equipo'] as int,
                        e['nombre_equipo'] as String,
                      ),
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