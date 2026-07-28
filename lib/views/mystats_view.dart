import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class MyStatsView extends StatefulWidget {
  const MyStatsView({super.key});

  @override
  State<MyStatsView> createState() => _MyStatsViewState();
}

class _MyStatsViewState extends State<MyStatsView> {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text(AppLocalizations.of(context)!.myStats));
  }
}
