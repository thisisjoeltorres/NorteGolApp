import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:nortegol_app/views/components/nav-button.dart';
import 'package:nortegol_app/views/utils/services/auth_service.dart';
import 'package:nortegol_app/views/utils/shared_prefs.dart';
import 'package:showcaseview/showcaseview.dart';

// Modelo de ítem (definido en dashboard_view.dart, reutilizado aquí)
// Si prefieres, puedes moverlo a un archivo propio en models/
class BottomNavItem {
  final IconData icon;
  final String label;
  const BottomNavItem({required this.icon, required this.label});
}

class BottomNavbar extends StatefulWidget {
  final BuildContext context;
  final int currentIndex;
  final Function(int) onTap;
  final List<BottomNavItem> items;
  final UsuarioSesion sesion;

  const BottomNavbar({
    super.key,
    required this.context,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    required this.sesion,
  });

  @override
  State<BottomNavbar> createState() => _BottomNavbarState();
}

class _BottomNavbarState extends State<BottomNavbar> {
  // Keys generados dinámicamente según cuántos ítems haya
  late final List<GlobalKey> _showcaseKeys;

  @override
  void initState() {
    super.initState();
    _showcaseKeys = List.generate(widget.items.length, (_) => GlobalKey());
    _checkTourCompletion(widget.context);
  }

  void _checkTourCompletion(BuildContext context) async {
    // Clave de tour diferente por rol para que cada uno vea su propio tour
    final tourKey = 'tourCompleted_${widget.sesion.rol.name}';
    try {
      final completed = SharedPrefs().prefs.getBool(tourKey);
      if (completed == null || !completed) {
        _startShowcase(tourKey);
      }
    } catch (e) {
      debugPrint('Error while checking tour completion: $e');
    }
  }

  void _startShowcase(String tourKey) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ShowCaseWidget.of(widget.context).startShowCase(_showcaseKeys);
    });
    _updateTourCompletion(tourKey);
  }

  void _updateTourCompletion(String tourKey) async {
    await SharedPrefs().prefs.setBool(tourKey, true);
    await SharedPrefs().reload();
  }

  // Título y descripción del showcase según el índice y el rol
  String _showcaseTitle(BuildContext context, int index) {
    final loc = AppLocalizations.of(context)!;
    if (widget.sesion.esStaff) {
      return switch (index) {
        0 => loc.tourHome,
        1 => loc.tourClubs,        // Clubes
        2 => loc.tourMatches,     // Partido
        3 => loc.tourTeams,      // Equipos
        4 => loc.tourPlayers,   // Jugadores
        _ => '',
      };
    }
    // Jugador
    return switch (index) {
      0 => loc.tourHome,     // Dashboard / Partidos
      1 => loc.tourMyStats, // Estadisticas
      _ => '',
    };
  }

  String _showcaseDesc(BuildContext context, int index) {
    final loc = AppLocalizations.of(context)!;
    if (widget.sesion.esStaff) {
      return switch (index) {
        0 => loc.tourHomeDescription,
        1 => loc.tourClubsDescription,
        2 => loc.tourMatchesDescription,
        3 => loc.tourTeamsDescription,
        4 => loc.tourPlayersDescription,
        _ => '',
      };
    }
    return switch (index) {
      0 => loc.tourHomeDescription,
      1 => loc.tourMyStatsDescription,
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    const double gap = 4.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface,
        borderRadius: BorderRadius.circular(64.0),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: gap),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(widget.items.length, (index) {
            final item = widget.items[index];
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: gap / 2),
                child: Showcase(
                  key: _showcaseKeys[index],
                  title: _showcaseTitle(context, index),
                  description: _showcaseDesc(context, index),
                  tooltipBorderRadius: BorderRadius.circular(24.0),
                  tooltipPadding: const EdgeInsets.symmetric(
                      vertical: 16.0, horizontal: 16.0),
                  targetPadding: const EdgeInsets.symmetric(
                      vertical: 4.0, horizontal: 4.0),
                  targetBorderRadius: BorderRadius.circular(32.0),
                  tooltipBackgroundColor:
                  Theme.of(context).colorScheme.surfaceContainer,
                  titlePadding: const EdgeInsets.only(bottom: 8.0),
                  scaleAnimationCurve: Curves.ease,
                  titleTextStyle: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16.0,
                    fontFamily: 'Inter',
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  descTextStyle: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14.0,
                    fontFamily: 'Inter',
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                  child: GestureDetector(
                    onTap: () => widget.onTap(index),
                    child: NavButton(
                      icon: item.icon,
                      selected: widget.currentIndex == index,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}