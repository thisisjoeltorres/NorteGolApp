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

  const MatchCard({
    super.key,
    required this.onCardTap,
    required this.isFinished,
    required this.date,
    required this.localTeam,
    required this.rivalTeam,
    required this.localGoals,
    required this.rivalGoals,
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

    return InkWell(
      borderRadius: BorderRadius.circular(16.0),
      onTap: onCardTap,
      child: DecoratedBox(decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
              width: 1.0,
              color: Color(0xFFE2E2E2)
          )
        ),
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    isFinished ? AppLocalizations.of(context)!.finished.toUpperCase() : AppLocalizations.of(context)!.inProgress.toLowerCase(),
                    style: TextStyle(
                      fontSize: 12.0,
                      color: Color(0xFF06090F),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    date,
                    style: TextStyle(
                      fontSize: 12.0,
                      color: Color(0xFF06090F),
                      fontWeight: FontWeight.w600,
                    ),
                  )
                ],
              ),
              VerticalSpacing(16.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TeamStats(
                      teamName: localTeam,
                      status: localStatus,
                      events: [
                        {
                          'minute': "14'",
                          'player': 'Vini Jr.',
                        },
                      ],
                    ),
                  ),
                  HorizontalSpacing(8.0),
                  Column(
                    children: [
                      VerticalSpacing(16.0),
                      Text(
                        "$localGoals - $rivalGoals",
                        style: TextStyle(
                          fontSize: 24.0,
                          color: Color(0xFF06090F),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  HorizontalSpacing(8.0),
                  // Estadisticas del equipo rival
                  Expanded(
                    child: TeamStats(
                      teamName: rivalTeam,
                      status: rivalStatus,
                      events: [
                        {
                          'minute': "14'",
                          'player': 'Vini Jr.',
                        },
                        {
                          'minute': "42'",
                          'player': 'Bellingham',
                        },
                      ],
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
