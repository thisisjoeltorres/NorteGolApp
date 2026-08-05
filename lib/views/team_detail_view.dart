import 'package:flutter/material.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/services/team_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class TeamDetailView extends StatefulWidget {
  final Map<String, dynamic> equipo;
  const TeamDetailView({super.key, required this.equipo});

  @override
  State<TeamDetailView> createState() => _TeamDetailViewState();
}

class _TeamDetailViewState extends State<TeamDetailView> {
  final _service = TeamService();

  late Future<List<Map<String, dynamic>>> _futureJugadoresEquipo;
  bool _huboCambios = false;

  @override
  void initState() {
    super.initState();
    _cargarJugadores();
  }

  void _cargarJugadores() {
    setState(() {
      _futureJugadoresEquipo = _service.listarJugadoresDeEquipo(
        widget.equipo['pk_id_equipo'] as int,
      );
    });
  }

  Future<void> _quitarDelEquipo(int idMiembro, String nombre) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppLocalizations.of(context)!.removeFromTeam),
        content: Text('${AppLocalizations.of(context)!.wantToRemove} $nombre ${AppLocalizations.of(context)!.fromTeam}\n\n${AppLocalizations.of(context)!.playerWillBeAvailable}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(AppLocalizations.of(context)!.remove,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirmar != true) return;

    try {
      await _service.quitarJugadorDeEquipo(idMiembro: idMiembro);
      _huboCambios = true;
      _cargarJugadores();
    } catch (e) {
      if (!mounted) return;
      _snackError('${AppLocalizations.of(context)!.error}: ${e.toString()}');
    }
  }

  Future<void> _abrirSelectorJugadores() async {
    final idEquipo = widget.equipo['pk_id_equipo'] as int;

    // Cargar jugadores sin equipo
    List<Map<String, dynamic>> disponibles = [];
    try {
      disponibles = await _service.listarJugadoresSinEquipo();
    } catch (e) {
      _snackError(AppLocalizations.of(context)!.errorLoadingPlayers);
      return;
    }

    if (!mounted) return;

    if (disponibles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(AppLocalizations.of(context)!.noTeamlessPlayers, style: TextStyle(
          color: Theme.of(context).colorScheme.surface,
        ),),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Theme.of(context).colorScheme.onSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0)
        ),
      ));
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => _SelectorJugadores(
        disponibles: disponibles,
        onAgregar: (idMiembro) async {
          Navigator.of(ctx).pop();
          try {
            await _service.asignarJugadorAEquipo(
              idMiembro: idMiembro,
              idEquipo:  idEquipo,
            );
            _huboCambios = true;
            _cargarJugadores();
          } catch (e) {
            if (!mounted) return;
            _snackError('${AppLocalizations.of(context)!.errorAdding}: ${e.toString()}');
          }
        },
      ),
    );
  }

  void _snackError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Theme.of(context).colorScheme.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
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
    final nombreEquipo = widget.equipo['nombre_equipo'] as String;
    final club = widget.equipo['clubes'] as Map<String, dynamic>?;
    final nombreClub = club?['nombre_club'] as String? ?? 'Sin club';

    return PopScope(
      // Al volver, notifica TeamsView si hubo cambios para refrescar
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && _huboCambios) {
          // TeamsView detecta el true en Navigator.pop
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 80.0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.of(context).pop(_huboCambios),
          ),
          title: Column(
            children: [
              Text(nombreEquipo,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
              Text(nombreClub,
                  style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.5))),
            ],
          ),
          centerTitle: true,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton.icon(
                onPressed: _abrirSelectorJugadores,
                icon: Icon(Icons.person_add_rounded, size: 18, color: Theme.of(context).colorScheme.onSurface,),
                label: Text(AppLocalizations.of(context)!.add, style: TextStyle(color: Theme.of(context).colorScheme.onSurface),),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
        body: FutureBuilder<List<Map<String, dynamic>>>(
          future: _futureJugadoresEquipo,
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
                    TextButton(
                        onPressed: _cargarJugadores,
                        child: Text(AppLocalizations.of(context)!.retry)),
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
                    Icon(Icons.groups_outlined,
                        size: 56,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.25)),
                    VerticalSpacing(16),
                    Text(AppLocalizations.of(context)!.noPlayersYetOnTeam,
                        style: TextStyle(fontSize: 15)),
                    VerticalSpacing(8),
                    TextButton.icon(
                      onPressed: _abrirSelectorJugadores,
                      icon: Icon(Icons.person_add_rounded, color: Theme.of(context).colorScheme.onSurface),
                      label: Text(AppLocalizations.of(context)!.addPlayers, style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface
                      ),),
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 16),
              itemCount: jugadores.length,
              separatorBuilder: (_, __) => VerticalSpacing(8),
              itemBuilder: (_, i) {
                final j = jugadores[i];
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: const Color(0xFFE2E2E2), width: 1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      // Dorsal
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.black12,
                        child: Text(
                          j['numero_dorsal']?.toString() ?? '?',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface,
                          ),
                        ),
                      ),
                      const HorizontalSpacing(12),
                      // Nombre y posición
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(j['nombre'] as String,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            Text(
                              _labelPosicion(j['posicion'] as String?),
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF5F677F)),
                            ),
                          ],
                        ),
                      ),
                      // Botón quitar
                      IconButton(
                        icon: Icon(Icons.person_remove_rounded,
                            size: 20,
                            color: Theme.of(context)
                                .colorScheme
                                .error
                                .withOpacity(0.7)),
                        onPressed: () => _quitarDelEquipo(
                          j['pk_id_miembro'] as int,
                          j['nombre'] as String,
                        ),
                        tooltip: AppLocalizations.of(context)!.removeFromTeam,
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

// Modal selector de jugadores disponibles
class _SelectorJugadores extends StatefulWidget {
  final List<Map<String, dynamic>> disponibles;
  final Future<void> Function(int idMiembro) onAgregar;

  const _SelectorJugadores({
    required this.disponibles,
    required this.onAgregar,
  });

  @override
  State<_SelectorJugadores> createState() => _SelectorJugadoresState();
}

class _SelectorJugadoresState extends State<_SelectorJugadores> {
  String _busqueda = '';

  List<Map<String, dynamic>> get _filtrados {
    if (_busqueda.isEmpty) return widget.disponibles;
    return widget.disponibles.where((j) {
      final nombre = (j['nombre'] as String).toLowerCase();
      final dorsal = j['numero_dorsal']?.toString() ?? '';
      final doc    = j['numero_documento'] as String? ?? '';
      return nombre.contains(_busqueda.toLowerCase()) ||
          dorsal.contains(_busqueda) ||
          doc.contains(_busqueda);
    }).toList();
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
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: EdgeInsets.only(
        top: 20, left: 20, right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context)!.addPlayers,
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                  Text(
                    '${widget.disponibles.length} ${AppLocalizations.of(context)!.player.toLowerCase()}${widget.disponibles.length != 1 ? 'es' : ''} disponible${widget.disponibles.length != 1 ? 's' : ''}',
                    style: const TextStyle(
                        fontSize: 13, color: Colors.black54),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 28),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),

          VerticalSpacing(16),

          // Buscador
          TextField(
            onChanged: (v) => setState(() => _busqueda = v),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.searchByName,
              prefixIcon: const Icon(Icons.search, color: Colors.black54),
              filled: true,
              fillColor: Colors.grey[100],
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
            ),
          ),

          VerticalSpacing(16),

          // Lista
          Expanded(
            child: _filtrados.isEmpty
                ? Center(
                child: Text(AppLocalizations.of(context)!.noPlayersFound,
                    style: TextStyle(color: Colors.black45)))
                : ListView.builder(
              itemCount: _filtrados.length,
              physics: const BouncingScrollPhysics(),
              itemBuilder: (_, i) {
                final j = _filtrados[i];
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                        color: Colors.grey[200]!, width: 1.5),
                  ),
                  color: Colors.grey[50],
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 4),
                    leading: CircleAvatar(
                      backgroundColor: Colors.grey[300],
                      foregroundColor: Colors.black87,
                      child: Text(
                        j['numero_dorsal']?.toString() ?? '?',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(j['nombre'] as String,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      _labelPosicion(j['posicion'] as String?),
                      style: const TextStyle(
                          fontSize: 12, color: Colors.black54),
                    ),
                    trailing: Icon(Icons.add_circle_rounded,
                        color: Theme.of(context).colorScheme.primary),
                    onTap: () => widget.onAgregar(
                        j['pk_id_miembro'] as int),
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