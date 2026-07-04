import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/services/player_service.dart';

class PlayerFormView extends StatefulWidget {
  /// Si viene con datos es modo edición, si no es modo creación.
  final Map<String, dynamic>? playerData;

  const PlayerFormView({super.key, this.playerData});

  @override
  State<PlayerFormView> createState() => _PlayerFormViewState();
}

class _PlayerFormViewState extends State<PlayerFormView> {
  final _formKey     = GlobalKey<FormState>();
  final _service     = PlayerService();
  bool  _isLoading   = false;
  bool  get isEditing => widget.playerData != null;

  // Controladores — Datos básicos
  late final TextEditingController _documentoCtrl;
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _dorsalCtrl;
  String? _posicionSeleccionada;

  // Controladores — Biométricos
  late final TextEditingController _masaCtrl;
  late final TextEditingController _tallaCtrl;
  late final TextEditingController _edadCtrl;
  late final TextEditingController _fcReposoCtrl;
  late final TextEditingController _presionCtrl;
  late final TextEditingController _saturacionCtrl;
  late final TextEditingController _grasaCtrl;
  late final TextEditingController _cinturaCtrl;
  late final TextEditingController _fuerzaDerCtrl;
  late final TextEditingController _fuerzaIzqCtrl;
  late final TextEditingController _flexCtrl;

  // Controladores — Cicloergómetro / VO2
  late final TextEditingController _vatiosCtrl;
  late final TextEditingController _fcTestCtrl;
  late final TextEditingController _pctFcCtrl;
  late final TextEditingController _vo2Ctrl;
  late final TextEditingController _metCtrl;
  late final TextEditingController _clasificacionCtrl;
  late final TextEditingController _recuperacionFcCtrl;
  late final TextEditingController _pctRecuperacionCtrl;

  final List<String> _posiciones = [
    'portero',
    'defensa',
    'mediocampista',
    'delantero',
  ];

  @override
  void initState() {
    super.initState();
    final d = widget.playerData;
    _documentoCtrl      = TextEditingController(text: d?['numero_documento']   ?? '');
    _nombreCtrl         = TextEditingController(text: d?['nombre']             ?? '');
    _dorsalCtrl         = TextEditingController(text: d?['numero_dorsal']?.toString() ?? '');
    _posicionSeleccionada = d?['posicion'];
    _masaCtrl           = TextEditingController(text: d?['masa_corporal']?.toString()  ?? '');
    _tallaCtrl          = TextEditingController(text: d?['talla']?.toString()           ?? '');
    _edadCtrl           = TextEditingController(text: d?['edad']?.toString()            ?? '');
    _fcReposoCtrl       = TextEditingController(text: d?['fc_reposo']?.toString()       ?? '');
    _presionCtrl        = TextEditingController(text: d?['presion_arterial']            ?? '');
    _saturacionCtrl     = TextEditingController(text: d?['saturacion_oxigeno']?.toString() ?? '');
    _grasaCtrl          = TextEditingController(text: d?['porcentaje_grasa']?.toString()   ?? '');
    _cinturaCtrl        = TextEditingController(text: d?['indice_cintura_cadera']?.toString() ?? '');
    _fuerzaDerCtrl      = TextEditingController(text: d?['fuerza_presil_mano_derecha']?.toString()    ?? '');
    _fuerzaIzqCtrl      = TextEditingController(text: d?['fuerza_presil_mano_izquierda']?.toString()  ?? '');
    _flexCtrl           = TextEditingController(text: d?['flexibilidad']?.toString()    ?? '');
    _vatiosCtrl         = TextEditingController(text: d?['vatios_movidos']?.toString()  ?? '');
    _fcTestCtrl         = TextEditingController(text: d?['fc_durante_test']?.toString() ?? '');
    _pctFcCtrl          = TextEditingController(text: d?['pct_fc_durante_test']?.toString() ?? '');
    _vo2Ctrl            = TextEditingController(text: d?['vo2_maximo']?.toString()      ?? '');
    _metCtrl            = TextEditingController(text: d?['met_esfuerzo']?.toString()    ?? '');
    _clasificacionCtrl  = TextEditingController(text: d?['clasificacion_esfuerzo']      ?? '');
    _recuperacionFcCtrl = TextEditingController(text: d?['recuperacion_post_esfuerzo_fc']?.toString() ?? '');
    _pctRecuperacionCtrl = TextEditingController(text: d?['porcentaje_recuperacion']?.toString() ?? '');
  }

