import 'package:flutter/material.dart';
import 'package:nortegol_app/views/components/team_card.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nortegol_app/views/team_form_view.dart';

class TeamsView extends StatefulWidget {

  const TeamsView(
      {super.key});

  @override
  State<TeamsView> createState() => _TeamsViewState();
}

class _TeamsViewState extends State<TeamsView> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return SafeArea(
      child: SizedBox(
        height: screenHeight,
        width: screenWidth,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 32.0, left: 24.0, right: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.teams,
                style: Theme.of(context).textTheme.displayMedium,
              ),
              VerticalSpacing(8.0),
              Text(
                AppLocalizations.of(context)!.teamsDescription,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              VerticalSpacing(16.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Material(
                    borderRadius: BorderRadius.circular(16.0),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16.0),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => TeamFormView()),
                        );
                      },
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.0),
                          color: Colors.black,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                          child: Text(
                            AppLocalizations.of(context)!.addATeam,
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context).colorScheme.surface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              VerticalSpacing(16.0),
              TeamCard(
                onCardTap: () {},
                onEditTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TeamFormView(
                        teamData: {
                          'teamName': "SUB 14-A",
                          'club': "Atletico Norte F.C.",
                          'maxPlayers': "25",
                          'league': "Liga Nortesantandereana de Futbo",
                        },
                      ),
                    ),
                  );
                },
                teamName: "SUB 14-A",
                clubName: "Atletico Norte F.C.",
                players: 17,
                league: "Liga Nortesantandereana de Fútbol",
              ),
              VerticalSpacing(8.0),
              TeamCard(
                onCardTap: () {},
                onEditTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TeamFormView(
                        teamData: {
                          'teamName': "SUB 14-B",
                          'club': "Atletico Norte F.C.",
                          'maxPlayers': "25",
                          'league': "Liga Nortesantandereana de Futbo",
                        },
                      ),
                    ),
                  );
                },
                teamName: "SUB 14-B",
                clubName: "Atletico Norte F.C.",
                players: 24,
                league: "Liga Nortesantandereana de Fútbol",
              )
            ],
          ),
        ),
      ),
    );
  }

  String timeOfDay() {
    String dayOfTime = 'morning';
    final now = TimeOfDay.now();

    // Convert current time to DateTime
    final currentDateTime = DateTime.now();

    if (currentDateTime.hour > 12 && currentDateTime.hour < 18) {
      dayOfTime = 'afternoon';
    } else if (currentDateTime.hour >= 18 && currentDateTime.hour < 24) {
      dayOfTime = 'evening';
    }

    return dayOfTime;
  }

  String getLabelForTime(BuildContext context) {
    String currentTime = timeOfDay();

    if (currentTime == 'morning') {
      return AppLocalizations.of(context)!.goodMorning;
    } else if (currentTime == 'afternoon') {
      return AppLocalizations.of(context)!.goodAfternoon;
    } else {
      return AppLocalizations.of(context)!.goodEvening;
    }
  }
}
