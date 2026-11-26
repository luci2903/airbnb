import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_theme.dart';
import '../../models/place_model.dart';
import '../../models/search_filter_model.dart';
import 'place_detail_screen.dart';

class MockMapViewScreen extends StatefulWidget {
  final List<PlaceModel> places;
  final SearchFilterModel? filter;

  const MockMapViewScreen({
    super.key,
    required this.places,
    this.filter,
  });

  @override
  State<MockMapViewScreen> createState() => _MockMapViewScreenState();
}

class _MockMapViewScreenState extends State<MockMapViewScreen> {
  PlaceModel? _selectedPlace;
  final MapController _mapController = MapController();
  bool _isSatellite = false;

  static const Map<String, LatLng> _cityCoordinates = {
    'santa cruz': LatLng(-17.7833, -63.1821),
    'santa cruz de la sierra': LatLng(-17.7833, -63.1821),
    'samaipata': LatLng(-18.1789, -63.8741),
    'la paz': LatLng(-16.5000, -68.1500),
    'cochabamba': LatLng(-17.3895, -66.1568),
    'sucre': LatLng(-19.0431, -65.2592),
    'tarija': LatLng(-21.5355, -64.7296),
    'trinidad': LatLng(-14.8313, -64.9074),
    'montero': LatLng(-17.3901, -63.2907),
    'warnes': LatLng(-17.5379, -63.1722),
  };

  @override
  void initState() {
    super.initState();
    if (widget.places.isNotEmpty) {
      _selectedPlace = widget.places.first;
    }
  }

  LatLng _getInitialCenter() {
    // 1. Si hay un alojamiento seleccionado con coordenadas válidas
    if (_selectedPlace != null &&
        _selectedPlace!.latitud != null &&
        _selectedPlace!.longitud != null &&
        _selectedPlace!.latitud != 0.0 &&
        _selectedPlace!.longitud != 0.0) {
      return LatLng(_selectedPlace!.latitud!, _selectedPlace!.longitud!);
    }

    // 2. Si hay algún alojamiento en la lista con coordenadas válidas
    for (final p in widget.places) {
      if (p.latitud != null &&
          p.longitud != null &&
          p.latitud != 0.0 &&
          p.longitud != 0.0) {
        return LatLng(p.latitud!, p.longitud!);
      }
    }

    // 3. Si se filtró por ciudad, centrar en esa ciudad
    final cityQuery = (widget.filter?.ciudad ?? '').trim().toLowerCase();
    for (final entry in _cityCoordinates.entries) {
      if (cityQuery.contains(entry.key) || entry.key.contains(cityQuery)) {
        return entry.value;
      }
    }

    // 4. Por defecto Santa Cruz
    return const LatLng(-17.7833, -63.1821);
  }

  void _zoomIn() {
    final currentZoom = _mapController.camera.zoom;
    _mapController.move(
      _mapController.camera.center,
      (currentZoom + 1.0).clamp(3.0, 18.0),
    );
  }

  void _zoomOut() {
    final currentZoom = _mapController.camera.zoom;
    _mapController.move(
      _mapController.camera.center,
      (currentZoom - 1.0).clamp(3.0, 18.0),
    );
  }

  LatLng _getPlaceLatLng(PlaceModel place, int index) {
    double lat = place.latitud ?? 0.0;
    double lng = place.longitud ?? 0.0;

    // Si no tiene coordenadas válidas, buscar por la ciudad del alojamiento
    if (lat == 0.0 && lng == 0.0) {
      final cityNorm = place.ciudad.toLowerCase().trim();
      for (final entry in _cityCoordinates.entries) {
        if (cityNorm.contains(entry.key) || entry.key.contains(cityNorm)) {
          lat = entry.value.latitude;
          lng = entry.value.longitude;
          break;
        }
      }
      if (lat == 0.0 && lng == 0.0) {
        lat = -17.7833;
        lng = -63.1821;
      }
    }

    // Pequeño desplazamiento determinista para evitar superposición total de marcadores con misma coordenada
    final offsetLat = ((index % 5) - 2) * 0.00045;
    final offsetLng = (((index ~/ 5) % 5) - 2) * 0.00045;

    return LatLng(lat + offsetLat, lng + offsetLng);
  }

