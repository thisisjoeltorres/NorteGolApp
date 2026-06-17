import 'package:flutter/material.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class TeamCard extends StatelessWidget {
  final VoidCallback onCardTap;
  final VoidCallback onEditTap;
  final String teamName;
  final String clubName;
  final int players;
  final String league;

  const TeamCard({super.key, required this.onCardTap, required this.clubName, required this.players, required this.teamName, required this.league, required this.onEditTap});

  @override
  Widget build(BuildContext context) {
    int maxPlayers = 25;

    return InkWell(
      borderRadius: BorderRadius.circular(16.0),
      onTap: onCardTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            width: 1.0,
            color: Color(0xFFE2E2E2)
          )
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20.0, horizontal: 20.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        teamName,
                        style: TextStyle(
                          fontSize: 16.0,
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      VerticalSpacing(4.0),
                      Text(
                        clubName,
                        style: TextStyle(
                          fontSize: 14.0,
                          color: Color(0xFF5F677F),
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    ],
                  ),
                  PopupMenuButton<String>(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                    icon: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0x1606090F),
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Icon(
                          Icons.more_vert_rounded,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                    onSelected: (value) {
                      if (value == 'edit') {
                        onEditTap(); // Ejecuta la acción de edición
                      }
                    },
                    itemBuilder: (BuildContext context) => [
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 20, color: Colors.black87),
                            HorizontalSpacing(8.0),
                            Text('Editar Equipo'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              VerticalSpacing(16.0),
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.players,
                        style: TextStyle(
                        fontSize: 14.0,
                        color: Color(0xFF5F677F),
                        fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        "${players.toString()} / $maxPlayers",
                        style: TextStyle(
                        fontSize: 14.0,
                        color: Color(0xFF5F677F),
                        fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  VerticalSpacing(8.0),
                  LinearProgressIndicator(
                    value: players / maxPlayers,
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  VerticalSpacing(8.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(AppLocalizations.of(context)!.league, style: TextStyle(
                        fontSize: 14.0,
                        color: Color(0xFF5F677F),
                        fontWeight: FontWeight.w500,
                      ),),
                      Text(league, style: TextStyle(
                        fontSize: 14.0,
                        color: Color(0xFF5F677F),
                        fontWeight: FontWeight.w500,
                      ),),
                    ],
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


