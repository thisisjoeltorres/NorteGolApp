import 'package:flutter/material.dart';
import 'package:nortegol_app/views/components/team_item.dart';
import 'package:nortegol_app/views/styles/spaces.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';

// Definición estructural simple para pruebas de los jugadores de ambos equipos
class MockPlayerModel {
  final String number;
  final String fullName;
  final String teamName;

  const MockPlayerModel({
    required this.number,
    required this.fullName,
    required this.teamName,
  });
}

class LiveMatchView extends StatefulWidget {
  const LiveMatchView({super.key});

  @override
  State<LiveMatchView> createState() => _LiveMatchViewState();
}

class _LiveMatchViewState extends State<LiveMatchView> {
  // Base de datos de prueba con 10+ jugadores divididos entre dos escuadras
  final List<MockPlayerModel> mockTeamA = [
    const MockPlayerModel(number: '10', fullName: 'Vinícius José Paixão de Oliveira Júnior', teamName: 'Real Madrid'),
    const MockPlayerModel(number: '5', fullName: 'Jude Victor William Bellingham', teamName: 'Real Madrid'),
    const MockPlayerModel(number: '9', fullName: 'Kylian Mbappé Lottin', teamName: 'Real Madrid'),
    const MockPlayerModel(number: '8', fullName: 'Federico Santiago Valverde Dipetta', teamName: 'Real Madrid'),
    const MockPlayerModel(number: '6', fullName: 'Eduardo Celmi Camavinga', teamName: 'Real Madrid'),
    const MockPlayerModel(number: '3', fullName: 'Éder Gabriel Militão', teamName: 'Real Madrid'),
  ];

  final List<MockPlayerModel> mockTeamB = [
    const MockPlayerModel(number: '10', fullName: 'Lionel Andrés Messi Cuccittini', teamName: 'Inter Miami'),
    const MockPlayerModel(number: '9', fullName: 'Luis Alberto Suárez Díaz', teamName: 'Inter Miami'),
    const MockPlayerModel(number: '5', fullName: 'Sergio Busquets Burgos', teamName: 'Inter Miami'),
    const MockPlayerModel(number: '18', fullName: 'Jordi Alba Ramos', teamName: 'Inter Miami'),
    const MockPlayerModel(number: '16', fullName: 'Robert Taylor', teamName: 'Inter Miami'),
  ];

  // Lista para almacenar el historial de incidencias del partido en tiempo real
  final List<Map<String, String>> _recentEvents = [
    {'minute': "23'", 'type': '⚽ Gol', 'player': 'Vini Jr.'},
    {'minute': "14'", 'type': '🟨 Tarjeta', 'player': 'Militão'},
  ];

  @override
  void initState() {
    super.initState();
  }

  // Función mejorada: Toma más pantalla, añade buscador, filtro de equipos y formato de lista limpia
  void _showQuickPlayerSelector(BuildContext context, String eventType) {
    // Definimos el estado inicial interno del modal antes de abrirlo
    String selectedTeam = 'Local';
    String searchQuery = '';

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      isScrollControlled: true, // Crucial para expandir la altura del BottomSheet sin restricciones
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (BuildContext context) {
        // StatefulBuilder nos permite manejar el buscador y los botones de equipo en tiempo real dentro del modal
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            // Obtenemos la lista dependiendo del equipo seleccionado en el SegmentedButton
            List<MockPlayerModel> currentList = (selectedTeam == 'Local') ? mockTeamA : mockTeamB;

            // Filtramos la lista basándonos en lo que escriba el usuario en la barra de búsqueda
            if (searchQuery.isNotEmpty) {
              currentList = currentList.where((player) =>
              player.fullName.toLowerCase().contains(searchQuery.toLowerCase()) ||
                  player.number.contains(searchQuery)
              ).toList();
            }

            return Container(
              // Limita el modal a un cómodo 75% de la pantalla para mantener contexto visual del partido de fondo
              height: MediaQuery.of(context).size.height * 0.75,
              padding: EdgeInsets.only(
                top: 20.0,
                left: 20.0,
                right: 20.0,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20.0, // Ajuste automático cuando sale el teclado numérico/alfabético
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Encabezado del Modal con acción de cierre
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Registrar $eventType',
                            style: const TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
                          ),
                          const Text(
                            'Selecciona el jugador que realizó la acción',
                            style: TextStyle(fontSize: 13.0, color: Colors.black54),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 28),
                        onPressed: () => Navigator.pop(context),
                      )
                    ],
                  ),

                  VerticalSpacing(16.0),

