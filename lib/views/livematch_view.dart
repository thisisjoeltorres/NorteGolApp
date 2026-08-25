import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:nortegol_app/views/components/team_item.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:nortegol_app/views/utils/services/match_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LiveMatchView extends StatefulWidget {
  final Map<String, dynamic> partido;
  const LiveMatchView({super.key, required this.partido});

  @override
  State<LiveMatchView> createState() => _LiveMatchViewState();
}

class _LiveMatchViewState extends State<LiveMatchView> {
  final _service = MatchService();

  // Estado del partido
  late int _idPartido;
  late int _idEquipoLocal;
  late String _nombreLocal;
  late String _nombreVisitante;
  late int? _idEquipoVisitante;
  late int _marcadorLocal;
  late int _marcadorVisitante;

  // Cronómetro
  // Híbrido: corre en el dispositivo, persiste en BD cada 60s
  Timer? _timer;
  Timer? _saveTimer;
  int _segundos = 0; // segundos transcurridos en dispositivo
  bool _corriendo = true;

  // Eventos y jugadores
  List<Map<String, dynamic>> _eventos = [];
  List<Map<String, dynamic>> _jugadoresLocal = [];
  List<Map<String, dynamic>> _jugadoresVisitante = [];

  bool _finalizando = false;

  @override
  void initState() {
    super.initState();
    _inicializarDesdePartido(widget.partido);
    _cargarEventos();
    _cargarJugadores();
    _iniciarCronometro();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _saveTimer?.cancel();
    super.dispose();
  }

  void _inicializarDesdePartido(Map<String, dynamic> p) {
    _idPartido = p['pk_id_partido'] as int;
    _marcadorLocal = p['marcador_local'] as int? ?? 0;
    _marcadorVisitante = p['marcador_visitante'] as int? ?? 0;
    _idEquipoLocal = p['fk_equipo_local'] as int;
    _idEquipoVisitante = p['fk_equipo_visitante'] as int?;

    final equipoLocal = p['equipo_local'] as Map<String, dynamic>?;
    final equipoVisitante = p['equipo_visitante'] as Map<String, dynamic>?;

    _nombreLocal = equipoLocal?['nombre_equipo'] as String? ?? 'Local';
    _nombreVisitante =
        equipoVisitante?['nombre_equipo'] as String? ??
        p['nombre_equipo_visitante'] as String? ??
        'Visitante';

    // Recuperar tiempo transcurrido desde la BD (en minutos → convertir a segundos)
    final minutosGuardados = p['tiempo_transcurrido'] as int? ?? 0;
    _segundos = minutosGuardados * 60;

    // Calcular tiempo adicional desde hora_inicio si existe
    final horaInicioStr = p['hora_inicio'] as String?;
    if (horaInicioStr != null) {
      final horaInicio = DateTime.tryParse(horaInicioStr);
      if (horaInicio != null) {
        final transcurrido =
            DateTime.now().toUtc().difference(horaInicio).inSeconds;
        // Usar el mayor entre lo guardado en BD y lo calculado desde hora_inicio
        if (transcurrido > _segundos) _segundos = transcurrido;
      }
    }
  }

