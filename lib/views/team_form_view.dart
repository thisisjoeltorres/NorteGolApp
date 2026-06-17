import 'package:flutter/material.dart';
import 'package:nortegol_app/views/styles/spaces.dart';

class TeamFormView extends StatefulWidget {
  final Map<String, String>? teamData; // Si viene con datos, es Modo Edición

  const TeamFormView({super.key, this.teamData});

  @override
  State<TeamFormView> createState() => _TeamFormViewState();
}

class _TeamFormViewState extends State<TeamFormView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _clubController;
  late TextEditingController _maxPlayersController;
  late TextEditingController _leagueController;

  bool get isEditing => widget.teamData != null;

  @override
  void initState() {
    super.initState();
    // Inicializamos controladores con datos existentes si estamos editando
    _nameController = TextEditingController(text: widget.teamData?['teamName'] ?? '');
    _clubController = TextEditingController(text: widget.teamData?['club'] ?? '');
    _maxPlayersController = TextEditingController(text: widget.teamData?['maxPlayers'] ?? '');
    _leagueController = TextEditingController(text: widget.teamData?['league'] ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _clubController.dispose();
    _maxPlayersController.dispose();
    _leagueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Equipo' : 'Nuevo Equipo', style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w500),),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing ? 'Modifica los datos del equipo' : 'Registra un nuevo equipo en la plataforma',
                  style: TextStyle(fontSize: 16.0, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
                ),
                VerticalSpacing(24.0),

                // Campo: Nombre del equipo
                Text(
                  'Nombre del Equipo',
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                VerticalSpacing(8.0),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    hintText: 'Ej. SUB 14-A.',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                  ),
                  validator: (value) => (value == null || value.isEmpty) ? 'El nombre es obligatorio' : null,
                ),
                VerticalSpacing(8.0),
                // Campo: Club asociado
                Text(
                  'Club asociado',
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                VerticalSpacing(8.0),
                TextFormField(
                  controller: _clubController,
                  decoration: InputDecoration(
                    hintText: 'Ej. Atletico Sur F.C.',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                  ),
                  validator: (value) => (value == null || value.isEmpty) ? 'La ciudad es obligatoria' : null,
                ),
                VerticalSpacing(8.0),
                // Campo: Maximo jugadores
                Text(
                  'Máximo jugadores',
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                VerticalSpacing(8.0),
                TextFormField(
                  controller: _maxPlayersController,
                  decoration: InputDecoration(
                    hintText: 'Ej. 25',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                  ),
                  validator: (value) => (value == null || value.isEmpty) ? 'La ciudad es obligatoria' : null,
                ),
                VerticalSpacing(8.0),
                // Campo: Liga asociada
                Text(
                  'Liga asociada',
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                VerticalSpacing(8.0),
                TextFormField(
                  controller: _leagueController,
                  decoration: InputDecoration(
                    hintText: 'Ej. Liga Bucaramanga de los Andes',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                  ),
                  validator: (value) => (value == null || value.isEmpty) ? 'La ciudad es obligatoria' : null,
                ),

                const Spacer(), // Empuja el botón al final de la pantalla

                // Botón de Guardar
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        // TODO: Conectar aquí la persistencia de datos (BD / API)
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(isEditing ? '¡Club actualizado con éxito!' : '¡Club creado con éxito!')),
                        );
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                    ),
                    child: Text(
                      isEditing ? 'Guardar Cambios' : 'Crear Club',
                      style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}