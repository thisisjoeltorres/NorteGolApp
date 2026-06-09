import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ChipStatus extends StatelessWidget {
  final bool isEnabled;

  const ChipStatus({super.key, required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(decoration: BoxDecoration(
      color: isEnabled ? Color(0xFF1A9A00) : Color(0x1606090F),
      borderRadius: BorderRadius.circular(16.0),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
        child: Text(
          isEnabled ? AppLocalizations.of(context)!.enabled : AppLocalizations.of(context)!.disabled,
          style: TextStyle(
            fontSize: 10.0,
            color: isEnabled ? Color(0xFFFFFFFF) : Color(0xFF06090F),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