  void _iniciarCronometro() {
    // Timer local: tick cada segundo
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_corriendo) setState(() => _segundos++);
    });

    // Save periódico: cada 60 segundos persiste en BD
    _saveTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (_corriendo) {
        _service.guardarTiempo(idPartido: _idPartido, segundos: _segundos);
      }
    });
  }

  Future<void> _cargarEventos() async {
    try {
      final data = await _service.obtenerEventos(_idPartido);
      if (mounted) setState(() => _eventos = data);
    } catch (_) {}
  }

  Future<void> _cargarJugadores() async {
    try {
      final local = await _service.obtenerJugadoresEquipo(_idEquipoLocal);
      if (mounted) setState(() => _jugadoresLocal = local);

      if (_idEquipoVisitante != null) {
        final visitante = await _service.obtenerJugadoresEquipo(
          _idEquipoVisitante!,
        );
        if (mounted) setState(() => _jugadoresVisitante = visitante);
      }
    } catch (_) {}
  }

  // Formatear tiempo MM:SS
  String get _tiempoFormateado {
    final m = (_segundos ~/ 60).toString().padLeft(2, '0');
    final s = (_segundos % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  int get _minutoActual => _segundos ~/ 60;

  // Modal de selección de jugador
  void _mostrarSelectorJugador(String tipoEvento) {
    // Manejo de equipo visitante externo (sin plantilla/jugadores)
    if (_idEquipoVisitante == null &&
        (tipoEvento == 'gol' || tipoEvento == 'autogol')) {
      showDialog(
        context: context,
        builder:
            (ctx) => AlertDialog(
              title: Text(
                tipoEvento == 'gol'
                    ? AppLocalizations.of(context)!.whoGoal
                    : '¿Qué equipo cometió el autogol?',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 16.0,
                ),
              ),
              actions: [
                // Opción Equipo Visitante
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    if (tipoEvento == 'gol') {
                      _registrarGolExterno(); // Gol de visitante (+1 Visitante)
                    } else {
                      _registrarAutogolExternoVisitante(); // Autogol de visitante (+1 Local)
                    }
                  },
                  child: Text(
                    _nombreVisitante,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                // Opción Equipo Local
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    // Abre el modal para seleccionar el jugador local que anotó el gol/autogol
                    _abrirModal(tipoEvento, 'local');
                  },
                  child: Text(
                    _nombreLocal,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
      );
      return;
    }

    // Si ambos equipos están registrados o es otro tipo de evento (tarjetas, cambios, etc.)
    _abrirModal(tipoEvento, 'local');
  }

  // Modal de selección de jugador
  void _abrirModal(String tipoEvento, String equipoInicial) {
    String equipoSeleccionado = equipoInicial;
    String busqueda = '';

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (ctx) => StatefulBuilder(
            builder: (ctx, setModal) {
              List<Map<String, dynamic>> lista =
                  equipoSeleccionado == 'local'
                      ? _jugadoresLocal
                      : _jugadoresVisitante;

              if (busqueda.isNotEmpty) {
                lista =
                    lista.where((j) {
                      final nombre = (j['nombre'] as String).toLowerCase();
                      final dorsal = j['numero_dorsal']?.toString() ?? '';
                      return nombre.contains(busqueda.toLowerCase()) ||
                          dorsal.contains(busqueda);
                    }).toList();
              }

              return Container(
                height: MediaQuery.of(ctx).size.height * 0.75,
                padding: EdgeInsets.only(
                  top: 20,
                  left: 20,
                  right: 20,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${AppLocalizations.of(context)!.register} ${_labelEvento(tipoEvento)}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                              Text(
                                AppLocalizations.of(context)!.selectPlayer,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 28),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),

                    VerticalSpacing(16),

                    // Selector de equipo (solo si visitante es registrado)
                    if (_idEquipoVisitante != null)
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<String>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: 'local',
                              label: Text(
                                _nombreLocal,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              icon: const Icon(Icons.shield_outlined),
                            ),
                            ButtonSegment(
                              value: 'visitante',
                              label: Text(
                                _nombreVisitante,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              icon: const Icon(Icons.shield_moon_outlined),
                            ),
                          ],
                          selected: {equipoSeleccionado},
                          onSelectionChanged:
                              (s) =>
                                  setModal(() => equipoSeleccionado = s.first),
                          style: SegmentedButton.styleFrom(
                            selectedBackgroundColor: Colors.grey[800],
                            selectedForegroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),

                    VerticalSpacing(14),

                    // Búsqueda
                    TextField(
                      onChanged: (v) => setModal(() => busqueda = v),
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context)!.searchByName,
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Colors.black54,
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                      ),
                    ),

                    VerticalSpacing(16),

                    // Lista de jugadores
                    Expanded(
                      child:
                          lista.isEmpty
                              ? Center(
                                child: Text(
                                  AppLocalizations.of(context)!.noPlayersFound,
                                  style: TextStyle(color: Colors.black45),
                                ),
                              )
                              : ListView.builder(
                                itemCount: lista.length,
                                physics: const BouncingScrollPhysics(),
                                itemBuilder: (_, i) {
                                  final j = lista[i];
                                  return Card(
                                    elevation: 0,
                                    margin: const EdgeInsets.only(bottom: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      side: BorderSide(
                                        color: Colors.grey[200]!,
                                        width: 1.5,
                                      ),
                                    ),
                                    color: Colors.grey[50],
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 4,
                                          ),
                                      leading: CircleAvatar(
                                        backgroundColor: Colors.grey[300],
                                        foregroundColor: Colors.black87,
                                        child: Text(
                                          j['numero_dorsal']?.toString() ?? '?',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        j['nombre'] as String,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      subtitle: Text(
                                        _labelPosicion(
                                          j['posicion'] as String?,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black54,
                                        ),
                                      ),
                                      trailing: const Icon(
                                        Icons.chevron_right_rounded,
                                        color: Colors.black38,
                                      ),
                                      onTap: () async {
                                        Navigator.of(ctx).pop();

                                        if (tipoEvento == 'sustitucion_sale') {
                                          // Registrar salida del jugador
                                          await _registrarEvento(
                                            tipoEvento: 'sustitucion_sale',
                                            idMiembro:
                                                j['pk_id_miembro'] as int,
                                            idEquipo:
                                                equipoSeleccionado == 'local'
                                                    ? _idEquipoLocal
                                                    : _idEquipoVisitante!,
                                          );

                                          // Abrir inmediatamente modal para el jugador que entra del mismo equipo
                                          if (mounted) {
                                            _abrirModal(
                                              'sustitucion_entra',
                                              equipoSeleccionado,
                                            );
                                          }
                                        } else {
                                          // Evento regular (Gol, Tarjeta, Autogol, etc.)
                                          await _registrarEvento(
                                            tipoEvento: tipoEvento,
                                            idMiembro:
                                                j['pk_id_miembro'] as int,
                                            idEquipo:
                                                equipoSeleccionado == 'local'
                                                    ? _idEquipoLocal
                                                    : _idEquipoVisitante!,
                                          );
                                        }
                                      },
                                    ),
                                  );
                                },
                              ),
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }

  Future<void> _registrarEvento({
    required String tipoEvento,
    required int idMiembro,
    required int idEquipo,
  }) async {
    try {
      // Guardar el evento
      await _service.registrarEvento(
        idPartido: _idPartido,
        idMiembro: idMiembro,
        idEquipo: idEquipo,
        minuto: _minutoActual,
        tipoEvento: tipoEvento,
      );

      // Manejo de alineación específico según la sustitución
      if (tipoEvento == 'sustitucion_sale') {
        await _service.registrarSalidaJugador(
          idPartido: _idPartido,
          idMiembro: idMiembro,
          minutoSalida: _minutoActual,
        );
      } else if (tipoEvento == 'sustitucion_entra') {
        await _service.registrarAlineacion(
          idPartido: _idPartido,
          idMiembro: idMiembro,
          idEquipo: idEquipo,
          esTitular: false,
          minutoEntrada: _minutoActual,
        );
      }

      // Actualizar marcador en estado local Y en Supabase
      if (tipoEvento == 'gol') {
        if (idEquipo == _idEquipoLocal) {
          final nuevoMarcador = _marcadorLocal + 1;
          setState(() => _marcadorLocal = nuevoMarcador);
          await _service.actualizarMarcadorLocal(
            idPartido: _idPartido,
            marcadorLocal: nuevoMarcador,
          );
        } else {
          final nuevoMarcador = _marcadorVisitante + 1;
          setState(() => _marcadorVisitante = nuevoMarcador);
          await _service.actualizarMarcadorVisitante(
            idPartido: _idPartido,
            marcadorVisitante: nuevoMarcador,
          );
        }
      } else if (tipoEvento == 'autogol') {
        // El autogol beneficia al rival
        if (idEquipo == _idEquipoLocal) {
          final nuevoMarcador = _marcadorVisitante + 1;
          setState(() => _marcadorVisitante = nuevoMarcador);
          await _service.actualizarMarcadorVisitante(
            idPartido: _idPartido,
            marcadorVisitante: nuevoMarcador,
          );
        } else {
          final nuevoMarcador = _marcadorLocal + 1;
          setState(() => _marcadorLocal = nuevoMarcador);
          await _service.actualizarMarcadorLocal(
            idPartido: _idPartido,
            marcadorLocal: nuevoMarcador,
          );
        }
      }

      await Supabase.instance.client
          .from('alineaciones')
          .upsert({
        'fk_id_partido':  _idPartido,
        'fk_id_miembro':  idMiembro,
        'fk_id_equipo':   idEquipo,
        'es_titular':     false,
        'minuto_entrada': 0,
      }, onConflict: 'fk_id_partido,fk_id_miembro');

      await _cargarEventos();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppLocalizations.of(context)!.error}: ${e.toString()}',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  // Gol del equipo visitante externo (sin jugador)
  Future<void> _registrarGolExterno() async {
    final nuevoMarcador = _marcadorVisitante + 1;
    setState(() => _marcadorVisitante = nuevoMarcador);

    try {
      await _service.actualizarMarcadorVisitante(
        idPartido: _idPartido,
        marcadorVisitante: nuevoMarcador,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.visitTeamGoalRegistered),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _registrarAutogolExternoVisitante() async {
    final nuevoMarcador = _marcadorLocal + 1;
    setState(() => _marcadorLocal = nuevoMarcador);

    try {
      await _service.actualizarMarcadorLocal(
        idPartido: _idPartido,
        marcadorLocal: nuevoMarcador,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Autogol registrado a favor del equipo local'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _handleFinalizar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(AppLocalizations.of(context)!.finishMatch),
            content: Text(
              '${AppLocalizations.of(context)!.confirmFinalResult}\n\n'
              '$_nombreLocal $_marcadorLocal — $_marcadorVisitante $_nombreVisitante',
              style: const TextStyle(fontSize: 15),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(
                  AppLocalizations.of(context)!.cancel,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(
                  AppLocalizations.of(context)!.finish,
                  style: TextStyle(
                    color: Theme.of(ctx).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
    );

    if (confirmar != true) return;

    setState(() => _finalizando = true);
    _timer?.cancel();
    _saveTimer?.cancel();

    try {
      // Actualizar el minuto de salida de todos los jugadores que participaron
      await _service.actualizarMinutoSalidaAlineaciones(
        idPartido: _idPartido,
        minutoSalida: _minutoActual,
      );

      await _service.finalizarPartido(
        idPartido: _idPartido,
        tiempoFinalSegundos: _segundos,
      );
      if (!mounted) return;

      await Supabase.instance.client
          .from('alineaciones')
          .update({'minuto_salida': _minutoActual})
          .eq('fk_id_partido', _idPartido);

      Navigator.of(context).pop(); // Vuelve al dashboard
    } catch (e) {
      setState(() => _finalizando = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  String _labelEvento(String tipo) => switch (tipo) {
    'gol' => '⚽ ${AppLocalizations.of(context)!.goal}',
    'autogol' => '⚽🛑 Autogol',
    'sustitucion_sale' => '🔴 Sale',
    'sustitucion_entra' => '🟢 Entra',
    'asistencia' => '👟 ${AppLocalizations.of(context)!.assist}',
    'tarjeta_amarilla' => '🟨 ${AppLocalizations.of(context)!.yellowCard}',
    'tarjeta_roja' => '🟥 ${AppLocalizations.of(context)!.redCard}',
    _ => tipo,
  };

  String _labelPosicion(String? p) => switch (p) {
    'portero' => AppLocalizations.of(context)!.goalkeeper,
    'defensa' => AppLocalizations.of(context)!.defender,
    'mediocampista' => AppLocalizations.of(context)!.midfielder,
    'delantero' => AppLocalizations.of(context)!.forward,
    _ => AppLocalizations.of(context)!.noPosition,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          // Scroll global para evitar overflows
          padding: const EdgeInsets.only(
            bottom: 24,
            left: 24,
            right: 24,
            top: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: equipos + marcador + cronómetro
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  TeamItem(nombre: _nombreLocal),
                  Column(
                    children: [
                      Text(
                        '$_marcadorLocal - $_marcadorVisitante',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF287D00),
                              shape: BoxShape.circle,
                            ),
                          ),
                          HorizontalSpacing(4.0),
                          Text(
                            _tiempoFormateado,
                            style: const TextStyle(
                              color: Color(0xFF287D00),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  TeamItem(nombre: _nombreVisitante),
                ],
              ),

              VerticalSpacing(24),

              // Panel de gestos táctiles
              Container(
                width: double.infinity,
                height: 400,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[400]!, width: 1.5),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: GestureDetector(
                    onVerticalDragEnd: (d) {
                      if (d.primaryVelocity! < 0) {
                        _mostrarSelectorJugador('gol');
                      } else if (d.primaryVelocity! > 0) {
                        _mostrarSelectorJugador('asistencia');
                      }
                    },
                    onHorizontalDragEnd: (d) {
                      if (d.primaryVelocity! > 0) {
                        _mostrarSelectorJugador('tarjeta_amarilla');
                      } else if (d.primaryVelocity! < 0) {
                        _mostrarSelectorJugador('tarjeta_roja');
                      }
                    },
                    onDoubleTap:
                        () => _mostrarSelectorJugador('sustitucion_sale'),
                    onLongPress: () => _mostrarSelectorJugador('autogol'),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Stack(
                        children: [
                          Align(
                            alignment: Alignment.bottomLeft,
                            child: Text(
                              'LIVE\nMATCH',
                              style: TextStyle(
                                fontSize: 80,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.05),
                                height: 1.0,
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _GestureHint(
                                  icon: Icons.keyboard_arrow_up,
                                  text:
                                      '${AppLocalizations.of(context)!.swipeUp}: GOL',
                                ),
                                _GestureHint(
                                  icon: Icons.chevron_left_rounded,
                                  text: 'SWIPE IZQ.: TARJETA ROJA',
                                ),
                                _GestureHint(
                                  icon: Icons.chevron_right_rounded,
                                  text: 'SWIPE DER.: TARJETA AMARILLA',
                                ),
                                _GestureHint(
                                  icon: Icons.touch_app_outlined,
                                  text:
                                      '${AppLocalizations.of(context)!.doubleTouch}: CAMBIO / SUSTITUCIÓN',
                                ),
                                _GestureHint(
                                  icon: Icons.timer_outlined,
                                  text:
                                      '${AppLocalizations.of(context)!.hold}: AUTOGOL',
                                ),
                                _GestureHint(
                                  icon: Icons.keyboard_arrow_down,
                                  text:
                                      '${AppLocalizations.of(context)!.swipeDown}: ASISTENCIA',
                                  iconBelow: true,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              VerticalSpacing(20),

              // Eventos recientes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.recentEvents,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  if (_eventos.isNotEmpty)
                    Text(
                      '${_eventos.length} ${AppLocalizations.of(context)!.event.toLowerCase()}${_eventos.length != 1 ? 's' : ''}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.4),
                      ),
                    ),
                ],
              ),

              VerticalSpacing(10),

              if (_eventos.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24.0),
                  child: Text(
                    AppLocalizations.of(context)!.noRecentEventsYet,
                    style: const TextStyle(
                      color: Colors.black38,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _eventos.length,
                  itemBuilder: (_, i) {
                    final ev = _eventos[i];
                    final miembro = ev['miembro'] as Map<String, dynamic>?;
                    final nombre = miembro?['nombre'] as String? ?? '—';
                    final dorsal = miembro?['numero_dorsal']?.toString() ?? '?';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x0806090F),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Text(
                            "${ev['minuto']}'",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 14,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              '|',
                              style: TextStyle(color: Colors.black26),
                            ),
                          ),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 14,
                                ),
                                children: [
                                  TextSpan(
                                    text:
                                        '${_labelEvento(ev['tipo_evento'] as String)}  ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(
                                    text: '[$dorsal] ${nombre.toUpperCase()}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

              VerticalSpacing(12),

              // Botón de finalizar
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _finalizando ? null : _handleFinalizar,
                  icon:
                      _finalizando
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                          : Icon(
                            Icons.stop_circle_rounded,
                            color: Theme.of(context).colorScheme.surface,
                          ),
                  label: Text(
                    _finalizando ? 'Finalizando...' : 'Finalizar partido',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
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

// Widget auxiliar para los hints de gestos
class _GestureHint extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool iconBelow;

  const _GestureHint({
    required this.icon,
    required this.text,
    this.iconBelow = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, color: Colors.black54, size: 24);
    final textWidget = Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w500,
        color: Colors.black54,
      ),
    );
    return Column(
      children:
          iconBelow
              ? [textWidget, VerticalSpacing(2.0), iconWidget]
              : [iconWidget, VerticalSpacing(2.0), textWidget],
    );
  }
}
