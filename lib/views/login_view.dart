import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nortegol_app/views/components/primary_button.dart';
import 'package:nortegol_app/views/dashboard_view.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/custom-page-router.dart';
import 'package:nortegol_app/views/utils/services/auth_service.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
    _documentController.addListener(() => setState(() {}));
    _passwordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _documentController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ── Validadores ────────────────────────────────────────────
  String? _validateDocument(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El documento de identidad es requerido';
    }
    if (value.trim().length < 6) {
      return 'Ingresa un documento válido';
    }
    if (!RegExp(r'^\d+$').hasMatch(value.trim())) {
      return 'El documento solo debe contener números';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'La contraseña es requerida';
    }
    if (value.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }
    return null;
  }

  // ── Login ──────────────────────────────────────────────────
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
      _mostrarError('Ocurrió un error inesperado. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Redirección por rol ────────────────────────────────────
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

  // ── Errores ────────────────────────────────────────────────
  String _mensajeDeError(String raw) {
    if (raw.contains('No existe un usuario')) {
      return 'No encontramos un usuario con ese documento.';
    }
    if (raw.contains('Invalid login credentials')) {
      return 'Contraseña incorrecta. Intenta de nuevo.';
    }
    if (raw.contains('Email not confirmed')) {
      return 'El correo aún no ha sido confirmado.';
    }
    return 'Error al iniciar sesión. Verifica tus datos.';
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

  // ── UI ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 24.0),
          child: Center(
            child: Form(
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
                        const Text(
                          'Inicia sesión para acceder a tus estadísticas y partidos recientes.',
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
                      const Text(
                        'Documento de identidad',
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
                      const Text(
                        'Contraseña',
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
                            ),
                            onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  VerticalSpacing(32.0),

                  // Botón
                  PrimaryButton(
                    hasPadding:      false,
                    buttonText:      'Iniciar sesión',
                    isLoading:       _isLoading,
                    onButtonPressed: _handleLogin,
                    isButtonEnabled: !_isLoading &&
                        _documentController.text.isNotEmpty &&
                        _passwordController.text.isNotEmpty,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}