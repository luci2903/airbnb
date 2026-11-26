import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../models/search_filter_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/places_provider.dart';
import '../../services/places_service.dart';
import '../../widgets/counter_selector.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/place_card.dart';
import '../../widgets/server_config_dialog.dart';
import '../auth/login_screen.dart';
import 'advanced_search_screen.dart';
import 'client_reservations_screen.dart';
import 'place_detail_screen.dart';
import 'search_results_screen.dart';
import '../host/host_home_screen.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ciudadController = TextEditingController();
  final _fechaLlegadaController = TextEditingController();
  final _fechaSalidaController = TextEditingController();

  DateTime? _fechaLlegada;
  DateTime? _fechaSalida;
  int _huespedes = 1;

  @override
  void initState() {
    super.initState();
    // Fechas por defecto sugeridas: mañana y 4 días después
    final now = DateTime.now();
    _fechaLlegada = now.add(const Duration(days: 1));
    _fechaSalida = now.add(const Duration(days: 4));
    _fechaLlegadaController.text = DateFormat('dd/MM/yyyy').format(_fechaLlegada!);
    _fechaSalidaController.text = DateFormat('dd/MM/yyyy').format(_fechaSalida!);
  }

  @override
  void dispose() {
    _ciudadController.dispose();
    _fechaLlegadaController.dispose();
    _fechaSalidaController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isCheckIn}) async {
    final now = DateTime.now();
    final initial = isCheckIn
        ? (_fechaLlegada ?? now)
        : (_fechaSalida ?? (_fechaLlegada?.add(const Duration(days: 1)) ?? now.add(const Duration(days: 1))));

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          _fechaLlegada = picked;
          _fechaLlegadaController.text = DateFormat('dd/MM/yyyy').format(picked);
          if (_fechaSalida != null && _fechaSalida!.isBefore(picked)) {
            _fechaSalida = picked.add(const Duration(days: 1));
            _fechaSalidaController.text = DateFormat('dd/MM/yyyy').format(_fechaSalida!);
          }
        } else {
          _fechaSalida = picked;
          _fechaSalidaController.text = DateFormat('dd/MM/yyyy').format(picked);
        }
      });
    }
  }

  Future<void> _executeSimpleSearch() async {
    if (!_formKey.currentState!.validate()) return;

    final filter = SearchFilterModel(
      ciudad: _ciudadController.text.trim(),
      fechaLlegada: _fechaLlegada,
      fechaSalida: _fechaSalida,
      huespedes: _huespedes,
    );

    final placesProvider = Provider.of<PlacesProvider>(context, listen: false);
    await placesProvider.search(filter);

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SearchResultsScreen(
          filter: filter,
          title: 'Resultados en ${_ciudadController.text.trim()}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final placesProvider = Provider.of<PlacesProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.home_work_rounded, color: AppTheme.primary, size: 24),
            const SizedBox(width: 8),
            Text(
              user != null ? 'Hola, ${user.nombre.split(' ').first}' : 'Airbnb',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HostHomeScreen()),
              );
            },
            icon: const Icon(Icons.apartment_rounded, size: 16, color: AppTheme.primary),
            label: const Text('Modo Anfitrión', style: TextStyle(color: AppTheme.primary, fontSize: 12)),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Configuración Servidor',
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => const ServerConfigDialog(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Cerrar Sesión',
            onPressed: () async {
              final navigator = Navigator.of(context);
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Cerrar Sesión'),
                  content: const Text('¿Estás seguro de que deseas cerrar tu sesión?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancelar'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Salir'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await authProvider.logout();
                navigator.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Banner de estado de conexión si es necesario
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, size: 18, color: Colors.blue),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Conectado al API. Si localtunnel está inactivo, opera con respaldo de datos.',
                      style: TextStyle(fontSize: 12, color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ),

            // Tarjeta Principal del Buscador (según wireframe pág. 4)
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Encuentra un lugar para quedarte',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Campo Ciudad (con icono de lupa como en wireframe)
                      CustomTextField(
                        controller: _ciudadController,
                        label: 'Ingrese la Ciudad',
                        hint: '¿A dónde quieres ir? Ej. Santa Cruz',
                        prefixIcon: Icons.search,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Por favor ingresa una ciudad';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Fechas de Llegada y Salida
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: _fechaLlegadaController,
                              label: 'Fecha de llegada',
                              hint: 'dd/mm/aaaa',
                              prefixIcon: Icons.calendar_today_outlined,
                              readOnly: true,
                              onTap: () => _pickDate(isCheckIn: true),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: CustomTextField(
                              controller: _fechaSalidaController,
                              label: 'Fecha de salida',
                              hint: 'dd/mm/aaaa',
                              prefixIcon: Icons.event_available_outlined,
                              readOnly: true,
                              onTap: () => _pickDate(isCheckIn: false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Cantidad de Huéspedes
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: CounterSelector(
                          title: 'Cantidad de huéspedes',
                          subtitle: '¿Cuántas personas van?',
                          value: _huespedes,
                          min: 1,
                          max: 16,
                          onChanged: (val) {
                            setState(() => _huespedes = val);
                          },
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Botón Buscar
                      ElevatedButton.icon(
                        onPressed: placesProvider.isLoading ? null : _executeSimpleSearch,
                        icon: placesProvider.isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.search, size: 20),
                        label: const Text(
                          'Buscar',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Botón Búsqueda Avanzada
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AdvancedSearchScreen(
                                initialFilter: SearchFilterModel(
                                  ciudad: _ciudadController.text.trim(),
                                  fechaLlegada: _fechaLlegada,
                                  fechaSalida: _fechaSalida,
                                  huespedes: _huespedes,
                                ),
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.tune, size: 18, color: AppTheme.primary),
                        label: const Text('Búsqueda Avanzada'),
                      ),
                      const SizedBox(height: 10),

                      // Botón Ver Reservas (especificado en pág. 1 y 4)
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ClientReservationsScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.bookmark_outline, size: 18, color: AppTheme.secondary),
                        label: const Text('Ver Reservas'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Ciudades Populares (accesos directos útiles)
            const Text(
              'Destinos Populares',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildCityChip('Santa Cruz'),
                  _buildCityChip('La Paz'),
                  _buildCityChip('Cochabamba'),
                  _buildCityChip('Sucre'),
                  _buildCityChip('Tarija'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Alojamientos Destacados
            const Text(
              'Alojamientos Destacados',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 14),

            // Lista de alojamientos sugeridos
            ...PlacesService.mockPlaces.map((place) {
              return PlaceCard(
                place: place,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PlaceDetailScreen(
                        place: place,
                        filter: SearchFilterModel(
                          ciudad: place.ciudad,
                          fechaLlegada: _fechaLlegada,
                          fechaSalida: _fechaSalida,
                          huespedes: _huespedes,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCityChip(String city) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: const Icon(Icons.place, size: 16, color: AppTheme.primary),
        label: Text(city),
        backgroundColor: Colors.white,
        side: const BorderSide(color: AppTheme.border),
        onPressed: () {
          setState(() {
            _ciudadController.text = city;
          });
        },
      ),
    );
  }
}
