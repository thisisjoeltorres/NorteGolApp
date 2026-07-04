import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:nortegol_app/views/components/chip_button.dart';
import 'package:nortegol_app/views/components/match_card.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/shared_prefs.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late String? userName;

  @override
  void initState() {
    super.initState();
    userName = '';
    _loadUserData();
  }

  void _loadUserData() async {
    await SharedPrefs().reload();
    setState(() {
      userName = SharedPrefs().prefs.getString('userName') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth  = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return SizedBox(
      height: screenHeight,
      width:  screenWidth,
      child: Padding(
        padding: const EdgeInsets.only(
          bottom: 32.0,
          left:   24.0,
          right:  24.0,
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  CustomScrollView(
                    slivers: [
                      SliverList(
                        delegate: SliverChildListDelegate([
                          Text(
                            getLabelForTime(context),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 16.0,
                            ),
                          ),
                          VerticalSpacing(8.0),
                          Text(
                            'Jesús Esteban',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize:   24.0,
                              fontFamily: 'DMSans',
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          VerticalSpacing(16.0),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.myTeams,
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              ChipButton(
                                buttonText:
                                AppLocalizations.of(context)!.seeAll,
                              ),
                            ],
                          ),
                          VerticalSpacing(16.0),
                          Text(
                            AppLocalizations.of(context)!.recentMatches,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          VerticalSpacing(16.0),
                          Column(
                            children: [
                              MatchCard(
                                isFinished:  true,
                                date:        'Marzo 24, 2026',
                                localTeam:   'Atalaya F.C.',
                                rivalTeam:   'Trigal F.C.',
                                localGoals:  2,
                                rivalGoals:  1,
                                onCardTap:   () {},
                              ),
                              VerticalSpacing(8.0),
                              MatchCard(
                                isFinished:  true,
                                date:        'Marzo 24, 2026',
                                localTeam:   'Atalaya F.C.',
                                rivalTeam:   'Trigal F.C.',
                                localGoals:  2,
                                rivalGoals:  1,
                                onCardTap:   () {},
                              ),
                            ],
                          ),
                          VerticalSpacing(24.0),
                        ]),
                      ),
                    ],
                  ),
                  // Gradiente de fade en el borde inferior
                  Positioned(
                    bottom: -1.0,
                    child: SizedBox(
                      width:  screenWidth,
                      height: 24.0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end:   Alignment.bottomCenter,
                            colors: [
                              Theme.of(context)
                                  .colorScheme
                                  .surface
                                  .withOpacity(0.0),
                              Theme.of(context)
                                  .colorScheme
                                  .surface
                                  .withOpacity(1.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String timeOfDay() {
    final hour = DateTime.now().hour;
    if (hour > 12 && hour < 18) return 'afternoon';
    if (hour >= 18 && hour < 24) return 'evening';
    return 'morning';
  }

  String getLabelForTime(BuildContext context) {
    switch (timeOfDay()) {
      case 'afternoon': return AppLocalizations.of(context)!.goodAfternoon;
      case 'evening':   return AppLocalizations.of(context)!.goodEvening;
      default:          return AppLocalizations.of(context)!.goodMorning;
    }
  }
}