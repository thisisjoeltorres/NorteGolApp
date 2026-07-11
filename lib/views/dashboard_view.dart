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

class MisEstadisticasView extends StatelessWidget {
  const MisEstadisticasView({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Mis estadísticas'));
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
        BottomNavItem(icon: Icons.home_rounded,          label: 'Inicio'),
        BottomNavItem(icon: Icons.shield_rounded,        label: 'Clubes'),
        BottomNavItem(icon: Icons.sports_soccer_rounded, label: 'Partidos'),
        BottomNavItem(icon: Icons.groups_rounded,        label: 'Equipos'),
        BottomNavItem(icon: Icons.person_rounded,        label: 'Jugadores'),
      ];
    }
    return [
      BottomNavItem(icon: Icons.sports_soccer_rounded, label: 'Partidos'),
      BottomNavItem(icon: Icons.bar_chart_rounded,     label: 'Mis stats'),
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