import 'package:flutter/material.dart';
import 'package:nortegol_app/views/components/primary_button.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/services/club_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ClubFormView extends StatefulWidget {
  final Map<String, dynamic>? clubData;
  const ClubFormView({super.key, this.clubData});

  @override
  State<ClubFormView> createState() => _ClubFormViewState();
}

class _ClubFormViewState extends State<ClubFormView> {
  final _formKey   = GlobalKey<FormState>();
  final _service   = ClubService();
  bool  _isLoading = false;

  late final TextEditingController _nombreCtrl;

  bool get isEditing => widget.clubData != null;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(
      text: widget.clubData?['nombre_club'] ?? '',
    );
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleGuardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      if (isEditing) {
        await _service.actualizarClub(
          idClub:     widget.clubData!['pk_id_club'] as int,
          nombreClub: _nombreCtrl.text,
        );
      } else {
        await _service.crearClub(nombreClub: _nombreCtrl.text);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(isEditing ? AppLocalizations.of(context)!.clubUpdated : AppLocalizations.of(context)!.clubCreated),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ));
      Navigator.of(context).pop(true);

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${AppLocalizations.of(context)!.error}: ${e.toString()}'),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ));
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          isEditing ? AppLocalizations.of(context)!.editClub : AppLocalizations.of(context)!.newClub,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing
                      ? AppLocalizations.of(context)!.modifyClubData
                      : AppLocalizations.of(context)!.registerNewClub,
                  style: TextStyle(
                    fontSize: 15,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                VerticalSpacing(24),
                Text(
                  '${AppLocalizations.of(context)!.clubName} *',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
                VerticalSpacing(6),
                TextFormField(
                  controller:      _nombreCtrl,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _handleGuardar(),
                  decoration: const InputDecoration(
                    hintText: 'Ej. Atlético Norte F.C.',
                    hintStyle: TextStyle(color: Color(0xFFAAAAAA), fontSize: 14),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return AppLocalizations.of(context)!.clubNameMandatory;
                    }
                    if (v.trim().length < 3) {
                      return AppLocalizations.of(context)!.clubNameAtLeast;
                    }
                    return null;
                  },
                ),

                const Spacer(),

                // Botón de guardar
                PrimaryButton(
                  buttonText: isEditing
                      ? AppLocalizations.of(context)!.saveChanges
                      : AppLocalizations.of(context)!.createClub,
                  onButtonPressed: _handleGuardar,
                  isButtonEnabled: !_isLoading,
                  hasPadding: false,
                  isLoading: _isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}