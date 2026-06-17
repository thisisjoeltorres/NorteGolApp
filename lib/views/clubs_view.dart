import 'package:flutter/material.dart';
import 'package:nortegol_app/views/club_form_view.dart';
import 'package:nortegol_app/views/components/club_card.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ClubsView extends StatefulWidget {

  const ClubsView(
      {super.key});

  @override
  State<ClubsView> createState() => _ClubsViewState();
}

class _ClubsViewState extends State<ClubsView> {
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
                AppLocalizations.of(context)!.clubs,
                style: Theme.of(context).textTheme.displayMedium,
              ),
              VerticalSpacing(8.0),
              Text(
                AppLocalizations.of(context)!.clubsDescription,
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
                          MaterialPageRoute(builder: (context) => ClubFormView()),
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
                            AppLocalizations.of(context)!.addAClub,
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
              ClubCard(
                onCardTap: () {},
                onEditTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ClubFormView(
                        clubData: {
                          'clubName': "Atletico Norte F.C.",
                          'city': "San José de Cúcuta",
                        },
                      ),
                    ),
                  );
                },
                clubName: "Atletico Norte F.C.",
                city: "San José de Cúcuta",
                teams: "8",
                players: "40",
              ),
              VerticalSpacing(8.0),
              ClubCard(
                onCardTap: () {},
                onEditTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ClubFormView(
                        clubData: {
                          'clubName': "Atletico Norte F.C.",
                          'city': "San José de Cúcuta",
                        },
                      ),
                    ),
                  );
                },
                clubName: "Atletico Norte F.C.",
                city: "San José de Cúcuta",
                teams: "4",
                players: "24",
              )
            ],
          ),
        ),
      ),
    );
  }
}
