import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';
import 'package:image/image.dart' as img;
import 'package:nortegol_app/views/components/primary_button.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class PlayerCredentialsView extends StatefulWidget {
  final String nombreJugador;
  final String email;
  final String password;

  const PlayerCredentialsView({
    super.key,
    required this.nombreJugador,
    required this.email,
    required this.password,
  });

  @override
  State<PlayerCredentialsView> createState() => _PlayerCredentialsViewState();
}

class _PlayerCredentialsViewState extends State<PlayerCredentialsView> {
  // Key del widget que queremos capturar como imagen
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _capturando = false;
  bool _passwordVisible = false;

  String get _documento => widget.email.split('@').first;

  String get _textoCredenciales =>
      '${AppLocalizations.of(context)!.credentials} NorteGol\n\n'
          '${AppLocalizations.of(context)!.player}: ${widget.nombreJugador}\n'
          '${AppLocalizations.of(context)!.user} (${AppLocalizations.of(context)!.document.toLowerCase()}): $_documento\n'
          '${AppLocalizations.of(context)!.password}: ${widget.password}\n\n'
          '${AppLocalizations.of(context)!.downloadApp}\n'
          '⚠️ ${AppLocalizations.of(context)!.saveSafely}';

  // Copiar texto
  Future<void> _copiar() async {
    await Clipboard.setData(ClipboardData(text: _textoCredenciales));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(AppLocalizations.of(context)!.credentialsCopied),
      behavior: SnackBarBehavior.floating,
    ));
  }

  // Compartir texto
  Future<void> _compartir() async {
    await Share.share(_textoCredenciales, subject: 'Credenciales NorteGol');
  }

  // Capturar la tarjeta como PNG y compartir
  Future<void> _guardarComoImagen() async {
    setState(() {
      _capturando = true;
      _passwordVisible = true; // Forzamos visibilidad de la contraseña
    });

    try {
      // Esperar un momento para que el estado se pinte con la contraseña visible
      await Future.delayed(const Duration(milliseconds: 300));

      final bytes = await _screenshotController.capture(pixelRatio: 3.0);
      if (bytes == null) { _snack('Error al generar la imagen.'); return; }

      // Procesamos la imagen con el paquete 'image' para asegurar que mantenga
      // la orientación correcta y no sufra inversiones raras de búfer.
      final decodedImage = img.decodeImage(bytes);

      if (decodedImage == null) {
        _snack(AppLocalizations.of(context)!.errorImage);
        return;
      }

      // Codificamos de nuevo a PNG limpio
      final fixedBytes = Uint8List.fromList(img.encodePng(decodedImage));

      // Guardar en un archivo temporal
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/credenciales_$_documento.png';
      final file = File(filePath);
      await file.writeAsBytes(fixedBytes);

      // Usar GallerySaverPlus para almacenar la imagen limpia en el dispositivo
      final bool? success = await GallerySaver.saveImage(
        file.path,
        albumName: "NorteGol",
      );

      if (!mounted) return;

      if (success == true) {
        _snack('Imagen guardada en la galería exitosamente');
      } else {
        _snack('Error al guardar la imagen en la galería');
      }
    } catch (e) {
      if (!mounted) return;
      _snack('${AppLocalizations.of(context)!.errorCapture}: $e');
    } finally {
      if (mounted) setState(() => _capturando = false);
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
    ));
  }

  // Confirmar salida
  Future<void> _confirmarContinuar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppLocalizations.of(context)!.questionCredentials),
        content: Text(
          AppLocalizations.of(context)!.onceYouLeave,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              AppLocalizations.of(context)!.goBack,
              style: TextStyle(
                fontWeight: FontWeight.w400,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              AppLocalizations.of(context)!.yesContinue,
              style: TextStyle(
                color: Theme.of(ctx).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmar == true && mounted) {
      // pushReplacement ya limpió el formulario de la pila,
      // así que un solo pop basta para volver a PlayersView con true.
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: Text(AppLocalizations.of(context)!.playerCreated,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      VerticalSpacing(16.0),

                      // Encabezado de éxito
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: const Color(0xFF287D00).withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.check_circle_rounded,
                                  color: Color(0xFF287D00), size: 40),
                            ),
                            VerticalSpacing(12.0),
                            Text(widget.nombreJugador,
                                style: const TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.w700),
                                textAlign: TextAlign.center),
                            VerticalSpacing(4.0),
                            Text(
                              AppLocalizations.of(context)!.registeredSuccessfully,
                              style: TextStyle(
                                fontSize: 14,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.5),
                              ),
                            ),
                          ],
                        ),
                      ),

                      VerticalSpacing(24.0),

                      // Tarjeta capturable
                      Screenshot(
                        controller: _screenshotController,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outline
                                  .withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Logo + título de la tarjeta
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(Icons.sports_soccer_rounded,
                                        size: 16,
                                        color:
                                        Theme.of(context).colorScheme.onSurface),
                                  ),
                                  HorizontalSpacing(8.0),
                                  Text('NorteGol',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                        color: Theme.of(context).colorScheme.onSurface,
                                      )),
                                ],
                              ),
                              VerticalSpacing(16.0),

                              // Credenciales
                              _CredencialRow(
                                label: AppLocalizations.of(context)!.player,
                                valor: widget.nombreJugador,
                                hint: '',
                              ),
                              VerticalSpacing(14.0),
                              _CredencialRow(
                                label: AppLocalizations.of(context)!.user,
                                valor: _documento,
                                hint: '(${AppLocalizations.of(context)!.documentNumber})',
                              ),
                              VerticalSpacing(14.0),
                              _CredencialRow(
                                label: AppLocalizations.of(context)!.password,
                                valor: widget.password,
                                hint: '(${AppLocalizations.of(context)!.generatedAutomatically})',
                                esPassword: true,
                                isVisible: _passwordVisible,
                                onToggle: () => setState(() => _passwordVisible = !_passwordVisible),
                              ),

                              VerticalSpacing(16.0),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.warning_amber_rounded,
                                        color: Colors.amber, size: 14),
                                    HorizontalSpacing(6),
                                    Expanded(
                                      child: Text(
                                        AppLocalizations.of(context)!.saveThisPassword,
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      VerticalSpacing(24.0),

                      // Botones de acción
                      Row(
                        children: [
                          Expanded(
                            child: _AccionBtn(
                              icon: Icons.copy_rounded,
                              label: AppLocalizations.of(context)!.copy,
                              onTap: _copiar,
                            ),
                          ),
                          HorizontalSpacing(10.0),
                          Expanded(
                            child: _AccionBtn(
                              icon: Icons.share_rounded,
                              label: AppLocalizations.of(context)!.share,
                              onTap: _compartir,
                            ),
                          ),
                          HorizontalSpacing(10.0),
                          Expanded(
                            child: _AccionBtn(
                              icon: _capturando
                                  ? Icons.hourglass_top_rounded
                                  : Icons.image_rounded,
                              label: AppLocalizations.of(context)!.save,
                              onTap: _capturando ? () {} : _guardarComoImagen,
                              loading: _capturando,
                            ),
                          ),
                        ],
                      ),

                      const Spacer(),
                      VerticalSpacing(16.0),

                      PrimaryButton(
                        buttonText: AppLocalizations.of(context)!.continueNext,
                        onButtonPressed: _confirmarContinuar,
                        isButtonEnabled: true,
                        hasPadding: false,
                      ),

                      VerticalSpacing(16.0),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// Fila de credencial con toggle de visualizar
class _CredencialRow extends StatelessWidget {
  final String label;
  final String valor;
  final String hint;
  final bool   esPassword;
  final bool   isVisible;
  final VoidCallback? onToggle;

  const _CredencialRow({
    required this.label,
    required this.valor,
    required this.hint,
    this.esPassword = false,
    this.isVisible = true,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final mostrar = !esPassword || isVisible;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (label.isNotEmpty)
                Text(label,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.45))),
              VerticalSpacing(4.0),
              Text(
                mostrar ? valor : '••••••••••',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: mostrar ? 1.2 : 2,
                  fontFamily: 'monospace',
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              if (hint.isNotEmpty)
                Text(hint,
                    style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.35))),
            ],
          ),
        ),
        if (esPassword)
          GestureDetector(
            onTap: onToggle,
            child: Icon(
              isVisible
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 20,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
      ],
    );
  }
}

// Botón de acción compacto
class _AccionBtn extends StatelessWidget {
  final IconData     icon;
  final String       label;
  final VoidCallback onTap;
  final bool         loading;

  const _AccionBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              loading
                  ? SizedBox(
                  width: 22, height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Theme.of(context).colorScheme.onSurface,
                  ))
                  : Icon(icon,
                  size: 22,
                  color: Theme.of(context).colorScheme.onSurface),
              VerticalSpacing(4.0),
              Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.onSurface)),
            ],
          ),
        ),
      ),
    );
  }
}