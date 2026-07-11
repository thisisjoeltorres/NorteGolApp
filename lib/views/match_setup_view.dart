import 'package:flutter/material.dart';
import 'package:nortegol_app/views/livematch_view.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/custom-page-router.dart';
import 'package:nortegol_app/views/utils/services/match_service.dart';

class MatchSetupView extends StatefulWidget {
  const MatchSetupView({super.key});

  @override
  State<MatchSetupView> createState() => _MatchSetupViewState();
}

class _MatchSetupViewState extends State<MatchSetupView> {
  final _service = MatchService();

  bool _loadingEquipos  = true;
  bool _isLoading       = false;
  bool _rivalExterno    = false; // toggle: equipo registrado vs texto libre

  List<Map<String, dynamic>> _equipos = [];

  int?   _idEquipoLocal;
  int?   _idEquipoVisitante;
  final  _nombreRivalCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _verificarPartidoActivo();
    _cargarEquipos();
  }

  @override
  void dispose() {
    _nombreRivalCtrl.dispose();
    super.dispose();
  }

  Future<void> _verificarPartidoActivo() async {
    final activo = await _service.hayPartidoEnCurso();
    if (!mounted) return;
    if (activo) {
      // Ya hay un partido en curso — ir directo al LiveMatchView
      final partido = await _service.obtenerPartidoEnCurso();
      if (!mounted || partido == null) return;
      Navigator.of(context).pushReplacement(
        CustomPageRoute(LiveMatchView(partido: partido)),
      );
    }
  }

  Future<void> _cargarEquipos() async {
    try {
      final data = await _service.listarEquipos();
      setState(() {
        _equipos       = data;
        _loadingEquipos = false;
      });
    } catch (_) {
      setState(() => _loadingEquipos = false);
    }
  }

  Future<void> _handleIniciar() async {
    // Validaciones
    if (_idEquipoLocal == null) {
      _snackError('Selecciona el equipo local.');
      return;
    }
    if (!_rivalExterno && _idEquipoVisitante == null) {
      _snackError('Selecciona el equipo visitante.');
      return;
    }
    if (!_rivalExterno && _idEquipoVisitante == _idEquipoLocal) {
      _snackError('El equipo local y visitante no pueden ser el mismo.');
      return;
    }
    if (_rivalExterno && _nombreRivalCtrl.text.trim().isEmpty) {
      _snackError('Ingresa el nombre del equipo rival.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final idPartido = await _service.iniciarPartido(
        idEquipoLocal:         _idEquipoLocal!,
        idEquipoVisitante:     _rivalExterno ? null : _idEquipoVisitante,
        nombreEquipoVisitante: _rivalExterno ? _nombreRivalCtrl.text.trim() : null,
        fechaHora:             DateTime.now(),
      );

      if (!mounted) return;

      // Recargar el partido completo con JOINs para pasar a LiveMatchView
      final partido = await _service.obtenerPartidoEnCurso();
      if (!mounted || partido == null) return;

      Navigator.of(context).pushReplacement(
        CustomPageRoute(LiveMatchView(partido: partido)),
      );
    } catch (e) {
      _snackError('Error al iniciar el partido: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _snackError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Theme.of(context).colorScheme.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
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
        title: const Text(
          'Nuevo partido',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: _loadingEquipos
            ? const Center(child: CircularProgressIndicator())
            : Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text('Configura el partido antes de iniciarlo.',
                  style: TextStyle(fontSize: 15, color: Color(0xFF606064))),

              VerticalSpacing(32),

              // Equipo local
              const Text('Equipo local *',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              VerticalSpacing(6),
              DropdownButtonFormField<int>(
                value: _idEquipoLocal,
                decoration: const InputDecoration(
                  hintText: 'Selecciona el equipo local',
                  hintStyle: TextStyle(color: Color(0xFFAAAAAA), fontSize: 14),
                ),
                items: _equipos.map((e) => DropdownMenuItem<int>(
                  value: e['pk_id_equipo'] as int,
                  child: Text(e['nombre_equipo'] as String),
                )).toList(),
                onChanged: (v) => setState(() => _idEquipoLocal = v),
              ),

              VerticalSpacing(24),

              // Toggle: rival registrado vs externo
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Equipo visitante *',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  Row(
                    children: [
                      Text(
                        _rivalExterno ? 'Externo' : 'Registrado',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Switch.adaptive(
                        value: _rivalExterno,
                        onChanged: (v) => setState(() {
                          _rivalExterno = v;
                          _idEquipoVisitante = null;
                          _nombreRivalCtrl.clear();
                        }),
                      ),
                    ],
                  ),
                ],
              ),
              VerticalSpacing(6),

              // Dropdown equipo registrado
              if (!_rivalExterno)
                DropdownButtonFormField<int>(
                  value: _idEquipoVisitante,
                  decoration: const InputDecoration(
                    hintText: 'Selecciona el equipo visitante',
                    hintStyle: TextStyle(color: Color(0xFFAAAAAA), fontSize: 14),
                  ),
                  items: _equipos
                      .where((e) => e['pk_id_equipo'] != _idEquipoLocal)
                      .map((e) => DropdownMenuItem<int>(
                    value: e['pk_id_equipo'] as int,
                    child: Text(e['nombre_equipo'] as String),
                  ))
                      .toList(),
                  onChanged: (v) => setState(() => _idEquipoVisitante = v),
                ),

              // Campo de texto rival externo
              // NOTA ESCALABILIDAD: cuando la app soporte múltiples escuelas,
              // este campo puede convertirse en un selector de equipos de otras
              // escuelas registradas en la plataforma.
              if (_rivalExterno)
                TextFormField(
                  controller: _nombreRivalCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'Ej. Ingeniería Civil UFPS',
                    hintStyle: TextStyle(color: Color(0xFFAAAAAA), fontSize: 14),
                  ),
                ),

              if (_rivalExterno) ...[
                VerticalSpacing(8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer
                        .withOpacity(0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          size: 16,
                          color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Los eventos del equipo externo solo registrarán el marcador, '
                              'sin asignar jugadores específicos.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const Spacer(),

              // Resumen del partido
              if (_idEquipoLocal != null &&
                  (_idEquipoVisitante != null ||
                      _nombreRivalCtrl.text.isNotEmpty)) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _TeamResumen(
                        nombre: _equipos.firstWhere(
                              (e) => e['pk_id_equipo'] == _idEquipoLocal,
                          orElse: () => {'nombre_equipo': ''},
                        )['nombre_equipo'] as String,
                      ),
                      Text('VS',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.4),
                          )),
                      _TeamResumen(
                        nombre: _rivalExterno
                            ? _nombreRivalCtrl.text
                            : _equipos.firstWhere(
                              (e) =>
                          e['pk_id_equipo'] ==
                              _idEquipoVisitante,
                          orElse: () => {'nombre_equipo': ''},
                        )['nombre_equipo'] as String,
                      ),
                    ],
                  ),
                ),
                VerticalSpacing(16),
              ],

              // Botón iniciar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleIniciar,
                  icon: _isLoading
                      ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white))
                      : const Icon(Icons.play_arrow_rounded),
                  label: Text(
                    _isLoading ? 'Iniciando...' : 'Iniciar partido',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamResumen extends StatelessWidget {
  final String nombre;
  const _TeamResumen({required this.nombre});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0x1606090F),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(Icons.shield_rounded,
                  color: Theme.of(context).colorScheme.onSurface, size: 28),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            nombre,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}