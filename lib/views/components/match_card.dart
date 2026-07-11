// lib/views/components/match_card.dart

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:nortegol_app/enums/enums.dart';
import 'package:nortegol_app/views/components/team_stats.dart';
import 'package:nortegol_app/views/styles/spaces.dart';

class MatchCard extends StatelessWidget {
  final VoidCallback onCardTap;
  final bool isFinished;
  final String date;
  final String localTeam;
  final String rivalTeam;
  final int localGoals;
  final int rivalGoals;
  final int? localTeamId;       // fk_id_equipo local — para filtrar goles
  final List<Map<String, dynamic>> goles; // lista de goles con minuto, miembro, fk_id_equipo

  const MatchCard({
    super.key,
    required this.onCardTap,
    required this.isFinished,
    required this.date,
    required this.localTeam,
    required this.rivalTeam,
    required this.localGoals,
    required this.rivalGoals,
    this.localTeamId,
    this.goles = const [],
  });

  @override
  Widget build(BuildContext context) {
    MatchStatus localStatus = MatchStatus.unknown;
    MatchStatus rivalStatus = MatchStatus.unknown;

    if (isFinished) {
      if (localGoals > rivalGoals) {
        localStatus = MatchStatus.won;
        rivalStatus = MatchStatus.lost;
      } else if (localGoals < rivalGoals) {
        localStatus = MatchStatus.lost;
        rivalStatus = MatchStatus.won;
      } else {
        localStatus = MatchStatus.draw;
        rivalStatus = MatchStatus.draw;
      }
    }

    // Separar goles por equipo usando fk_id_equipo
    final golesLocal = goles
        .where((g) => g['fk_id_equipo'] == localTeamId)
        .map((g) => {
      'minute': "${g['minuto']}'",
      'player': _primerNombre(
          (g['miembro'] as Map<String, dynamic>?)?['nombre'] as String?),
    })
        .toList();

    final golesRival = goles
        .where((g) => g['fk_id_equipo'] != localTeamId)
        .map((g) => {
      'minute': "${g['minuto']}'",
      'player': _primerNombre(
          (g['miembro'] as Map<String, dynamic>?)?['nombre'] as String?),
    })
        .toList();

    return InkWell(
      borderRadius: BorderRadius.circular(16.0),
      onTap: onCardTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(width: 1.0, color: const Color(0xFFE2E2E2)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Estado + fecha
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Chip EN VIVO o FINALIZADO
                  isFinished
                      ? Text(
                    AppLocalizations.of(context)!.finished.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12.0,
                      color: Color(0xFF06090F),
                      fontWeight: FontWeight.w600,
                    ),
                  )
                      : Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF287D00).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6, height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFF287D00),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          'EN VIVO',
                          style: TextStyle(
                            fontSize: 11.0,
                            color: Color(0xFF287D00),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    date,
                    style: const TextStyle(
                      fontSize: 12.0,
                      color: Color(0xFF06090F),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              VerticalSpacing(16.0),

              // Equipos + marcador
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TeamStats(
                      teamName: localTeam,
                      status:   localStatus,
                      events:   golesLocal,
                    ),
                  ),
                  HorizontalSpacing(8.0),
                  Column(
                    children: [
                      VerticalSpacing(16.0),
                      Text(
                        '$localGoals - $rivalGoals',
                        style: const TextStyle(
                          fontSize: 24.0,
                          color: Color(0xFF06090F),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  HorizontalSpacing(8.0),
                  Expanded(
                    child: TeamStats(
                      teamName: rivalTeam,
                      status:   rivalStatus,
                      events:   golesRival,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Devuelve solo el primer nombre para que quepa en el card
  String _primerNombre(String? nombre) {
    if (nombre == null || nombre.isEmpty) return '—';
    return nombre.split(' ').first;
  }
}