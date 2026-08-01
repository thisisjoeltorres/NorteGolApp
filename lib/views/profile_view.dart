import 'package:flutter/material.dart';
import 'package:nortegol_app/views/about_view.dart';
import 'package:nortegol_app/views/login_view.dart';
import 'package:nortegol_app/views/utils/custom-page-router.dart';
import 'package:nortegol_app/views/utils/services/auth_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ProfileView extends StatefulWidget {
  final UsuarioSesion sesion;
  const ProfileView({super.key, required this.sesion});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {

  String get _labelRol {
    return switch (widget.sesion.rol) {
      RolUsuario.entrenador => AppLocalizations.of(context)!.trainer,
      RolUsuario.arbitro    => AppLocalizations.of(context)!.referee,
      RolUsuario.jugador    => AppLocalizations.of(context)!.player,
    };
  }

  IconData get _iconRol {
    return switch (widget.sesion.rol) {
      RolUsuario.entrenador => Icons.sports_rounded,
      RolUsuario.arbitro    => Icons.sports_soccer_rounded,
      RolUsuario.jugador    => Icons.snowshoeing_rounded,
    };
  }

  Future<void> _handleLogout() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(AppLocalizations.of(context)!.logOut),
        content: Text(
          AppLocalizations.of(context)!.youSureLogOut,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(AppLocalizations.of(context)!.cancel, style: TextStyle(color: Theme.of(context).colorScheme.onSurface),),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              AppLocalizations.of(context)!.logOut,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    await AuthService().logout();

    if (!mounted) return;

    // Volver al login limpiando toda la pila de navegación
    Navigator.of(context).pushAndRemoveUntil(
      CustomPageRoute(const LoginView()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppLocalizations.of(context)!.myProfile,
          style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 24),

              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor:
                      Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      child: Icon(
                        Icons.person_rounded,
                        size: 44,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.sesion.nombreCompleto,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    // Chip de rol
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_iconRol,
                              size: 14,
                              color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 5),
                          Text(
                            _labelRol,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(
                      icon:  Icons.badge_rounded,
                      label: AppLocalizations.of(context)!.document,
                      value: widget.sesion.numeroDocumento,
                    ),
                    const SizedBox(height: 16),
                    _InfoRow(
                      icon:  Icons.email_rounded,
                      label: AppLocalizations.of(context)!.email,
                      value: widget.sesion.email,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              _MenuButton(
                icon:    Icons.info_outline_rounded,
                label:   '${AppLocalizations.of(context)!.about} NorteGol',
                onTap: () => Navigator.of(context).push(
                  CustomPageRoute(const AboutView()),
                ),
              ),

              const SizedBox(height: 10),

              _MenuButton(
                icon:      Icons.logout_rounded,
                label:     AppLocalizations.of(context)!.logOut,
                isDestructive: true,
                onTap:     _handleLogout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18,
            color: Theme.of(context).colorScheme.onSurface),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurface
                      .withOpacity(0.5),
                )),
            Text(value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                )),
          ],
        ),
      ],
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _MenuButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.onSurface;

    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
              const Spacer(),
              Icon(Icons.chevron_right_rounded,
                  size: 20,
                  color: color.withOpacity(0.4)),
            ],
          ),
        ),
      ),
    );
  }
}