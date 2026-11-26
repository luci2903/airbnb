import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_theme.dart';
import '../../models/place_model.dart';
import '../../models/search_filter_model.dart';
import '../../services/places_service.dart';
import 'confirm_reservation_screen.dart';
import 'mock_map_view_screen.dart';

class PlaceDetailScreen extends StatefulWidget {
  final PlaceModel place;
  final SearchFilterModel? filter;

  const PlaceDetailScreen({
    super.key,
    required this.place,
    this.filter,
  });

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  late PlaceModel _place;
  late String _currentSelectedPhoto;
  late List<String> _photos;
  bool _isLoadingDetails = false;

  @override
  void initState() {
    super.initState();
    _place = widget.place;
    _photos = _place.todasLasFotos;
    _currentSelectedPhoto = _photos.first;

    // Obtener detalles completos desde el API (GET /lugares/:id) si está disponible
    if (_place.id != null) {
      _fetchFullDetails();
    }
  }

  Future<void> _fetchFullDetails() async {
    setState(() => _isLoadingDetails = true);
    final service = PlacesService();
    final res = await service.getLugarById(_place.id!);
    if (!mounted) return;
    setState(() {
      _isLoadingDetails = false;
      if (res.isSuccess && res.data != null) {
        _place = res.data!;
        if (_place.fotos.isNotEmpty) {
          _photos = _place.todasLasFotos;
          if (!_photos.contains(_currentSelectedPhoto)) {
            _currentSelectedPhoto = _photos.first;
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final int selectedIndex = _photos.indexOf(_currentSelectedPhoto);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _place.nombre,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Compartir',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Enlace copiado al portapapeles'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==========================================
            // 1. FOTOGRAFÍA PRINCIPAL MÁS GRANDE
            // ==========================================
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Image.network(
                      _currentSelectedPhoto,
                      key: ValueKey<String>(_currentSelectedPhoto),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      errorBuilder: (context, error, stackTrace) {
                        return Image.network(
                          _place.fotoFallback,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, st) => Container(
                            color: Colors.grey.shade200,
                            alignment: Alignment.center,
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.home_work_outlined, size: 54, color: Colors.grey),
                                SizedBox(height: 8),
                                Text(
                                  'Fotografía no disponible',
                                  style: TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: Colors.grey.shade100,
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Indicador de foto actual (ej. Foto 1 de 4)
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${selectedIndex >= 0 ? selectedIndex + 1 : 1} / ${_photos.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                // Badge de ciudad
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on, color: Colors.white, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          _place.ciudad,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // ==========================================
            // 2. FOTOS PEQUEÑAS DEBAJO (MINIATURAS)
            // "Al hacer click en una foto pequeña, se deberá mostrar más grande"
            // ==========================================
            Container(
              height: 88,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              color: Colors.grey.shade100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _photos.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final photoUrl = _photos[index];
                  final isSelected = photoUrl == _currentSelectedPhoto;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _currentSelectedPhoto = photoUrl;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: isSelected ? 92 : 82,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? AppTheme.primary : Colors.transparent,
                          width: isSelected ? 3.0 : 1.0,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppTheme.primary.withValues(alpha: 0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            photoUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              color: Colors.grey.shade300,
                              child: const Icon(Icons.image, size: 24, color: Colors.grey),
                            ),
                          ),
                          if (isSelected)
                            Container(
                              color: Colors.black.withValues(alpha: 0.1),
                              alignment: Alignment.topRight,
                              padding: const EdgeInsets.all(4),
                              child: const Icon(
                                Icons.check_circle,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            if (_isLoadingDetails)
              const LinearProgressIndicator(minHeight: 2),

            // ==========================================
            // 3. INFORMACIÓN DETALLADA DEL ALOJAMIENTO
            // ==========================================
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nombre del lugar
                  Text(
                    _place.nombre,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Ciudad y Anfitrión
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: AppTheme.primary),
                      const SizedBox(width: 4),
                      Text(
                        _place.ciudad,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.person_pin, size: 16, color: AppTheme.secondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Anfitrión: ${_place.anfitrionNombre ?? "Juan Ramirez"}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),

                  // Tarjetas de Métricas: Personas, Camas, Baños, Habitaciones
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildFeatureItem(Icons.people_alt_outlined, '${_place.cantidadPersonas}', 'Personas'),
                        _buildFeatureItem(Icons.meeting_room_outlined, '${_place.cantidadHabitaciones}', 'Habitaciones'),
                        _buildFeatureItem(Icons.bed_outlined, '${_place.cantidadCamas}', 'Camas'),
                        _buildFeatureItem(Icons.bathtub_outlined, '${_place.cantidadBanos}', 'Baños'),
                      ],
                    ),
                  ),
                  const Divider(),
                  const SizedBox(height: 12),

                  // Descripción
                  const Text(
                    'Descripción',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _place.descripcion,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),

                  // Servicios del lugar: Wi-Fi y Parqueo
                  const Text(
                    'Servicios y Comodidades',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Wi-Fi
                  _buildServiceTile(
                    icon: Icons.wifi,
                    title: _place.tieneWifi ? 'Tiene Wi-fi' : 'No tiene Wi-fi',
                    subtitle: _place.tieneWifi
                        ? 'Internet inalámbrico de alta velocidad disponible'
                        : 'Este alojamiento no cuenta con conexión Wi-fi',
                    available: _place.tieneWifi,
                  ),
                  const SizedBox(height: 10),

                  // Parqueo
                  _buildServiceTile(
                    icon: Icons.directions_car_outlined,
                    title: _place.tieneParqueo
                        ? 'Parqueo: Para ${_place.vehiculosParqueo > 0 ? _place.vehiculosParqueo : 1} vehículo(s)'
                        : 'No tiene parqueo',
                    subtitle: _place.tieneParqueo
                        ? 'Estacionamiento seguro en las instalaciones'
                        : 'No se dispone de estacionamiento en el lugar',
                    available: _place.tieneParqueo,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),

                  // Reglas y costos adicionales
                  const Text(
                    'Tarifas y Gastos Adicionales',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Precio por noche:', style: TextStyle(color: AppTheme.textSecondary)),
                      Text(
                        '\$${_place.precioNoche.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Gasto de limpieza estimado:', style: TextStyle(color: AppTheme.textSecondary)),
                      Text(
                        '\$${_place.costoLimpieza.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Cobro por el servicio:', style: TextStyle(color: AppTheme.textSecondary)),
                      Text('\$15', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),

                  // Sección Ubicación en el mapa
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Ubicación en el mapa',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MockMapViewScreen(
                                places: [_place],
                                filter: widget.filter,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.fullscreen, size: 18),
                        label: const Text('Ampliar mapa'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_place.ciudad}, Bolivia',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      height: 190,
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: LatLng(
                            (_place.latitud != null && _place.latitud != 0.0)
                                ? _place.latitud!
                                : -17.7833,
                            (_place.longitud != null && _place.longitud != 0.0)
                                ? _place.longitud!
                                : -63.1821,
                          ),
                          initialZoom: 14.0,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: ApiConstants.googleMapsTileUrl,
                            fallbackUrl: ApiConstants.openStreetMapTileUrl,
                            userAgentPackageName: 'com.example.airbnb',
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: LatLng(
                                  (_place.latitud != null && _place.latitud != 0.0)
                                      ? _place.latitud!
                                      : -17.7833,
                                  (_place.longitud != null && _place.longitud != 0.0)
                                      ? _place.longitud!
                                      : -63.1821,
                                ),
                                width: 90,
                                height: 42,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppTheme.textPrimary,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: const [
                                      BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2)),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.home, color: Colors.white, size: 14),
                                      const SizedBox(width: 4),
                                      Text(
                                        '\$${_place.precioNoche.toStringAsFixed(0)}',
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),

      // ==========================================
      // 4. BARRA INFERIOR CON BOTÓN "RESERVAR"
      // ==========================================
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '\$${_place.precioNoche.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const TextSpan(
                          text: ' / noche',
                          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Total con tarifas al reservar',
                    style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ConfirmReservationScreen(
                        place: _place,
                        filter: widget.filter ?? SearchFilterModel(),
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Reservar',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 24, color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _buildServiceTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool available,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: available ? Colors.white : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: available ? AppTheme.border : Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: available ? AppTheme.primary.withValues(alpha: 0.1) : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 22,
              color: available ? AppTheme.primary : Colors.grey,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: available ? AppTheme.textPrimary : Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          Icon(
            available ? Icons.check_circle : Icons.cancel_outlined,
            size: 20,
            color: available ? AppTheme.success : Colors.grey,
          ),
        ],
      ),
    );
  }
}
