import 'package:flutter/material.dart';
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
  final TransformationController _transformController = TransformationController();

  @override
  void initState() {
    super.initState();
    if (widget.places.isNotEmpty) {
      _selectedPlace = widget.places.first;
    }
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _zoomIn() {
    final matrix = _transformController.value.clone()..scaleByDouble(1.2, 1.2, 1.0, 1.0);
    _transformController.value = matrix;
  }

  void _zoomOut() {
    final matrix = _transformController.value.clone()..scaleByDouble(0.8, 0.8, 1.0, 1.0);
    _transformController.value = matrix;
  }

  @override
  Widget build(BuildContext context) {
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
            icon: const Icon(Icons.view_list_rounded),
            tooltip: 'Vista de lista',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Stack(
        children: [
          // ==========================================
          // MAPA INTERACTIVO (ZOOM Y DESPLAZAMIENTO)
          // ==========================================
          InteractiveViewer(
            transformationController: _transformController,
            boundaryMargin: const EdgeInsets.all(200),
            minScale: 0.6,
            maxScale: 2.5,
            child: SizedBox(
              width: 1000,
              height: 1000,
              child: Stack(
                children: [
                  // Lienzo gráfico del mapa (calles, ríos, manzanas, parques)
                  CustomPaint(
                    size: const Size(1000, 1000),
                    painter: _MapCanvasPainter(),
                  ),

                  // Marcadores de precios sobre el mapa
                  ...widget.places.asMap().entries.map((entry) {
                    final index = entry.key;
                    final place = entry.value;

                    // Coordenadas simuladas sobre la cuadrícula del mapa
                    final double left = 120.0 + (index % 3) * 240.0 + (index.isEven ? 40 : -30);
                    final double top = 160.0 + (index ~/ 3) * 220.0 + (index * 35.0);
                    final bool isSelected = _selectedPlace?.id == place.id;

                    return Positioned(
                      left: left,
                      top: top,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedPlace = place;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.textPrimary : Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: isSelected ? 0.35 : 0.2),
                                blurRadius: isSelected ? 10 : 6,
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
                            children: [
                              Icon(
                                Icons.home_rounded,
                                size: 15,
                                color: isSelected ? Colors.white : AppTheme.primary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '\$${place.precioNoche.toStringAsFixed(0)}',
                                style: TextStyle(
                                  color: isSelected ? Colors.white : AppTheme.textPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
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
                            errorBuilder: (context, error, stackTrace) => Container(
                              width: 85,
                              height: 85,
                              color: Colors.grey.shade300,
                              child: const Icon(Icons.home, color: Colors.grey),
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

// Pintor gráfico de mapa con calles, parques y lago
class _MapCanvasPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Fondo de terreno
    final bgPaint = Paint()..color = const Color(0xFFF3EFE9);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final roadMajor = Paint()
      ..color = Colors.white
      ..strokeWidth = 24
      ..style = PaintingStyle.stroke;

    final roadMinor = Paint()
      ..color = const Color(0xFFEDE8E0)
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke;

    final parkPaint = Paint()
      ..color = const Color(0xFFC8E6C9)
      ..style = PaintingStyle.fill;

    final waterPaint = Paint()
      ..color = const Color(0xFFBBDEFB)
      ..style = PaintingStyle.fill;

    // Parques y zonas verdes
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(60, 100, 260, 180),
        const Radius.circular(20),
      ),
      parkPaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(580, 480, 300, 240),
        const Radius.circular(24),
      ),
      parkPaint,
    );

    // Lago / Río
    final riverPath = Path()
      ..moveTo(0, 450)
      ..cubicTo(250, 480, 380, 390, 600, 440)
      ..cubicTo(750, 480, 850, 430, 1000, 460)
      ..lineTo(1000, 520)
      ..cubicTo(850, 490, 750, 540, 600, 500)
      ..cubicTo(380, 450, 250, 540, 0, 510)
      ..close();
    canvas.drawPath(riverPath, waterPaint);

    // Calles principales
    canvas.drawLine(const Offset(0, 280), Offset(size.width, 280), roadMajor);
    canvas.drawLine(const Offset(0, 720), Offset(size.width, 720), roadMajor);
    canvas.drawLine(const Offset(350, 0), Offset(350, size.height), roadMajor);
    canvas.drawLine(const Offset(700, 0), Offset(700, size.height), roadMajor);

    // Calles secundarias
    canvas.drawLine(const Offset(0, 140), Offset(size.width, 140), roadMinor);
    canvas.drawLine(const Offset(0, 580), Offset(size.width, 580), roadMinor);
    canvas.drawLine(const Offset(0, 860), Offset(size.width, 860), roadMinor);
    canvas.drawLine(const Offset(160, 0), Offset(160, size.height), roadMinor);
    canvas.drawLine(const Offset(520, 0), Offset(520, size.height), roadMinor);
    canvas.drawLine(const Offset(860, 0), Offset(860, size.height), roadMinor);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
