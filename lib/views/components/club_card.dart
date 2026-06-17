import 'package:flutter/material.dart';
import 'package:nortegol_app/views/components/card_section.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ClubCard extends StatelessWidget {
  final VoidCallback onCardTap;
  final VoidCallback onEditTap;
  final String clubName;
  final String city;
  final String teams;
  final String players;

  const ClubCard({super.key, required this.onCardTap, required this.clubName, required this.city, required this.teams, required this.players, required this.onEditTap});

  @override
  Widget build(BuildContext context) {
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
                        clubName,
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
                        city,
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
                            Text('Editar Club'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              VerticalSpacing(12.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: CardSection(sectionName: AppLocalizations.of(context)!.teams, sectionValue: teams)
                  ),
                  HorizontalSpacing(8.0),
                  Expanded(
                      child: CardSection(sectionName: AppLocalizations.of(context)!.players, sectionValue: players)
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}


