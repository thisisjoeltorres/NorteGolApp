import 'package:flutter/material.dart';
import 'package:nortegol_app/views/styles/spaces.dart';

class CardSection extends StatelessWidget {
  final String sectionName;
  final String sectionValue;

  const CardSection({super.key, required this.sectionName, required this.sectionValue});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(decoration: BoxDecoration(
      color: Color(0x1606090F),
      borderRadius: BorderRadius.circular(16.0),
    ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              sectionName,
              style: TextStyle(
                fontSize: 14.0,
                color: Color(0xFF06090F),
                fontWeight: FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            VerticalSpacing(2.0),
            Text(
              sectionValue,
              style: TextStyle(
                fontSize: 14.0,
                color: Color(0xFF06090F),
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