                  // Selector Rápido de Equipos en formato segmentado táctil
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment<String>(
                          value: 'Local',
                          label: Text('Equipo Local', style: TextStyle(fontWeight: FontWeight.w600)),
                          icon: Icon(Icons.shield_outlined),
                        ),
                        ButtonSegment<String>(
                          value: 'Visitante',
                          label: Text('Visitante', style: TextStyle(fontWeight: FontWeight.w600)),
                          icon: Icon(Icons.shield_moon_outlined),
                        ),
                      ],
                      selected: {selectedTeam},
                      onSelectionChanged: (Set<String> newSelection) {
                        setModalState(() {
                          selectedTeam = newSelection.first;
                        });
                      },
                      style: SegmentedButton.styleFrom(
                        selectedBackgroundColor: Colors.grey[800],
                        selectedForegroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                      ),
                    ),
                  ),

                  VerticalSpacing(14.0),

                  // Barra de Búsqueda de Jugadores
                  TextField(
                    onChanged: (value) {
                      setModalState(() {
                        searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Buscar por nombre o número de dorsal...',
                      prefixIcon: const Icon(Icons.search, color: Colors.black54),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.0),
                        borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.0),
                        borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
                      ),
                    ),
                  ),

                  VerticalSpacing(16.0),

                  // Listado Dinámico de Jugadores
                  Expanded(
                    child: currentList.isEmpty
                        ? const Center(
                      child: Text(
                        'No se encontraron jugadores matching.',
                        style: TextStyle(color: Colors.black45, fontStyle: FontStyle.italic),
                      ),
                    )
                        : ListView.builder(
                      itemCount: currentList.length,
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, index) {
                        final player = currentList[index];
                        return Card(
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 10.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.0),
                            side: BorderSide(color: Colors.grey[200]!, width: 1.5),
                          ),
                          color: Colors.grey[50],
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                            // Dorsal/Número destacado a la izquierda
                            leading: CircleAvatar(
                              backgroundColor: Colors.grey[300],
                              foregroundColor: Colors.black87,
                              child: Text(
                                player.number,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            // Detalles del Jugador
                            title: Text(
                              player.fullName,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15.0),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              player.teamName,
                              style: const TextStyle(fontSize: 12.0, color: Colors.black54),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded, color: Colors.black38),
                            onTap: () {
                              // Insertamos el nuevo evento al principio de la lista
                              setState(() {
                                _recentEvents.insert(0, {
                                  'minute': "24'", // TODO: Vincular con el tiempo real del cronómetro
                                  'type': eventType,
                                  'player': player.fullName.split(' ').first + ' ' + (player.fullName.split(' ').length > 1 ? player.fullName.split(' ')[1] : ''),
                                });
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('$eventType asignado a [${player.number}] ${player.fullName}'),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                              Navigator.pop(context);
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SafeArea(
        child: SizedBox(
          height: screenHeight,
          width: screenWidth,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SvgPicture.asset(
                  'assets/images/brand/nortegol-logo.svg',
                  height: 32,
                ),

                VerticalSpacing(24.0),

                // Sección de Equipos y Tiempo Actual
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    TeamItem(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "0 - 0",
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 32.0,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const Text(
                          "• 24:32",
                          style: TextStyle(
                            color: Color(0xFF287D00),
                            fontSize: 16.0,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                    TeamItem(),
                  ],
                ),

                VerticalSpacing(32.0),

                // Live Panel
                Container(
                  width: double.infinity,
                  height: 320,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(
                      color: Colors.grey[400]!,
                      width: 1.5,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.0),
                    child: GestureDetector(
                      onVerticalDragEnd: (details) {
                        if (details.primaryVelocity! < 0) {
                          _showQuickPlayerSelector(context, '⚽ GOL');
                        } else if (details.primaryVelocity! > 0) {
                          _showQuickPlayerSelector(context, '👟 ASISTENCIA');
                        }
                      },
                      onDoubleTap: () {
                        _showQuickPlayerSelector(context, '🟨 TARJETA');
                      },
                      child: InkWell(
                        onTap: () {},
                        splashColor: Colors.grey[300],
                        highlightColor: Colors.grey[200],
                        child: const Padding(
                          padding: EdgeInsets.all(20.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Column(
                                children: [
                                  Icon(Icons.keyboard_arrow_up, color: Colors.black54, size: 28),
                                  Text(
                                    'Deslizar arriba: GOL',
                                    style: TextStyle(fontWeight: FontWeight.w500, color: Colors.black54),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Icon(Icons.touch_app_outlined, color: Colors.black54, size: 28),
                                  Text(
                                    'Doble toque: TARJETA',
                                    style: TextStyle(fontWeight: FontWeight.w500, color: Colors.black54),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    'Deslizar abajo: ASISTENCIA',
                                    style: TextStyle(fontWeight: FontWeight.w500, color: Colors.black54),
                                  ),
                                  Icon(Icons.keyboard_arrow_down, color: Colors.black54, size: 28),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                VerticalSpacing(24.0),

                // Listado de Eventos Recientes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Eventos recientes",
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                        "Hace 12 segundos",
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w500,
                        color: Color(0x8006080F),
                      ),
                    ),
                  ],
                ),

                VerticalSpacing(16.0),
                SizedBox(
                  height: 110, // Espacio suficiente para listar cómodamente los 2 últimos eventos
                  child: _recentEvents.isEmpty
                      ? const Center(
                    child: Text(
                      "No hay eventos registrados aún",
                      style: TextStyle(color: Colors.black38, fontSize: 13.0, fontStyle: FontStyle.italic),
                    ),
                  )
                      : ListView.builder(
                    itemCount: _recentEvents.length,
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      final event = _recentEvents[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8.0),
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        decoration: BoxDecoration(
                          color: const Color(0x0806090F), // Tonalidad sutil acorde a tu paleta
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Row(
                          children: [
                            Text(
                              event['minute'] ?? '',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                                fontSize: 14.0,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.0),
                              child: Text("|", style: TextStyle(color: Colors.black26)),
                            ),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(color: Colors.black87, fontSize: 14.0),
                                  children: [
                                    TextSpan(
                                      text: "${event['type']}  ",
                                      style: const TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                    TextSpan(
                                      text: event['player']?.toUpperCase() ?? '',
                                      style: const TextStyle(fontWeight: FontWeight.w500, letterSpacing: 0.2),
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}