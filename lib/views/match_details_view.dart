// lib/views/match_details_view.dart

import 'package:flutter/material.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MatchDetailsView extends StatefulWidget {
  final Map<String, dynamic> partido;
  const MatchDetailsView({super.key, required this.partido});

  @override
  State<MatchDetailsView> createState() => _MatchDetailsViewState();
}

class _MatchDetailsViewState extends State<MatchDetailsView> {
  final _supabase = Supabase.instance.client;
  late Future<List<Map<String, dynamic>>> _futureEventos;

  @override
  void initState() {
    super.initState();
    _futureEventos = _cargarEventos();
  }

  Future<List<Map<String, dynamic>>> _cargarEventos() async {
    final data = await _supabase
        .from('eventos_partido')
        .select('''
          minuto, tipo_evento, fk_id_equipo,
          miembro:miembros!fk_id_miembro ( nombre ),
          asistidor:miembros!fk_id_asistidor ( nombre )
        ''')
        .eq('fk_id_partido', widget.partido['pk_id_partido'] as int)
        .order('minuto', ascending: true);
    return List<Map<String, dynamic>>.from(data);
  }

  String _formatFecha(String? iso) {
    if (iso == null) return '—';
    try {
      final dt = DateTime.parse(iso).toLocal();
      const meses = ['ene','feb','mar','abr','may','jun','jul','ago','sep','oct','nov','dic'];
      return '${dt.day} ${meses[dt.month - 1]} ${dt.year}';
    } catch (_) { return '—'; }
  }

  @override
  Widget build(BuildContext context) {
    final p          = widget.partido;
    final eLocal     = p['equipo_local']     as Map<String, dynamic>?;
    final eVisitante = p['equipo_visitante'] as Map<String, dynamic>?;
    final nombreLocal    = eLocal?['nombre_equipo']    as String? ?? 'Local';
    final nombreVisit    = eVisitante?['nombre_equipo'] as String?
        ?? p['nombre_equipo_visitante'] as String? ?? 'Visitante';
    final idEquipoLocal  = p['fk_equipo_local'] as int?;
    final marcadorLocal  = p['marcador_local']  as int? ?? 0;
    final marcadorVisit  = p['marcador_visitante'] as int? ?? 0;
    final estado         = p['estado'] as String? ?? 'finalizado';
    final fecha          = _formatFecha(p['fecha_hora'] as String?);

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
        title: const Text('Detalle del Partido',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _futureEventos,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final eventos = snap.data ?? [];

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [

              // ── Tarjeta del partido ───────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE2E2E2)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _ChipEstado(estado: estado),
                        Text(fecha,
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w500)),
                      ],
                    ),
                    VerticalSpacing(20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _TeamColumn(nombre: nombreLocal,   ganador: marcadorLocal > marcadorVisit),
                        Text('$marcadorLocal - $marcadorVisit',
                            style: const TextStyle(
                                fontSize: 32, fontWeight: FontWeight.w700)),
                        _TeamColumn(nombre: nombreVisit, ganador: marcadorVisit > marcadorLocal),
                      ],
                    ),
                  ],
                ),
              ),

              VerticalSpacing(28),

              // ── Eventos ───────────────────────────────────
              const Text('Eventos del Partido',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              VerticalSpacing(16),

              if (eventos.isEmpty)
                Center(
                  child: Text('No hay eventos registrados.',
                      style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.4))),
                )
              else
                ...eventos.map((e) => _EventoRow(
                  evento:      e,
                  idEquipoLocal: idEquipoLocal,
                )),
            ],
          );
        },
      ),
    );
  }
}

// ── Widgets ───────────────────────────────────────────────────

class _TeamColumn extends StatelessWidget {
  final String nombre;
  final bool   ganador;
  const _TeamColumn({required this.nombre, required this.ganador});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: ganador
                ? const Color(0xFF287D00).withOpacity(0.1)
                : const Color(0x1606090F),
            borderRadius: BorderRadius.circular(12),
            border: ganador
                ? Border.all(color: const Color(0xFF287D00).withOpacity(0.3))
                : null,
          ),
          child: Icon(Icons.shield_rounded,
              size: 32,
              color: ganador
                  ? const Color(0xFF287D00)
                  : Theme.of(context).colorScheme.onSurface),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 90,
          child: Text(nombre,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}

class _ChipEstado extends StatelessWidget {
  final String estado;
  const _ChipEstado({required this.estado});

  @override
  Widget build(BuildContext context) {
    final enVivo = estado == 'en_curso';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: enVivo
            ? const Color(0xFF287D00).withOpacity(0.1)
            : Colors.grey.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        enVivo ? 'EN VIVO' : 'FINALIZADO',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: enVivo ? const Color(0xFF287D00) : Colors.grey[600],
        ),
      ),
    );
  }
}

class _EventoRow extends StatelessWidget {
  final Map<String, dynamic> evento;
  final int? idEquipoLocal;
  const _EventoRow({required this.evento, required this.idEquipoLocal});

  static const _iconos = {
    'gol':              '⚽',
    'asistencia':       '👟',
    'tarjeta_amarilla': '🟨',
    'tarjeta_roja':     '🟥',
    'sustitucion_entra':'🔄',
    'sustitucion_sale': '🔄',
  };

  static const _labels = {
    'gol':              'GOL',
    'asistencia':       'ASISTENCIA',
    'tarjeta_amarilla': 'Tarjeta Amarilla',
    'tarjeta_roja':     'Tarjeta Roja',
    'sustitucion_entra':'Entra',
    'sustitucion_sale': 'Sale',
  };

  Color _color(BuildContext context) => switch (evento['tipo_evento']) {
    'gol'              => const Color(0xFF287D00),
    'tarjeta_amarilla' => const Color(0xFFF59E0B),
    'tarjeta_roja'     => Theme.of(context).colorScheme.error,
    _                  => Theme.of(context).colorScheme.primary,
  };

  @override
  Widget build(BuildContext context) {
    final tipo      = evento['tipo_evento'] as String;
    final minuto    = evento['minuto'] as int;
    final miembro   = evento['miembro']   as Map<String, dynamic>?;
    final asistidor = evento['asistidor'] as Map<String, dynamic>?;
    final nombre    = miembro?['nombre']   as String? ?? '—';
    final color     = _color(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icono lateral
          Text(_iconos[tipo] ?? '•', style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),

          // Tarjeta
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withOpacity(0.15)),
              ),
              child: Row(
                children: [
                  // Minuto
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text("$minuto'",
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: color)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(nombre,
                                  style: const TextStyle(
                                      fontSize: 15, fontWeight: FontWeight.w600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(_labels[tipo] ?? tipo,
                                  style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: color)),
                            ),
                          ],
                        ),
                        if (asistidor != null &&
                            asistidor['nombre'] != null &&
                            tipo == 'gol') ...[
                          const SizedBox(height: 2),
                          Text(
                            'Asistencia: ${(asistidor['nombre'] as String).split(' ').first}',
                            style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.5)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}