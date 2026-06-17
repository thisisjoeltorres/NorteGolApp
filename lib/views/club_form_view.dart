import 'package:flutter/material.dart';
import 'package:nortegol_app/views/styles/spaces.dart';

class ClubFormView extends StatefulWidget {
  final Map<String, String>? clubData; // Si viene con datos, es Modo Edición

  const ClubFormView({super.key, this.clubData});

  @override
  State<ClubFormView> createState() => _ClubFormViewState();
}

class _ClubFormViewState extends State<ClubFormView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _cityController;

  bool get isEditing => widget.clubData != null;

  @override
  void initState() {
    super.initState();
    // Inicializamos controladores con datos existentes si estamos editando
    _nameController = TextEditingController(text: widget.clubData?['clubName'] ?? '');
    _cityController = TextEditingController(text: widget.clubData?['city'] ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Club' : 'Nuevo Club', style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w500),),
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
                  isEditing ? 'Modifica los datos del club' : 'Registra un nuevo club en la plataforma',
                  style: TextStyle(fontSize: 16.0, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
                ),
                VerticalSpacing(24.0),

                // Campo: Nombre del Club
                Text(
                  'Nombre del Club',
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
                    hintText: 'Ej. Atlético Norte F.C.',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                  ),
                  validator: (value) => (value == null || value.isEmpty) ? 'El nombre es obligatorio' : null,
                ),
                VerticalSpacing(16.0),

                // Campo: Ciudad
                Text(
                  'Ciudad Sede',
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                VerticalSpacing(8.0),
                TextFormField(
                  controller: _cityController,
                  decoration: InputDecoration(
                    hintText: 'Ej. San José de Cúcuta',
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