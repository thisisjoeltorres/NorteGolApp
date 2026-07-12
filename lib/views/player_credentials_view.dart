import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nortegol_app/views/components/primary_button.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class PlayerCredentialsView extends StatelessWidget {
  final String nombreJugador;
  final String email;
  final String password;

  const PlayerCredentialsView({
    super.key,
    required this.nombreJugador,
    required this.email,
    required this.password,
  });

  // Texto de credenciales formateado para compartir
  String get _textoCredenciales =>
      '🟢 Credenciales NorteGol\n\n'
          'Jugador: $nombreJugador\n'
          'Usuario (documento): ${email.split('@').first}\n'
          'Contraseña: $password\n\n'
          'Descarga la app NorteGol e inicia sesión con estos datos.\n'
          '⚠️ Guarda esta contraseña en un lugar seguro.';

  Future<void> _copiar(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: _textoCredenciales));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Credenciales copiadas al portapapeles.'),
      behavior: SnackBarBehavior.floating,
    ));
  }

  Future<void> _compartir() async {
    await Share.share(_textoCredenciales, subject: 'Credenciales NorteGol');
  }

  Future<void> _descargarTxt(BuildContext context) async {
    try {
      final dir      = await getApplicationDocumentsDirectory();
      final archivo  = File(
          '${dir.path}/credenciales_${email.split('@').first}.txt');
      await archivo.writeAsString(_textoCredenciales);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Guardado en ${archivo.path}'),
        behavior: SnackBarBehavior.floating,
      ));

      // Compartir el archivo para que el entrenador lo envíe por WhatsApp, etc.
      await Share.shareXFiles(
        [XFile(archivo.path)],
        subject: 'Credenciales NorteGol — $nombreJugador',
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error al guardar: $e'),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Future<void> _confirmarContinuar(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('¿Ya guardaste las credenciales?'),
        content: const Text(
          'Una vez que salgas de esta pantalla no podrás volver a ver '
              'la contraseña generada.\n\n'
              '¿Seguro que quieres continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
                'Volver',
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Sí, continuar',
              style: TextStyle(
                color: Theme.of(ctx).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmar == true && context.mounted) {
      // Pop dos veces: cierra esta vista Y el formulario de creación
      Navigator.of(context)
        ..pop(true)   // PlayerCredentialsView -> devuelve true al formulario
        ..pop(true);  // PlayerFormView -> devuelve true a PlayersView para refrescar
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
        automaticallyImplyLeading: false, // no hay "volver" aquí a propósito
        title: const Text(
          'Jugador creado',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 16),

              // Encabezado de éxito
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 72, height: 72,
                      decoration: BoxDecoration(
                        color: const Color(0xFF287D00).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF287D00),
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      nombreJugador,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w700),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'fue registrado exitosamente.',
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

              const SizedBox(height: 32),

              // Tarjeta de credenciales
              const Text(
                'Credenciales de acceso',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Compártelas con el jugador. No se mostrarán de nuevo.',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.5),
                ),
              ),
              const SizedBox(height: 12),

              Container(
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
                    _CredencialRow(
                      label: 'Usuario',
                      valor: email.split('@').first, // el documento
                      hint:  '(número de documento)',
                    ),
                    const SizedBox(height: 20),
                    _CredencialRow(
                      label: 'Contraseña',
                      valor: password,
                      hint:  '(generada automáticamente)',
                      esPassword: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Aviso de seguridad
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.withOpacity(0.4)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        color: Colors.amber, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Una vez salgas de esta pantalla, la contraseña '
                            'no podrá recuperarse. Guárdala o compártela ahora.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Botones de acción
              Row(
                children: [
                  // Copiar
                  Expanded(
                    child: _AccionBtn(
                      icon:  Icons.copy_rounded,
                      label: 'Copiar',
                      onTap: () => _copiar(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Compartir
                  Expanded(
                    child: _AccionBtn(
                      icon:  Icons.share_rounded,
                      label: 'Compartir',
                      onTap: _compartir,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Descargar/guardar
                  Expanded(
                    child: _AccionBtn(
                      icon:  Icons.download_rounded,
                      label: 'Guardar',
                      onTap: () => _descargarTxt(context),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // Botón de continuar
              PrimaryButton(
                buttonText: 'Continuar',
                onButtonPressed: () => _confirmarContinuar(context),
                hasPadding: false,
                isButtonEnabled: true,
              ),
              VerticalSpacing(16.0),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget: fila de credencial con opción de revelar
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
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.45),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                mostrar ? widget.valor : '••••••••••',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: mostrar ? 1.5 : 2,
                  fontFamily: 'monospace',
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              Text(
                widget.hint,
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.35),
                ),
              ),
            ],
          ),
        ),
        if (widget.esPassword)
          IconButton(
            icon: Icon(
              _visible
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 20,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: () => setState(() => _visible = !_visible),
          ),
      ],
    );
  }
}

// Widget: botón de acción compacto
class _AccionBtn extends StatelessWidget {
  final IconData icon;
  final String   label;
  final VoidCallback onTap;

  const _AccionBtn({
    required this.icon,
    required this.label,
    required this.onTap,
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
              Icon(icon,
                  size: 22,
                  color: Theme.of(context).colorScheme.onSurface),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}