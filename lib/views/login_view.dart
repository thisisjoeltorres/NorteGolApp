import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nortegol_app/views/components/primary_button.dart';
import 'package:nortegol_app/views/dashboard_view.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/custom-page-router.dart';
import 'package:showcaseview/showcaseview.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _documentController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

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

  Future<void> _handleLogin() async {
    Navigator.of(context).pushAndRemoveUntil(CustomPageRoute(ShowCaseWidget(
      builder: (context) => const DashboardView(),
    )), (Route<dynamic> route) => false);
    // if (!_formKey.currentState!.validate()) return;
    //
    // setState(() => _isLoading = true);
    //
    // try {
    //   // TODO: Conectar con Supabase
    //   // final response = await supabase.auth.signInWithPassword(
    //   //   email: ..., // Buscar usuario por documento
    //   //   password: _passwordController.text,
    //   // );
    //   await Future.delayed(const Duration(seconds: 1)); // Placeholder
    // } catch (e) {
    //   if (mounted) {
    //     ScaffoldMessenger.of(context).showSnackBar(
    //       SnackBar(
    //         content: Text('Error al iniciar sesión: ${e.toString()}'),
    //         backgroundColor: Theme.of(context).colorScheme.error,
    //       ),
    //     );
    //   }
    // } finally {
    //   if (mounted) setState(() => _isLoading = false);
    // }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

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
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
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
                          'Inicia sesión para acceder a tus estadísticas y partidos recientes.',
                          style: const TextStyle(
                            fontSize: 14.0,
                            color: Color(0xFF606064),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  VerticalSpacing(32.0),

                  // Campo: Documento de identidad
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
                        controller: _documentController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        validator: _validateDocument,
                        decoration: InputDecoration(
                          hintText: 'Ej: 1234567890',
                          hintStyle: TextStyle(
                            color: Color(0xFFAAAAAA),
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
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _handleLogin(),
                        validator: _validatePassword,
                        decoration: InputDecoration(
                          hintText: '••••••••',
                          hintStyle: TextStyle(
                            color: Color(0xFFAAAAAA),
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

                  // Botón de inicio de sesión
                  PrimaryButton(
                    hasPadding: false,
                    buttonText: 'Iniciar sesión',
                    isLoading: _isLoading,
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