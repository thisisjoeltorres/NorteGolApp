import 'package:flutter/material.dart';
import 'package:nortegol_app/views/components/primary_button.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/services/team_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class TeamFormView extends StatefulWidget {
  final Map<String, dynamic>? teamData;
  const TeamFormView({super.key, this.teamData});

  @override
  State<TeamFormView> createState() => _TeamFormViewState();
}

class _TeamFormViewState extends State<TeamFormView> {
  final _formKey  = GlobalKey<FormState>();
  final _service  = TeamService();
  bool _isLoading = false;
  bool _loadingClubes = true;

  late final TextEditingController _nombreCtrl;

  // Club seleccionado en el dropdown
  int?    _idClubSeleccionado;
  List<Map<String, dynamic>> _clubes = [];

  bool get isEditing => widget.teamData != null;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(
      text: widget.teamData?['nombre_equipo'] ?? '',
    );
    _idClubSeleccionado = widget.teamData?['fk_id_club'] as int?;
    _cargarClubes();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarClubes() async {
    try {
      final data = await _service.listarClubes();
      setState(() {
        _clubes = data;
        _loadingClubes = false;
      });
    } catch (_) {
      setState(() => _loadingClubes = false);
    }
  }

  Future<void> _handleGuardar() async {
    if (!_formKey.currentState!.validate()) return;

    if (_idClubSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(AppLocalizations.of(context)!.mustChooseClub),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ));
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (isEditing) {
        await _service.actualizarEquipo(
          idEquipo:     widget.teamData!['pk_id_equipo'] as int,
          nombreEquipo: _nombreCtrl.text,
          idClub:       _idClubSeleccionado!,
        );
      } else {
        await _service.crearEquipo(
          nombreEquipo: _nombreCtrl.text,
          idClub:       _idClubSeleccionado!,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(isEditing ? AppLocalizations.of(context)!.teamUpdated : AppLocalizations.of(context)!.teamCreated),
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
          isEditing ? AppLocalizations.of(context)!.editTeam : AppLocalizations.of(context)!.newTeam,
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
                      ? AppLocalizations.of(context)!.modifyTeamData
                      : AppLocalizations.of(context)!.registerNewTeam,
                  style: TextStyle(
                    fontSize: 15,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                VerticalSpacing(24),
                Text('${AppLocalizations.of(context)!.teamName} *',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                VerticalSpacing(6),
                TextFormField(
                  controller: _nombreCtrl,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Ej. SUB 14-A',
                    hintStyle: TextStyle(color: Color(0xFFAAAAAA), fontSize: 14),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return AppLocalizations.of(context)!.nameIsMandatory;
                    if (v.trim().length < 2) return AppLocalizations.of(context)!.nameTooShort;
                    return null;
                  },
                ),
                VerticalSpacing(20),
                Text('${AppLocalizations.of(context)!.relatedClub} *',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                VerticalSpacing(6),

                _loadingClubes
                    ? const SizedBox(
                  height: 52,
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
                    : _clubes.isEmpty
                    ? Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded,
                          color: Theme.of(context).colorScheme.error),
                      const HorizontalSpacing(8),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.noClubsRegisterOne,
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                )
                    : DropdownButtonFormField<int>(
                  value: _idClubSeleccionado,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.selectAClub,
                    hintStyle: TextStyle(
                        color: Color(0xFFAAAAAA), fontSize: 14),
                  ),
                  items: _clubes.map((club) {
                    return DropdownMenuItem<int>(
                      value: club['pk_id_club'] as int,
                      child: Text(club['nombre_club'] as String),
                    );
                  }).toList(),
                  onChanged: (v) =>
                      setState(() => _idClubSeleccionado = v),
                ),

                const Spacer(),

                // Botón de guardar
                PrimaryButton(
                  buttonText: isEditing
                      ? AppLocalizations.of(context)!.saveChanges
                      : AppLocalizations.of(context)!.createTeam,
                  onButtonPressed: _handleGuardar, // Pasamos la función directamente
                  isButtonEnabled: !(_isLoading || _loadingClubes || _clubes.isEmpty), // Invertimos la lógica para habilitar/deshabilitar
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