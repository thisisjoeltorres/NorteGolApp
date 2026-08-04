import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:nortegol_app/views/components/card_section.dart';
import 'package:nortegol_app/views/styles/spaces.dart';

class ClubCard extends StatelessWidget {
  final VoidCallback onCardTap;
  final VoidCallback onEditTap;
  final VoidCallback onDeleteTap;
  final String clubName;
  final String teams;
  final String players;

  const ClubCard({
    super.key,
    required this.onCardTap,
    required this.onEditTap,
    required this.onDeleteTap,
    required this.clubName,
    required this.teams,
    required this.players,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16.0),
      onTap: onCardTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(width: 1.0, color: const Color(0xFFE2E2E2)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 20.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Nombre del club
                  Expanded(
                    child: Text(
                      clubName,
                      style: TextStyle(
                        fontSize: 24.0,
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // Menú contextual
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0)),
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
                      if (value == 'edit')   onEditTap();
                      if (value == 'delete') onDeleteTap();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit_outlined,
                                size: 20, color: Colors.black87),
                            HorizontalSpacing(8.0),
                            Text(AppLocalizations.of(context)!.editClub),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline_rounded,
                                size: 20,
                                color: Theme.of(context).colorScheme.error),
                            HorizontalSpacing(8.0),
                            Text(
                              AppLocalizations.of(context)!.deleteClub,
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.error),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              VerticalSpacing(16.0),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: CardSection(
                      sectionName:  AppLocalizations.of(context)!.teams,
                      sectionValue: teams,
                      icon: Icons.sports_soccer_rounded,
                    ),
                  ),
                  HorizontalSpacing(8.0),
                  Expanded(
                    child: CardSection(
                      sectionName:  AppLocalizations.of(context)!.players,
                      sectionValue: players,
                      icon: Icons.group_rounded,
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
}