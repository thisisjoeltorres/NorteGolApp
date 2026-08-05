import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nortegol_app/views/dashboard_view.dart';
import 'package:nortegol_app/views/login_view.dart';
import 'package:nortegol_app/views/onboarding_view.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/custom-page-router.dart';
import 'package:nortegol_app/views/utils/services/auth_service.dart';
import 'package:nortegol_app/views/utils/shared_prefs.dart';
import 'package:showcaseview/showcaseview.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    _decidirRuta();
  }

  Future<void> _decidirRuta() async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    // ¿Ya vio el onboarding?
    final yaVioOnboarding =
        SharedPrefs().prefs.getBool('onboardingCompleted') ?? false;

    if (!yaVioOnboarding) {
      Navigator.of(context).pushReplacement(
        CustomPageRoute(const OnboardingView()),
      );
      return;
    }

    // ¿Hay sesión válida?
    final sesion = await AuthService().sesionGuardada();
    if (!mounted) return;

    if (sesion != null) {
      Navigator.of(context).pushReplacement(
        CustomPageRoute(
          ShowCaseWidget(
            builder: (context) => DashboardView(sesion: sesion),
          ),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        CustomPageRoute(const LoginView()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/images/brand/nortegol-logo.svg',
              height: 56,
            ),
            VerticalSpacing(32),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}