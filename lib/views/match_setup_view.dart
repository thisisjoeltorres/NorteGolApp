import 'package:flutter/material.dart';
import 'package:nortegol_app/views/components/primary_button.dart';
import 'package:nortegol_app/views/livematch_view.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/custom-page-router.dart';
import 'package:nortegol_app/views/utils/services/match_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
      _snackError('${AppLocalizations.of(context)!.selectLocalTeam}.');
      return;
    }
    if (!_rivalExterno && _idEquipoVisitante == null) {
      _snackError('${AppLocalizations.of(context)!.selectVisitTeam}.');
      return;
    }
    if (!_rivalExterno && _idEquipoVisitante == _idEquipoLocal) {
      _snackError(AppLocalizations.of(context)!.localCannotBe);
      return;
    }
    if (_rivalExterno && _nombreRivalCtrl.text.trim().isEmpty) {
      _snackError(AppLocalizations.of(context)!.enterRivalName);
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
      _snackError('${AppLocalizations.of(context)!.errorStartingMatch}: ${e.toString()}');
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
        title: Text(
          AppLocalizations.of(context)!.newMatch,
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

              Text(AppLocalizations.of(context)!.configBeforeStart,
                  style: TextStyle(fontSize: 15, color: Color(0xFF606064))),

              VerticalSpacing(32),

              // Equipo local
              Text('${AppLocalizations.of(context)!.localTeam} *',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              VerticalSpacing(6),
              DropdownButtonFormField<int>(
                value: _idEquipoLocal,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.selectLocalTeam,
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
                  Text('${AppLocalizations.of(context)!.visitTeam} *',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  Row(
                    children: [
                      Text(
                        _rivalExterno ? AppLocalizations.of(context)!.external : AppLocalizations.of(context)!.registered,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const HorizontalSpacing(6),
                      Switch.adaptive(
                        activeColor: Theme.of(context).colorScheme.surface,
                        activeTrackColor: Theme.of(context).colorScheme.onSurface,
                        inactiveThumbColor: Theme.of(context).colorScheme.surface,
                        inactiveTrackColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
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
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.selectVisitTeam,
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
                VerticalSpacing(16.0),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          size: 16,
                          color: Theme.of(context).colorScheme.onSurface),
                      HorizontalSpacing(8.0),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.externalWarning,
                          style: TextStyle(
                              fontSize: 12.0,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8)
                          ),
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
              PrimaryButton(
                buttonText: _isLoading ? AppLocalizations.of(context)!.starting : AppLocalizations.of(context)!.startMatch,
                onButtonPressed: () {
                  if (!_isLoading) _handleIniciar();
                },
                isButtonEnabled: !_isLoading,
                hasPadding: false,
                isLoading: _isLoading,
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
          const VerticalSpacing(6),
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