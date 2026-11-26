import 'package:flutter/material.dart';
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
  Offset _pinOffset = const Offset(500, 500);
  final TransformationController _transformController = TransformationController();

  final Map<String, Map<String, dynamic>> _ciudadesBolivia = {
    'Santa Cruz': {'lat': -17.7833, 'lng': -63.1821, 'offset': const Offset(500, 500)},
    'La Paz': {'lat': -16.5000, 'lng': -68.1500, 'offset': const Offset(320, 360)},
    'Cochabamba': {'lat': -17.3895, 'lng': -66.1568, 'offset': const Offset(420, 480)},
    'Sucre': {'lat': -19.0431, 'lng': -65.2592, 'offset': const Offset(460, 620)},
    'Tarija': {'lat': -21.5355, 'lng': -64.7296, 'offset': const Offset(510, 780)},
  };

  @override
  void initState() {
    super.initState();
    _currentLat = widget.initialLat;
    _currentLng = widget.initialLng;
    _currentCity = widget.initialCity.isNotEmpty ? widget.initialCity : 'Santa Cruz';

    if (_ciudadesBolivia.containsKey(_currentCity)) {
      _pinOffset = _ciudadesBolivia[_currentCity]!['offset'] as Offset;
    }
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _seleccionarCiudad(String ciudad) {
    if (_ciudadesBolivia.containsKey(ciudad)) {
      setState(() {
        _currentCity = ciudad;
        _currentLat = _ciudadesBolivia[ciudad]!['lat'] as double;
        _currentLng = _ciudadesBolivia[ciudad]!['lng'] as double;
        _pinOffset = _ciudadesBolivia[ciudad]!['offset'] as Offset;
      });
    }
  }

  void _onMapTapped(TapUpDetails details) {
    setState(() {
      _pinOffset = details.localPosition;
      // Convertir offset relativo en latitud y longitud aproximadas
      _currentLat = -16.0 - (_pinOffset.dy / 1000.0) * 6.0;
      _currentLng = -68.5 + (_pinOffset.dx / 1000.0) * 6.0;
    });
  }

  @override
  Widget build(BuildContext context) {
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
          // MAPA INTERACTIVO PARA SELECCIONAR UBICACIÓN
          // ==========================================
          InteractiveViewer(
            transformationController: _transformController,
            boundaryMargin: const EdgeInsets.all(200),
            minScale: 0.6,
            maxScale: 2.5,
            child: SizedBox(
              width: 1000,
              height: 1000,
              child: GestureDetector(
                onTapUp: _onMapTapped,
                child: Stack(
                  children: [
                    CustomPaint(
                      size: const Size(1000, 1000),
                      painter: _InteractiveMapPainter(),
                    ),

                    // Marcador PIN en la ubicación seleccionada
                    Positioned(
                      left: _pinOffset.dx - 22,
                      top: _pinOffset.dy - 44,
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
                            size: 44,
                            color: AppTheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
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

class _InteractiveMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Fondo de terreno
    final bgPaint = Paint()..color = const Color(0xFFF1EDE6);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final roadMajor = Paint()
      ..color = Colors.white
      ..strokeWidth = 26
      ..style = PaintingStyle.stroke;

    final roadMinor = Paint()
      ..color = const Color(0xFFE2DDD5)
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke;

    final parkPaint = Paint()
      ..color = const Color(0xFFC8E6C9)
      ..style = PaintingStyle.fill;

    final waterPaint = Paint()
      ..color = const Color(0xFFBBDEFB)
      ..style = PaintingStyle.fill;

    // Parques y áreas verdes
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(80, 120, 240, 160), const Radius.circular(16)),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(620, 520, 280, 220), const Radius.circular(20)),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(200, 680, 220, 180), const Radius.circular(16)),
      parkPaint,
    );

    // Río / Lago
    final river = Path()
      ..moveTo(0, 480)
      ..cubicTo(260, 520, 420, 420, 640, 470)
      ..cubicTo(780, 500, 880, 440, 1000, 480)
      ..lineTo(1000, 540)
      ..cubicTo(880, 500, 780, 560, 640, 530)
      ..cubicTo(420, 480, 260, 580, 0, 540)
      ..close();
    canvas.drawPath(river, waterPaint);

    // Red de carreteras
    canvas.drawLine(const Offset(0, 300), Offset(size.width, 300), roadMajor);
    canvas.drawLine(const Offset(0, 750), Offset(size.width, 750), roadMajor);
    canvas.drawLine(const Offset(360, 0), Offset(360, size.height), roadMajor);
    canvas.drawLine(const Offset(720, 0), Offset(720, size.height), roadMajor);

    canvas.drawLine(const Offset(0, 150), Offset(size.width, 150), roadMinor);
    canvas.drawLine(const Offset(0, 600), Offset(size.width, 600), roadMinor);
    canvas.drawLine(const Offset(180, 0), Offset(180, size.height), roadMinor);
    canvas.drawLine(const Offset(540, 0), Offset(540, size.height), roadMinor);
    canvas.drawLine(const Offset(880, 0), Offset(880, size.height), roadMinor);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