  @override
  Widget build(BuildContext context) {
    final initialCenter = _getInitialCenter();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.filter?.ciudad.isNotEmpty == true
              ? 'Mapa de ${widget.filter!.ciudad}'
              : 'Vista de Mapa',
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Volver',
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(_isSatellite ? Icons.map_outlined : Icons.satellite_alt_outlined),
            tooltip: _isSatellite ? 'Ver Mapa Normal' : 'Ver Satélite (Google Maps)',
            onPressed: () {
              setState(() {
                _isSatellite = !_isSatellite;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.view_list_rounded),
            tooltip: 'Vista de lista',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Stack(
        children: [
          // ==========================================
          // MAPA INTERACTIVO GOOGLE MAPS (CON FALLBACK OPENSTREETMAP)
          // ==========================================
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: initialCenter,
              initialZoom: 13.5,
              minZoom: 3.0,
              maxZoom: 18.0,
            ),
            children: [
              TileLayer(
                urlTemplate: _isSatellite
                    ? ApiConstants.googleMapsSatelliteUrl
                    : ApiConstants.googleMapsTileUrl,
                fallbackUrl: ApiConstants.openStreetMapTileUrl,
                userAgentPackageName: 'com.example.airbnb',
              ),
              MarkerLayer(
                markers: widget.places.asMap().entries.map((entry) {
                  final index = entry.key;
                  final place = entry.value;
                  final point = _getPlaceLatLng(place, index);
                  final isSelected = _selectedPlace?.id == place.id;

                  return Marker(
                    point: point,
                    width: 95,
                    height: 44,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedPlace = place;
                        });
                        _mapController.move(point, _mapController.camera.zoom);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? AppTheme.textPrimary : Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isSelected ? 0.35 : 0.2),
                              blurRadius: isSelected ? 10 : 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                          border: Border.all(
                            color: isSelected ? AppTheme.primary : Colors.grey.shade400,
                            width: isSelected ? 2.5 : 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.home_rounded,
                              size: 15,
                              color: isSelected ? Colors.white : AppTheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                '\$${place.precioNoche.toStringAsFixed(0)}',
                                style: TextStyle(
                                  color: isSelected ? Colors.white : AppTheme.textPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          // ==========================================
          // BANNER SI NO HAY ALOJAMIENTOS EN LA LISTA
          // ==========================================
          if (widget.places.isEmpty)
            Positioned(
              top: 16,
              left: 20,
              right: 20,
              child: Card(
                color: Colors.white.withValues(alpha: 0.95),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: AppTheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.filter?.ciudad.isNotEmpty == true
                              ? 'No hay alojamientos registrados en ${widget.filter!.ciudad}.'
                              : 'No hay alojamientos para mostrar en el mapa.',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ==========================================
          // CONTROLES FLOTANTES DE ZOOM (+ / -)
          // ==========================================
          Positioned(
            top: 20,
            right: 16,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'zoom_in',
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.textPrimary,
                  onPressed: _zoomIn,
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'zoom_out',
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.textPrimary,
                  onPressed: _zoomOut,
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),

          // ==========================================
          // TARJETA INFERIOR DEL ALOJAMIENTO SELECCIONADO
          // ==========================================
          if (_selectedPlace != null)
            Positioned(
              bottom: 84,
              left: 16,
              right: 16,
              child: Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlaceDetailScreen(
                          place: _selectedPlace!,
                          filter: widget.filter,
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            _selectedPlace!.primeraFoto,
                            width: 85,
                            height: 85,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Image.network(
                              _selectedPlace!.fotoFallback,
                              width: 85,
                              height: 85,
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, st) => Container(
                                width: 85,
                                height: 85,
                                color: Colors.grey.shade300,
                                child: const Icon(Icons.home, color: Colors.grey),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _selectedPlace!.nombre,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_selectedPlace!.ciudad} • ${_selectedPlace!.cantidadPersonas} personas • ${_selectedPlace!.cantidadHabitaciones} hab.',
                                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '\$${_selectedPlace!.precioNoche.toStringAsFixed(0)} / noche',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primary,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const Row(
                                    children: [
                                      Text(
                                        'Ver detalles',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.secondary,
                                        ),
                                      ),
                                      Icon(Icons.chevron_right, size: 16, color: AppTheme.secondary),
                                    ],
                                  ),
                                ],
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

          // ==========================================
          // BOTÓN FLOTANTE "VISTA DE LISTA"
          // Requisito específico: "Cuando se muestra el mapa, hay la opción para poder volver a la lista con un botón que dice 'Vista de lista'."
          // ==========================================
          Positioned(
            bottom: 22,
            left: 0,
            right: 0,
            child: Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context); // Vuelve a la vista de lista
                },
                icon: const Icon(Icons.format_list_bulleted, size: 18),
                label: const Text('Vista de lista'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.textPrimary,
                  foregroundColor: Colors.white,
                  elevation: 6,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
