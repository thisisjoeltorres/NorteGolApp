import 'package:flutter/material.dart';
import 'package:nortegol_app/views/styles/spaces.dart';

class TeamItem extends StatelessWidget {
  const TeamItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: Color(0x1606090F),
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Icon(Icons.shield_rounded, color: Theme.of(context).colorScheme.onSurface, size: 32),
          ),
        ),
        VerticalSpacing(8.0),
        Text(
          "Equipo A",
          style: TextStyle(
            fontSize: 14.0,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
