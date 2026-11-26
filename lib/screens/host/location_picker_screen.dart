import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_theme.dart';

class LocationPickerResult {
  final double latitud;
  final double longitud;
  final String ciudad;

  LocationPickerResult({
    required this.latitud,
    required this.longitud,
    required this.ciudad,
  });
}

class LocationPickerScreen extends StatefulWidget {
  final double initialLat;
  final double initialLng;
  final String initialCity;

  const LocationPickerScreen({
    super.key,
    this.initialLat = -17.7833,
    this.initialLng = -63.1821,
    this.initialCity = 'Santa Cruz',
  });

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  late double _currentLat;
  late double _currentLng;
  late String _currentCity;
  final MapController _mapController = MapController();

  final Map<String, LatLng> _ciudadesBolivia = {
    'Santa Cruz': const LatLng(-17.7833, -63.1821),
    'Samaipata': const LatLng(-18.1789, -63.8741),
    'La Paz': const LatLng(-16.5000, -68.1500),
    'Cochabamba': const LatLng(-17.3895, -66.1568),
    'Sucre': const LatLng(-19.0431, -65.2592),
    'Tarija': const LatLng(-21.5355, -64.7296),
  };

  @override
  void initState() {
    super.initState();
    _currentLat = widget.initialLat;
    _currentLng = widget.initialLng;
    _currentCity = widget.initialCity.isNotEmpty ? widget.initialCity : 'Santa Cruz';

    if (_ciudadesBolivia.containsKey(_currentCity)) {
      final point = _ciudadesBolivia[_currentCity]!;
      if (_currentLat == -17.7833 && _currentLng == -63.1821 && _currentCity != 'Santa Cruz') {
        _currentLat = point.latitude;
        _currentLng = point.longitude;
      }
    }
  }

  void _seleccionarCiudad(String ciudad) {
    if (_ciudadesBolivia.containsKey(ciudad)) {
      final point = _ciudadesBolivia[ciudad]!;
      setState(() {
        _currentCity = ciudad;
        _currentLat = point.latitude;
        _currentLng = point.longitude;
      });
      _mapController.move(point, 14.0);
    }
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

  @override
  Widget build(BuildContext context) {
    final initialPoint = LatLng(_currentLat, _currentLng);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ubicación en el Mapa'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(
                context,
                LocationPickerResult(
                  latitud: _currentLat,
                  longitud: _currentLng,
                  ciudad: _currentCity,
                ),
              );
            },
            icon: const Icon(Icons.check, color: AppTheme.primary),
            label: const Text(
              'Guardar',
              style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // ==========================================
          // MAPA INTERACTIVO REAL OPENSTREETMAP
          // ==========================================
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: initialPoint,
              initialZoom: 13.5,
              minZoom: 3.0,
              maxZoom: 18.0,
              onTap: (tapPosition, point) {
                setState(() {
                  _currentLat = point.latitude;
                  _currentLng = point.longitude;
                });
              },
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
                    point: LatLng(_currentLat, _currentLng),
                    width: 160,
                    height: 70,
                    alignment: Alignment.topCenter,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$_currentCity (Alojamiento)',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.location_on_rounded,
                          size: 42,
                          color: AppTheme.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          // ==========================================
          // BARRA SUPERIOR CON CHIPS DE CIUDADES
          // ==========================================
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Toca en el mapa para ubicar el alojamiento o elige ciudad:',
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _ciudadesBolivia.keys.map((ciudad) {
                        final isSelected = _currentCity == ciudad;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(ciudad),
                            selected: isSelected,
                            selectedColor: AppTheme.primary,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : AppTheme.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                            onSelected: (_) => _seleccionarCiudad(ciudad),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ==========================================
          // CONTROLES DE ZOOM (+ / -)
          // ==========================================
          Positioned(
            top: 100,
            right: 16,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'zoom_in_picker',
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.textPrimary,
                  onPressed: _zoomIn,
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'zoom_out_picker',
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.textPrimary,
                  onPressed: _zoomOut,
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),

          // ==========================================
          // PANEL INFERIOR CON COORDENADAS Y CONFIRMACIÓN
          // ==========================================
          Positioned(
            bottom: 20,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ciudad: $_currentCity',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Lat: ${_currentLat.toStringAsFixed(4)}, Long: ${_currentLng.toStringAsFixed(4)}',
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                      const Icon(Icons.pin_drop, color: AppTheme.primary, size: 28),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(
                          context,
                          LocationPickerResult(
                            latitud: _currentLat,
                            longitud: _currentLng,
                            ciudad: _currentCity,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Confirmar Ubicación',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                      ),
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
