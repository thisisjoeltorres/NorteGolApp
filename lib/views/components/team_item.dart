// lib/views/components/team_item.dart

import 'package:flutter/material.dart';
import 'package:nortegol_app/views/styles/spaces.dart';

class TeamItem extends StatelessWidget {
  final String nombre;
  const TeamItem({super.key, required this.nombre});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0x1606090F),
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Icon(
              Icons.shield_rounded,
              color: Theme.of(context).colorScheme.onSurface,
              size: 32,
            ),
          ),
        ),
        VerticalSpacing(8.0),
        SizedBox(
          width: 100,
          child: Text(
            nombre,
            style: TextStyle(
              fontSize: 13.0,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}