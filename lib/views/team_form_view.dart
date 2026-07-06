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
        content: const Text('Debes seleccionar un club.'),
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
        content: Text(isEditing ? 'Equipo actualizado.' : 'Equipo creado correctamente.'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ));
      Navigator.of(context).pop(true);

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: ${e.toString()}'),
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
          isEditing ? 'Editar equipo' : 'Nuevo equipo',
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
                      ? 'Modifica los datos del equipo.'
                      : 'Registra un nuevo equipo en la plataforma.',
                  style: TextStyle(
                    fontSize: 15,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                VerticalSpacing(24),
                const Text('Nombre del equipo *',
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
                    if (v == null || v.trim().isEmpty) return 'El nombre es obligatorio';
                    if (v.trim().length < 2) return 'Nombre demasiado corto';
                    return null;
                  },
                ),
                VerticalSpacing(20),
                const Text('Club asociado *',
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
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'No hay clubes registrados. Crea un club primero.',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                )
                    : DropdownButtonFormField<int>(
                  value: _idClubSeleccionado,
                  decoration: const InputDecoration(
                    hintText: 'Selecciona un club',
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