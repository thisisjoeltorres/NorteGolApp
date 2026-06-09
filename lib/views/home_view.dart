import 'package:flutter/material.dart';
import 'package:nortegol_app/views/disclaimer_view.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:nortegol_app/views/utils/custom-page-router.dart';
import 'package:nortegol_app/views/utils/shared_prefs.dart';
import 'package:nortegol_app/views/components/health_card.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HomeView extends StatefulWidget {

  const HomeView(
      {super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _healthPrompt = TextEditingController();
  late String? userName;

  @override
  void initState() {
    userName = '';
    super.initState();
    _loadUserData();
  }

  InputDecoration _buildDecoration(String labelText, String hintText) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      hintStyle: TextStyle(
        color: Theme.of(context).colorScheme.tertiary,
      ),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      filled: true,
      fillColor: Theme.of(context).colorScheme.onSurfaceVariant,
      contentPadding:
      const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(32.0),
        borderSide: BorderSide(
            color: Theme.of(context).colorScheme.outline, width: 0.0),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(32.0),
        borderSide: BorderSide(
            color: Theme.of(context).colorScheme.outline, width: 0.0),
      ),
      border: const OutlineInputBorder(),
      suffixIcon: Icon(Icons.send_rounded, color: Colors.black)
    );
  }

  void _loadUserData() async {
    await SharedPrefs().reload();

    setState(() {
      userName = SharedPrefs().prefs.getString('userName') ?? '';
    });
  }

  void _sendMessage() {
    if (!_formKey.currentState!.validate()) return;

    final String message = _healthPrompt.text.trim();

    // Limpia el campo antes de navegar
    _healthPrompt.clear();

    // Navigator.of(context).push(
    //   CustomPageRoute(
    //     ChatbotView(
    //       initialUserMessage: message,
    //       chatStartedAt: DateTime.now(),
    //     ),
    //   ),
    // );
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return SafeArea(
        child: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/illustrations/gradient-bg.png'),
              fit: BoxFit.cover, // Stretches and zooms the image to cover the entire box without distortion
            ),
          ),
          child: SizedBox(
                height: screenHeight,
                width: screenWidth,
                child: Padding(
          padding: const EdgeInsets.only(
              top: 32.0, bottom: 32.0, left: 24.0, right: 24.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SvgPicture.asset(
                          'assets/images/brand/nortegol-logo.svg',
                          height: 16,
                        ),
                        VerticalSpacing(32.0),
                      ],
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Stack(children: [
                  CustomScrollView(slivers: [
                    SliverList(
                      delegate: SliverChildListDelegate([
                        VerticalSpacing(16.0),
                        Text(
                          getLabelForTime(context),
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16.0),
                          textAlign: TextAlign.start,
                          textScaler: const TextScaler.linear(1.0),
                        ),
                        VerticalSpacing(8.0),
                        Text.rich(
                          textScaler: const TextScaler.linear(1.0),
                          TextSpan(
                              text: '${userName ?? AppLocalizations.of(context)!.guestTitle}, ',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24.0, fontFamily: 'DMSans', color: Theme.of(context).colorScheme.onSurface),
                              children: <TextSpan>[
                                TextSpan(text: AppLocalizations.of(context)!.howAreYouFeelingToday,
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 24.0, fontWeight: FontWeight.normal, fontFamily: 'DMSans'),
                                )
                              ]
                          ),
                        ),
                        // Form(
                        //   key: _formKey,
                        //   child: Column(
                        //     children: [
                        //       Container(
                        //         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        //         decoration: BoxDecoration(
                        //           color: Theme.of(context).colorScheme.onSurfaceVariant,
                        //           borderRadius: BorderRadius.circular(32),
                        //         ),
                        //         child: Row(
                        //           children: [
                        //             Expanded(
                        //               child: TextFormField(
                        //                 controller: _healthPrompt,
                        //                 style: TextStyle(
                        //                   color: Theme.of(context).colorScheme.onSurface,
                        //                 ),
                        //                 decoration: InputDecoration(
                        //                   isCollapsed: true,
                        //                   hintText: AppLocalizations.of(context)!.howAreYouFeeling,
                        //                   hintStyle: TextStyle(
                        //                     color: Theme.of(context).colorScheme.tertiary,
                        //                   ),
                        //                   border: InputBorder.none,
                        //                 ),
                        //                 validator: (value) {
                        //                   if (value == null || value.trim().isEmpty) {
                        //                     return "Required";
                        //                   }
                        //                   return null;
                        //                 },
                        //                 onFieldSubmitted: (_) => _sendMessage(),
                        //               ),
                        //             ),
                        //             const SizedBox(width: 8),
                        //             IconButton(
                        //               onPressed: _sendMessage,
                        //               icon: const Icon(
                        //                 Icons.send_rounded,
                        //                 size: 22,
                        //               ),
                        //               color: Theme.of(context).colorScheme.primary,
                        //             ),
                        //           ],
                        //         ),
                        //       ),
                        //       VerticalSpacing(8.0),
                        //     ],
                        //   ),
                        // ),
                        VerticalSpacing(16.0),
                        Text(
                          style: Theme.of(context).textTheme.labelSmall,
                            AppLocalizations.of(context)!.myTeams,
                        ),
                        VerticalSpacing(24.0),
                      ]),
                    ),
                  ]),
                  Positioned(
                    bottom: -1.0,
                    child: SizedBox(
                      width: screenWidth,
                      height: 24.0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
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
                        child: const SizedBox(),
                      ),
                    ),
                  ),
                ]),
              ),
            ],
          ),
                ),
              ),
        ));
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
