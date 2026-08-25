import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nortegol_app/views/components/primary_button.dart';
import 'package:nortegol_app/views/dashboard_view.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/custom-page-router.dart';
import 'package:nortegol_app/views/utils/services/auth_service.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey              = GlobalKey<FormState>();
  final _documentController   = TextEditingController();
  final _passwordController   = TextEditingController();
  final _authService          = AuthService();

  bool _obscurePassword = true;
  bool _isLoading       = false;

  @override
  void initState() {
    super.initState();
    _documentController.addListener(_actualizarEstadoBoton);
    _passwordController.addListener(_actualizarEstadoBoton);
  }

  void _actualizarEstadoBoton() {
    setState(() {}); // Esto solo refresca el estado para prender/apagar el botón
  }

  @override
  void dispose() {
    _documentController.removeListener(_actualizarEstadoBoton);
    _passwordController.removeListener(_actualizarEstadoBoton);
    _documentController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Validadores
  String? _validateDocument(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppLocalizations.of(context)!.documentRequired;
    }
    if (value.trim().length < 6) {
      return AppLocalizations.of(context)!.enterValidDocument;
    }
    if (!RegExp(r'^\d+$').hasMatch(value.trim())) {
      return AppLocalizations.of(context)!.documentOnlyNumbers;
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.passwordRequired;
    }
    if (value.length < 6) {
      return AppLocalizations.of(context)!.passwordAtLeast;
    }
    return null;
  }

  // Con esta funcion administramos el login.
  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final sesion = await _authService.login(
        documento: _documentController.text,
        password:  _passwordController.text,
      );

      if (!mounted) return;
      _navegarAlDashboard(sesion);

    } on AuthException catch (e) {
      _mostrarError(_mensajeDeError(e.message));
    } catch (e) {
      _mostrarError(AppLocalizations.of(context)!.errorTryAgain);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Redirección por rol
  void _navegarAlDashboard(UsuarioSesion sesion) {
    // El DashboardView recibe el rol y muestra el contenido correcto.
    // Si en el futuro entrenador y jugador tienen vistas completamente
    // distintas, puedes bifurcar aquí con un if(sesion.esStaff).
    Navigator.of(context).pushAndRemoveUntil(
      CustomPageRoute(
        ShowCaseWidget(
          builder: (context) => DashboardView(sesion: sesion),
        ),
      ),
          (Route<dynamic> route) => false,
    );
  }

  // Errores
  String _mensajeDeError(String raw) {
    if (raw.contains('No existe un usuario')) {
      return AppLocalizations.of(context)!.didNotFindUser;
    }
    if (raw.contains('Invalid login credentials')) {
      return AppLocalizations.of(context)!.invalidPassword;
    }
    if (raw.contains('Email not confirmed')) {
      return AppLocalizations.of(context)!.unverifiedEmail;
    }
    return AppLocalizations.of(context)!.logInErrorCheckData;
  }

  void _mostrarError(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom,
            ),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 24.0),
                child: Center(
                  child: Form(
                    autovalidateMode: AutovalidateMode.disabled,
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment:  MainAxisAlignment.center,
                      children: [
                        // Logo + descripción
                        SizedBox(
                          width: screenWidth * 0.72,
                          child: Column(
                            children: [
                              SvgPicture.asset(
                                'assets/images/brand/nortegol-logo.svg',
                                height: 48,
                              ),
                              VerticalSpacing(16.0),
                              Text(
                                AppLocalizations.of(context)!.logInInfo,
                                style: TextStyle(
                                  fontSize: 14.0,
                                  color: Color(0xFF606064),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),

                        VerticalSpacing(32.0),

                        // Campo: Documento
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.identityDocument,
                              style: TextStyle(
                                fontSize: 13.0,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            VerticalSpacing(6.0),
                            TextFormField(
                              controller:       _documentController,
                              keyboardType:     TextInputType.number,
                              textInputAction:  TextInputAction.next,
                              validator:        _validateDocument,
                              enabled:          !_isLoading,
                              decoration: const InputDecoration(
                                hintText: 'Ej: 1234567890',
                                hintStyle: TextStyle(
                                  color:    Color(0xFFAAAAAA),
                                  fontSize: 14.0,
                                ),
                              ),
                            ),
                          ],
                        ),

                        VerticalSpacing(20.0),

                        // Campo: Contraseña
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.password,
                              style: TextStyle(
                                fontSize: 13.0,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            VerticalSpacing(6.0),
                            TextFormField(
                              controller:      _passwordController,
                              obscureText:     _obscurePassword,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _handleLogin(),
                              validator:       _validatePassword,
                              enabled:         !_isLoading,
                              decoration: InputDecoration(
                                hintText: '••••••••',
                                hintStyle: const TextStyle(
                                  color:    Color(0xFFAAAAAA),
                                  fontSize: 14.0,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),

                        VerticalSpacing(32.0),

                        // Botón
                        PrimaryButton(
                          hasPadding:      false,
                          buttonText:      AppLocalizations.of(context)!.logIn,
                          isLoading:       _isLoading,
                          onButtonPressed: _handleLogin,
                          isButtonEnabled: !_isLoading &&
                              _documentController.text.trim().isNotEmpty &&
                              _passwordController.text.isNotEmpty,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}