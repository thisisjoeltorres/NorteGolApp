import 'package:flutter/material.dart';
import 'package:nortegol_app/enums/enums.dart';
import 'package:nortegol_app/views/styles/spaces.dart';

class TeamStats extends StatelessWidget {
  final String teamName;
  final List<Map<String, dynamic>> events;
  final MatchStatus status;

  const TeamStats({
    super.key,
    required this.teamName,
    required this.events,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final Color themeColor = switch (status) {
      MatchStatus.won => Colors.green,
      MatchStatus.draw => Colors.blueGrey,
      MatchStatus.lost || MatchStatus.unknown => Colors.grey,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: themeColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Icon(Icons.shield_rounded, color: themeColor, size: 32),
              ),
            ),
            VerticalSpacing(8.0),
            Text(
              teamName,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.bold,
                color: themeColor,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              softWrap: true,
            ),
          ],
        ),

        if (events.isNotEmpty) VerticalSpacing(12.0),

        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: events.length,
          itemBuilder: (context, index) {
            final event = events[index];

            final String minute = event['minute'] ?? '';
            final String player = event['player'] ?? '';

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 4.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    child: Text(
                      minute,
                      style: const TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  HorizontalSpacing(8.0),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: SizedBox(
                      width: 2.0,
                      height: 16.0,
                    ),
                  ),
                  HorizontalSpacing(8.0),
                  Text(
                    player,
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}