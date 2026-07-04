import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:nortegol_app/views/components/onboarding_card.dart';
import 'package:nortegol_app/views/login_view.dart';
import 'package:nortegol_app/views/utils/custom-page-router.dart';
import 'package:nortegol_app/views/utils/shared_prefs.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  int currentView = 0;

  Future<void> _completarOnboarding() async {
    await SharedPrefs().prefs.setBool('onboardingCompleted', true); // Marcar como completado para que nunca vuelva a aparecer
    await SharedPrefs().reload();

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      CustomPageRoute(const LoginView()),
    );
  }

  void _updateNextView() {
    if (currentView < 3) {
      setState(() => currentView++);
    } else {
      _completarOnboarding();
    }
  }

  void _updatePreviousView() {
    if (currentView > 0) {
      setState(() => currentView--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth  = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final List<String> images = [
      'assets/images/illustrations/get-started-welcome.png',
      'assets/images/illustrations/get-started-talk.png',
      'assets/images/illustrations/get-started-support.png',
      'assets/images/illustrations/get-started-support.png',
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: SizedBox(
            key: UniqueKey(),
            height: screenHeight,
            width:  screenWidth,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 32.0),
                  child: Image(
                    image: AssetImage(images[currentView]),
                    fit:   BoxFit.fitWidth,
                    width: screenWidth,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: AnimatedOpacity(
                    opacity:  currentView > 0 ? 1.0 : 0.4,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      decoration: BoxDecoration(
                        color:        Colors.white54,
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: IconButton(
                        onPressed: currentView > 0 ? _updatePreviousView : null,
                        icon: Icon(
                          Icons.arrow_back,
                          color: Theme.of(context).colorScheme.onSurface,
                          size:  24.0,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0.0,
                  left:   0.0,
                  right:  0.0,
                  child: OnboardingCard(
                    currentIndex: currentView,
                    items: [
                      {
                        'title':    AppLocalizations.of(context)!.onboardTitle1,
                        'subtitle': AppLocalizations.of(context)!.onboardSubtitle1,
                      },
                      {
                        'title':    AppLocalizations.of(context)!.onboardTitle2,
                        'subtitle': AppLocalizations.of(context)!.onboardSubtitle2,
                      },
                      {
                        'title':    AppLocalizations.of(context)!.onboardTitle3,
                        'subtitle': AppLocalizations.of(context)!.onboardSubtitle3,
                      },
                      {
                        'title':    AppLocalizations.of(context)!.onboardTitle4,
                        'subtitle': AppLocalizations.of(context)!.onboardSubtitle4,
                      },
                    ],
                    onNextPressed: _updateNextView,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}