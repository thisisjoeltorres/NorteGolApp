import 'package:flutter/material.dart';
import 'package:nortegol_app/views/components/player_card.dart';
import 'package:nortegol_app/views/player_form_view.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PlayersView extends StatefulWidget {

  const PlayersView(
      {super.key});

  @override
  State<PlayersView> createState() => _PlayersViewState();
}

class _PlayersViewState extends State<PlayersView> {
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
          padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(
                'assets/images/brand/nortegol-logo.svg',
                height: 32,
              ),
              VerticalSpacing(24.0),
              Text(
                AppLocalizations.of(context)!.players,
                style: Theme.of(context).textTheme.displayMedium,
              ),
              VerticalSpacing(8.0),
              Text(
                AppLocalizations.of(context)!.playersDescription,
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
                      onTap: () => {},
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.0),
                          color: Colors.black,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                          child: Text(
                            AppLocalizations.of(context)!.addAPlayer,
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
              PlayerCard(
                onCardTap: () {},
                onEditTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PlayerFormView(
                        clubData: {
                          'clubName': "Atletico Norte F.C.",
                          'city': "San José de Cúcuta",
                        },
                      ),
                    ),
                  );
                },
                playerName: "John Latorre",
                playerNumber: "24",
                teamName: "SUB 14-B",
                position: "Delantero",
                enabled: true,
              ),
              VerticalSpacing(8.0),
              PlayerCard(
                onCardTap: () {},
                onEditTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PlayerFormView(
                        clubData: {
                          'clubName': "Atletico Norte F.C.",
                          'city': "San José de Cúcuta",
                        },
                      ),
                    ),
                  );
                },
                playerName: "Alexander Perez",
                playerNumber: "12",
                teamName: "SUB 14-A",
                position: "Lateral",
                enabled: true,
              ),
              VerticalSpacing(8.0),
              PlayerCard(
                onCardTap: () {},
                onEditTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PlayerFormView(
                        clubData: {
                          'clubName': "Atletico Norte F.C.",
                          'city': "San José de Cúcuta",
                        },
                      ),
                    ),
                  );
                },
                playerName: "Manuel Contreras",
                playerNumber: "32",
                teamName: "SUB 14-B",
                position: "Defensa",
                enabled: false,
              )
            ],
          ),
        ),
      ),
    );
  }
}
