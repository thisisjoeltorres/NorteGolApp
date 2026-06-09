import 'package:flutter/material.dart';

class ChipButton extends StatelessWidget {
  final bool isEnabled;
  final String buttonText;

  const ChipButton({super.key, required this.buttonText, this.isEnabled = true});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(decoration: BoxDecoration(
      color: isEnabled ? Color(0xFF06090F) : Color(0x1606090F),
      borderRadius: BorderRadius.circular(16.0),
    ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Text(
          buttonText,
          style: TextStyle(
            fontSize: 12.0,
            color: isEnabled ? Color(0xFFFFFFFF) : Color(0xFF06090F),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
