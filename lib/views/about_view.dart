import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:nortegol_app/views/styles/spaces.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '${AppLocalizations.of(context)!.about} NorteGol',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<PackageInfo>(
          future: PackageInfo.fromPlatform(),
          builder: (context, snapshot) {
            // Mientras lee el yaml muestra '...', luego construye "1.1.0 (2)"
            final versionDisplay = snapshot.hasData
                ? '${snapshot.data!.version} (${snapshot.data!.buildNumber})'
                : '...';

            return LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          VerticalSpacing(40.0),

                          SvgPicture.asset(
                            'assets/images/brand/nortegol-logo.svg',
                            height: 56,
                          ),

                          VerticalSpacing(16.0),

                          Text(
                            '${AppLocalizations.of(context)!.version} $versionDisplay',
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.5),
                            ),
                          ),

                          VerticalSpacing(40.0),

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
                                _InfoItem(
                                  label: AppLocalizations.of(context)!.app,
                                  value: 'NorteGol',
                                ),
                                const Divider(height: 24),
                                _InfoItem(
                                  label: AppLocalizations.of(context)!.description,
                                  value: AppLocalizations.of(context)!.appDescription,
                                ),
                                const Divider(height: 24),
                                _InfoItem(
                                  label: AppLocalizations.of(context)!.developer,
                                  value: 'Joel Torres',
                                ),
                                const Divider(height: 24),
                                _InfoItem(
                                  label: AppLocalizations.of(context)!.university,
                                  value: 'Universidad de Pamplona\nSede Villa del Rosario',
                                ),
                                const Divider(height: 24),
                                _InfoItem(
                                  label: AppLocalizations.of(context)!.version,
                                  value: versionDisplay,
                                ),
                                const Divider(height: 24),
                                _InfoItem(
                                  label: AppLocalizations.of(context)!.tech,
                                  value: 'Flutter · Supabase · PostgreSQL',
                                ),
                              ],
                            ),
                          ),

                          const Spacer(),
                          VerticalSpacing(24.0),

                          Text(
                            '© 2026 NorteGol. ${AppLocalizations.of(context)!.allRights}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.35),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          VerticalSpacing(16.0),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;

  const _InfoItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.45),
          ),
        ),
        VerticalSpacing(3.0),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}