  @override
  void dispose() {
    for (final c in [
      _documentoCtrl, _nombreCtrl, _dorsalCtrl,
      _masaCtrl, _tallaCtrl, _edadCtrl, _fcReposoCtrl,
      _presionCtrl, _saturacionCtrl, _grasaCtrl, _cinturaCtrl,
      _fuerzaDerCtrl, _fuerzaIzqCtrl, _flexCtrl,
      _vatiosCtrl, _fcTestCtrl, _pctFcCtrl, _vo2Ctrl,
      _metCtrl, _clasificacionCtrl, _recuperacionFcCtrl, _pctRecuperacionCtrl,
    ]) { c.dispose(); }
    super.dispose();
  }

  // Guardar
  Future<void> _handleGuardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      if (isEditing) {
        await _service.actualizarMiembro(
          idMiembro: widget.playerData!['pk_id_miembro'] as int,
          campos: _buildCampos(),
        );
      } else {
        await _service.crearJugador(
          numeroDocumento: _documentoCtrl.text.trim(),
          nombre:          _nombreCtrl.text.trim(),
          numeroDorsal:    _parsedInt(_dorsalCtrl.text),
          posicion:        _posicionSeleccionada,
          masaCorporal:    _parsedDouble(_masaCtrl.text),
          talla:           _parsedDouble(_tallaCtrl.text),
          edad:            _parsedInt(_edadCtrl.text),
          fcReposo:        _parsedInt(_fcReposoCtrl.text),
          presionArterial: _presionCtrl.text.trim().isEmpty ? null : _presionCtrl.text.trim(),
          saturacionOxigeno:      _parsedDouble(_saturacionCtrl.text),
          porcentajeGrasa:        _parsedDouble(_grasaCtrl.text),
          indiceCinturaCadera:    _parsedDouble(_cinturaCtrl.text),
          fuerzaPresilDer:        _parsedDouble(_fuerzaDerCtrl.text),
          fuerzaPresilIzq:        _parsedDouble(_fuerzaIzqCtrl.text),
          flexibilidad:           _parsedDouble(_flexCtrl.text),
          vatiosMovidos:          _parsedDouble(_vatiosCtrl.text),
          fcDuranteTest:          _parsedInt(_fcTestCtrl.text),
          pctFcDuranteTest:       _parsedDouble(_pctFcCtrl.text),
          vo2Maximo:              _parsedDouble(_vo2Ctrl.text),
          metEsfuerzo:            _parsedDouble(_metCtrl.text),
          clasificacionEsfuerzo:  _clasificacionCtrl.text.trim().isEmpty ? null : _clasificacionCtrl.text.trim(),
          recuperacionPostEsfuerzoFc: _parsedDouble(_recuperacionFcCtrl.text),
          porcentajeRecuperacion:     _parsedDouble(_pctRecuperacionCtrl.text),
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(isEditing ? 'Jugador actualizado.' : 'Jugador creado correctamente.'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ));
      Navigator.of(context).pop(true); // true = hubo cambios, refrescar lista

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

  Map<String, dynamic> _buildCampos() => {
    'nombre':          _nombreCtrl.text.trim(),
    'posicion':        _posicionSeleccionada,
    if (_dorsalCtrl.text.isNotEmpty) 'numero_dorsal': _parsedInt(_dorsalCtrl.text),
    if (_masaCtrl.text.isNotEmpty)   'masa_corporal': _parsedDouble(_masaCtrl.text),
    if (_tallaCtrl.text.isNotEmpty)  'talla':         _parsedDouble(_tallaCtrl.text),
    if (_edadCtrl.text.isNotEmpty)   'edad':          _parsedInt(_edadCtrl.text),
    if (_fcReposoCtrl.text.isNotEmpty)  'fc_reposo':      _parsedInt(_fcReposoCtrl.text),
    if (_presionCtrl.text.isNotEmpty)   'presion_arterial': _presionCtrl.text.trim(),
    if (_saturacionCtrl.text.isNotEmpty) 'saturacion_oxigeno': _parsedDouble(_saturacionCtrl.text),
    if (_grasaCtrl.text.isNotEmpty)   'porcentaje_grasa':       _parsedDouble(_grasaCtrl.text),
    if (_cinturaCtrl.text.isNotEmpty) 'indice_cintura_cadera':  _parsedDouble(_cinturaCtrl.text),
    if (_fuerzaDerCtrl.text.isNotEmpty) 'fuerza_presil_mano_derecha':   _parsedDouble(_fuerzaDerCtrl.text),
    if (_fuerzaIzqCtrl.text.isNotEmpty) 'fuerza_presil_mano_izquierda': _parsedDouble(_fuerzaIzqCtrl.text),
    if (_flexCtrl.text.isNotEmpty)    'flexibilidad':     _parsedDouble(_flexCtrl.text),
    if (_vatiosCtrl.text.isNotEmpty)  'vatios_movidos':   _parsedDouble(_vatiosCtrl.text),
    if (_fcTestCtrl.text.isNotEmpty)  'fc_durante_test':  _parsedInt(_fcTestCtrl.text),
    if (_pctFcCtrl.text.isNotEmpty)   'pct_fc_durante_test': _parsedDouble(_pctFcCtrl.text),
    if (_vo2Ctrl.text.isNotEmpty)     'vo2_maximo':        _parsedDouble(_vo2Ctrl.text),
    if (_metCtrl.text.isNotEmpty)     'met_esfuerzo':      _parsedDouble(_metCtrl.text),
    if (_clasificacionCtrl.text.isNotEmpty) 'clasificacion_esfuerzo': _clasificacionCtrl.text.trim(),
    if (_recuperacionFcCtrl.text.isNotEmpty) 'recuperacion_post_esfuerzo_fc': _parsedDouble(_recuperacionFcCtrl.text),
    if (_pctRecuperacionCtrl.text.isNotEmpty) 'porcentaje_recuperacion': _parsedDouble(_pctRecuperacionCtrl.text),
  };

  double? _parsedDouble(String v) => v.trim().isEmpty ? null : double.tryParse(v.trim());
  int?    _parsedInt(String v)    => v.trim().isEmpty ? null : int.tryParse(v.trim());

  // UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          isEditing ? 'Editar jugador' : 'Nuevo jugador',
          style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            children: [

              // SECCIÓN: Datos básicos
              _SectionHeader(title: 'Datos básicos'),
              VerticalSpacing(12),

              _Field(
                label: 'Número de documento *',
                hint:  'Ej: 1234567890',
                ctrl:  _documentoCtrl,
                enabled: !isEditing, // no se puede cambiar al editar
                inputType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'El documento es requerido';
                  if (v.trim().length < 6) return 'Documento inválido';
                  return null;
                },
              ),
              VerticalSpacing(12),

              _Field(
                label: 'Nombre completo *',
                hint:  'Ej: Juan David Pérez',
                ctrl:  _nombreCtrl,
                inputType: TextInputType.name,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'El nombre es requerido' : null,
              ),
              VerticalSpacing(12),

              _Field(
                label: 'Número de dorsal',
                hint:  'Ej: 10',
                ctrl:  _dorsalCtrl,
                inputType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              VerticalSpacing(12),

              // Dropdown posición
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Posición',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  VerticalSpacing(6),
                  DropdownButtonFormField<String>(
                    value: _posicionSeleccionada,
                    decoration: InputDecoration(
                      hintText: 'Selecciona una posición',
                      hintStyle: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 14),
                    ),
                    items: _posiciones.map((p) => DropdownMenuItem(
                      value: p,
                      child: Text(_labelPosicion(p)),
                    )).toList(),
                    onChanged: (v) => setState(() => _posicionSeleccionada = v),
                  ),
                ],
              ),

              VerticalSpacing(24),

              // SECCIÓN: Datos biométricos
              _SectionHeader(title: 'Datos biométricos'),
              _SectionSubtitle(text: 'Todos los campos son opcionales. Se pueden completar después.'),
              VerticalSpacing(12),

              Row(children: [
                Expanded(child: _Field(label: 'Masa corporal (kg)', hint: 'Ej: 68.5', ctrl: _masaCtrl, inputType: const TextInputType.numberWithOptions(decimal: true))),
                const SizedBox(width: 12),
                Expanded(child: _Field(label: 'Talla (cm)', hint: 'Ej: 175', ctrl: _tallaCtrl, inputType: const TextInputType.numberWithOptions(decimal: true))),
              ]),
              VerticalSpacing(12),

              Row(children: [
                Expanded(child: _Field(label: 'Edad', hint: 'Ej: 16', ctrl: _edadCtrl, inputType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly])),
                const SizedBox(width: 12),
                Expanded(child: _Field(label: 'FC reposo (lpm)', hint: 'Ej: 65', ctrl: _fcReposoCtrl, inputType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly])),
              ]),
              VerticalSpacing(12),

              Row(children: [
                Expanded(child: _Field(label: 'Presión arterial', hint: 'Ej: 120/80', ctrl: _presionCtrl)),
                const SizedBox(width: 12),
                Expanded(child: _Field(label: 'Saturación O₂ (%)', hint: 'Ej: 98.0', ctrl: _saturacionCtrl, inputType: const TextInputType.numberWithOptions(decimal: true))),
              ]),
              VerticalSpacing(12),

              Row(children: [
                Expanded(child: _Field(label: '% Grasa corporal', hint: 'Ej: 15.2', ctrl: _grasaCtrl, inputType: const TextInputType.numberWithOptions(decimal: true))),
                const SizedBox(width: 12),
                Expanded(child: _Field(label: 'Índice cintura-cadera', hint: 'Ej: 0.85', ctrl: _cinturaCtrl, inputType: const TextInputType.numberWithOptions(decimal: true))),
              ]),
              VerticalSpacing(12),

              Row(children: [
                Expanded(child: _Field(label: 'Fuerza presil der. (kg)', hint: 'Ej: 42.0', ctrl: _fuerzaDerCtrl, inputType: const TextInputType.numberWithOptions(decimal: true))),
                const SizedBox(width: 12),
                Expanded(child: _Field(label: 'Fuerza presil izq. (kg)', hint: 'Ej: 39.5', ctrl: _fuerzaIzqCtrl, inputType: const TextInputType.numberWithOptions(decimal: true))),
              ]),
              VerticalSpacing(12),

              _Field(label: 'Flexibilidad sit & reach (cm)', hint: 'Ej: 12.0', ctrl: _flexCtrl, inputType: const TextInputType.numberWithOptions(decimal: true)),

              VerticalSpacing(24),

              // ECCIÓN: Test cicloergómetro
              _SectionHeader(title: 'Test cicloergómetro / VO₂'),
              _SectionSubtitle(text: 'Datos obtenidos durante la prueba de esfuerzo.'),
              VerticalSpacing(12),

              Row(children: [
                Expanded(child: _Field(label: 'Vatios movidos (W)', hint: 'Ej: 180', ctrl: _vatiosCtrl, inputType: const TextInputType.numberWithOptions(decimal: true))),
                const SizedBox(width: 12),
                Expanded(child: _Field(label: 'FC durante test (lpm)', hint: 'Ej: 155', ctrl: _fcTestCtrl, inputType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly])),
              ]),
              VerticalSpacing(12),

              Row(children: [
                Expanded(child: _Field(label: '% FC durante test', hint: 'Ej: 82.5', ctrl: _pctFcCtrl, inputType: const TextInputType.numberWithOptions(decimal: true))),
                const SizedBox(width: 12),
                Expanded(child: _Field(label: 'VO₂ máximo (ml/kg/min)', hint: 'Ej: 52.3', ctrl: _vo2Ctrl, inputType: const TextInputType.numberWithOptions(decimal: true))),
              ]),
              VerticalSpacing(12),

              Row(children: [
                Expanded(child: _Field(label: 'MET esfuerzo', hint: 'Ej: 8.5', ctrl: _metCtrl, inputType: const TextInputType.numberWithOptions(decimal: true))),
                const SizedBox(width: 12),
                Expanded(child: _Field(label: 'Clasificación esfuerzo', hint: 'Ej: Bueno', ctrl: _clasificacionCtrl)),
              ]),
              VerticalSpacing(12),

              Row(children: [
                Expanded(child: _Field(label: 'Recuperación FC post-esfuerzo', hint: 'Ej: 28.0', ctrl: _recuperacionFcCtrl, inputType: const TextInputType.numberWithOptions(decimal: true))),
                const SizedBox(width: 12),
                Expanded(child: _Field(label: '% Recuperación', hint: 'Ej: 72.0', ctrl: _pctRecuperacionCtrl, inputType: const TextInputType.numberWithOptions(decimal: true))),
              ]),

              VerticalSpacing(32),

              // Botón guardar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleGuardar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Theme.of(context).colorScheme.surface,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  )
                      : Text(
                    isEditing ? 'Guardar cambios' : 'Crear jugador',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              VerticalSpacing(24),
            ],
          ),
        ),
      ),
    );
  }

  String _labelPosicion(String p) => switch (p) {
    'portero'       => 'Portero',
    'defensa'       => 'Defensa',
    'mediocampista' => 'Mediocampista',
    'delantero'     => 'Delantero',
    _               => p,
  };
}

// Widgets auxiliares (Nota: Me toca pasarlos a su propio componente.)

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700));
  }
}

class _SectionSubtitle extends StatelessWidget {
  final String text;
  const _SectionSubtitle({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(text,
          style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController ctrl;
  final TextInputType inputType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final bool enabled;

  const _Field({
    required this.label,
    required this.hint,
    required this.ctrl,
    this.inputType = TextInputType.text,
    this.inputFormatters,
    this.validator,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextFormField(
          controller:        ctrl,
          keyboardType:      inputType,
          inputFormatters:   inputFormatters,
          validator:         validator,
          enabled:           enabled,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 14),
          ),
        ),
      ],
    );
  }
}