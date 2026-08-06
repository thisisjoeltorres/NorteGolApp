import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:nortegol_app/views/components/primary_button.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:path_provider/path_provider.dart';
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
  final GlobalKey _captureKey = GlobalKey();
  bool _capturando = false;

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
    setState(() => _capturando = true);

    try {
      // Esperar un frame para que el estado se pinte
      await Future.delayed(const Duration(milliseconds: 100));

      final boundary = _captureKey.currentContext?.findRenderObject()
      as RenderRepaintBoundary?;

      if (boundary == null) {
        _snack(AppLocalizations.of(context)!.errorScreenshot);
        return;
      }

      // Capturar con resolución x3 para que se vea nítido al compartir
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData =
      await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        _snack(AppLocalizations.of(context)!.errorImage);
        return;
      }

      final bytes = byteData.buffer.asUint8List();

      // Guardar en directorio temporal
      final dir     = await getTemporaryDirectory();
      final archivo = File('${dir.path}/credenciales_$_documento.png');
      await archivo.writeAsBytes(bytes);

      if (!mounted) return;

      // Abrir share sheet con la imagen
      await Share.shareXFiles(
        [XFile(archivo.path, mimeType: 'image/png')],
        subject: 'Credenciales NorteGol | ${widget.nombreJugador}',
      );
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
                      RepaintBoundary(
                        key: _captureKey,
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
class _CredencialRow extends StatefulWidget {
  final String label;
  final String valor;
  final String hint;
  final bool   esPassword;

  const _CredencialRow({
    required this.label,
    required this.valor,
    required this.hint,
    this.esPassword = false,
  });

  @override
  State<_CredencialRow> createState() => _CredencialRowState();
}

class _CredencialRowState extends State<_CredencialRow> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final mostrar = !widget.esPassword || _visible;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.label.isNotEmpty)
                Text(widget.label,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.45))),
              VerticalSpacing(4.0),
              Text(
                mostrar ? widget.valor : '••••••••••',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: mostrar ? 1.2 : 2,
                  fontFamily: 'monospace',
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              if (widget.hint.isNotEmpty)
                Text(widget.hint,
                    style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.35))),
            ],
          ),
        ),
        if (widget.esPassword)
          GestureDetector(
            onTap: () => setState(() => _visible = !_visible),
            child: Icon(
              _visible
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