import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:nortegol_app/views/club_form_view.dart';
import 'package:nortegol_app/views/components/action_button.dart';
import 'package:nortegol_app/views/components/club_card.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/services/club_service.dart';

class ClubsView extends StatefulWidget {
  const ClubsView({super.key});

  @override
  State<ClubsView> createState() => _ClubsViewState();
}

class _ClubsViewState extends State<ClubsView> {
  final _service = ClubService();
  late Future<List<Map<String, dynamic>>> _futureClubes;

  @override
  void initState() {
    super.initState();
    _cargarClubes();
  }

  void _cargarClubes() {
    setState(() {
      _futureClubes = _service.listarClubes();
    });
  }

  Future<void> _abrirFormulario({Map<String, dynamic>? clubData}) async {
    final hubocambios = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ClubFormView(clubData: clubData),
      ),
    );
    if (hubocambios == true) _cargarClubes();
  }

  Future<void> _confirmarEliminar(int idClub, String nombre) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppLocalizations.of(context)!.deleteClub),
        content: Text(
          '${AppLocalizations.of(context)!.areYouSureDelete} "$nombre"?\n\n'
              '${AppLocalizations.of(context)!.thisActionWillDelete}',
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
      await _service.eliminarClub(idClub: idClub);
      _cargarClubes();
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
          Text(
            AppLocalizations.of(context)!.clubs,
            style: Theme.of(context).textTheme.displayMedium,
          ),
          VerticalSpacing(4),
          Text(
            AppLocalizations.of(context)!.clubsDescription,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          VerticalSpacing(16),

          // Botón de agregar
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ActionButton(
                buttonText: AppLocalizations.of(context)!.addAClub,
                onButtonPressed: () => _abrirFormulario(),
              ),
            ],
          ),

          VerticalSpacing(16),

          // Lista
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _futureClubes,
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
                        Text(AppLocalizations.of(context)!.errorLoadingClubs,
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.error)),
                        VerticalSpacing(8),
                        TextButton(
                          onPressed: _cargarClubes,
                          child: Text(AppLocalizations.of(context)!.retry),
                        ),
                      ],
                    ),
                  );
                }

                final clubes = snapshot.data ?? [];

                if (clubes.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shield_outlined,
                            size: 48,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.3)),
                        VerticalSpacing(12),
                        Text(
                          AppLocalizations.of(context)!.noClubs,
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
                  itemCount: clubes.length,
                  separatorBuilder: (_, __) => VerticalSpacing(8),
                  itemBuilder: (context, index) {
                    final c = clubes[index];
                    return ClubCard(
                      clubName:  c['nombre_club'] as String,
                      teams:     c['_equipos_count'].toString(),
                      players:   c['_miembros_count'].toString(),
                      onCardTap: () {},
                      onEditTap: () => _abrirFormulario(clubData: c),
                      onDeleteTap: () => _confirmarEliminar(
                        c['pk_id_club'] as int,
                        c['nombre_club'] as String,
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