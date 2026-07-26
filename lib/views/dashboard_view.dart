import 'package:cron/cron.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nortegol_app/views/clubs_view.dart';
import 'package:nortegol_app/views/components/bottom-navbar.dart';
import 'package:nortegol_app/views/home_view.dart';
import 'package:nortegol_app/views/matches_view.dart';
import 'package:nortegol_app/views/players_view.dart';
import 'package:nortegol_app/views/profile_view.dart';
import 'package:nortegol_app/views/teams_view.dart';
import 'package:nortegol_app/views/utils/custom-page-router.dart';
import 'package:nortegol_app/views/utils/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class MisEstadisticasView extends StatelessWidget {
  const MisEstadisticasView({super.key});
  @override
  Widget build(BuildContext context) =>
      Center(child: Text(AppLocalizations.of(context)!.myStats));
}

class DashboardView extends StatefulWidget {
  final UsuarioSesion sesion;
  final int customIndex;

  const DashboardView({
    super.key,
    required this.sesion,
    this.customIndex = 0,
  });

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  int _currentIndex = 0;
  late final Cron _cron;

  List<Widget> get _screens {
    if (widget.sesion.esStaff) {
      return [
        HomeView(sesion: widget.sesion),
        const ClubsView(),
        MatchesView(sesion: widget.sesion),  // ← lista de partidos + botón nuevo
        const TeamsView(),
        const PlayersView(),
      ];
    }
    // Jugador: partidos recientes y sus estadísticas
    return [
      MatchesView(sesion: widget.sesion),
      const MisEstadisticasView(),
    ];
  }

  List<BottomNavItem> get _navItems {
    if (widget.sesion.esStaff) {
      return [
        BottomNavItem(icon: Icons.home_rounded,          label: AppLocalizations.of(context)!.home),
        BottomNavItem(icon: Icons.shield_rounded,        label: AppLocalizations.of(context)!.clubs),
        BottomNavItem(icon: Icons.sports_soccer_rounded, label: AppLocalizations.of(context)!.matches),
        BottomNavItem(icon: Icons.groups_rounded,        label: AppLocalizations.of(context)!.teams),
        BottomNavItem(icon: Icons.person_rounded,        label: AppLocalizations.of(context)!.players),
      ];
    }
    return [
      BottomNavItem(icon: Icons.sports_soccer_rounded, label: AppLocalizations.of(context)!.matches),
      BottomNavItem(icon: Icons.bar_chart_rounded,     label: AppLocalizations.of(context)!.myStats),
    ];
  }

  void _abrirPerfil() {
    Navigator.of(context).push(
      CustomPageRoute(ProfileView(sesion: widget.sesion)),
    );
  }

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.customIndex;
    _cron = Cron();
  }

  @override
  void dispose() {
    _cron.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 80.0,
        titleSpacing: 24.0,
        title: SvgPicture.asset(
          'assets/images/brand/nortegol-logo.svg',
          height: 28,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: _abrirPerfil,
              child: CircleAvatar(
                radius: 24,
                backgroundColor:
                Theme.of(context).colorScheme.primary.withOpacity(0.1),
                child: Icon(
                  Icons.person_rounded,
                  size: 24,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: BottomNavbar(
            context:      context,
            currentIndex: _currentIndex,
            items:        _navItems,
            sesion:       widget.sesion,
            onTap: (index) => setState(() => _currentIndex = index),
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: _screens[_currentIndex],
      ),
    );
  }
}