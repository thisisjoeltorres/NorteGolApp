import 'package:flutter/material.dart';
import 'package:nortegol_app/views/components/chip_status.dart';
import 'package:nortegol_app/views/styles/spaces.dart';

class PlayerCard extends StatelessWidget {
  final VoidCallback onCardTap;
  final VoidCallback onEditTap;
  final String playerName;
  final String playerNumber;
  final String teamName;
  final String position;
  final bool enabled;

  const PlayerCard({super.key, required this.onCardTap, required this.playerName, required this.playerNumber, required this.teamName, required this.position, required this.enabled, required this.onEditTap});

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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    playerNumber,
                    style: TextStyle(
                      fontSize: 32.0,
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  HorizontalSpacing(16.0),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            playerName,
                            style: TextStyle(
                              fontSize: 16.0,
                              color: Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          HorizontalSpacing(8.0),
                          ChipStatus(isEnabled: enabled)
                        ],
                      ),
                      HorizontalSpacing(8.0),
                      Text(
                        "$teamName • $position",
                        style: TextStyle(
                          fontSize: 14.0,
                          color: Color(0xFF5F677F),
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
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
                        Text('Editar Jugador'),
                      ],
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


