import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../models/place_model.dart';
import '../../models/reservation_model.dart';
import '../../services/places_service.dart';

class HostPlaceReservationsScreen extends StatefulWidget {
  final PlaceModel place;

  const HostPlaceReservationsScreen({
    super.key,
    required this.place,
  });

  @override
  State<HostPlaceReservationsScreen> createState() => _HostPlaceReservationsScreenState();
}

class _HostPlaceReservationsScreenState extends State<HostPlaceReservationsScreen> {
  bool _isLoading = true;
  List<ReservationModel> _reservations = [];
  final PlacesService _placesService = PlacesService();

  @override
  void initState() {
    super.initState();
    _fetchReservations();
  }

  Future<void> _fetchReservations() async {
    setState(() => _isLoading = true);
    final placeId = widget.place.id ?? 1;

    // Llamada a GET /reservas/lugar/:id
    final res = await _placesService.getReservasPorLugar(placeId);

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (res.isSuccess && res.data != null) {
          _reservations = res.data!;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Reservas de "${widget.place.nombre}"'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
            onPressed: _fetchReservations,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Cargando reservas del alojamiento...', style: TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
            )
          : _reservations.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.calendar_month_outlined,
                            size: 64,
                            color: AppTheme.secondary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'No hay reservas registradas',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Cuando los clientes reserven "${widget.place.nombre}", aparecerán en esta lista.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchReservations,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _reservations.length,
                    itemBuilder: (context, index) {
                      final r = _reservations[index];

                      // Formato de tarjeta según diagrama Página 5:
                      // [Foto]
                      // 5 Noches
                      // Inicio de 04/11/2024
                      // Fin de 10/11/2024
                      // Cliente Juan David 290 $
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Primera foto del lugar
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  r.primeraFoto.isNotEmpty ? r.primeraFoto : widget.place.primeraFoto,
                                  width: 100,
                                  height: 110,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    width: 100,
                                    height: 110,
                                    color: Colors.grey.shade200,
                                    child: const Icon(Icons.home_work, color: Colors.grey, size: 36),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),

                              // Datos especificados en el documento
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Cantidad de noches
                                    Text(
                                      '${r.noches} Noches',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),

                                    // Fecha de llegada (Inicio de ...)
                                    Text(
                                      'Inicio de ${r.fechaLlegada}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),

                                    // Fecha de salida (Fin de ...)
                                    Text(
                                      'Fin de ${r.fechaSalida}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 8),

                                    // Nombre del cliente y precio total
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            r.anfitrionNombre.isNotEmpty ? r.anfitrionNombre : 'Cliente Juan David',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppTheme.textPrimary,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Text(
                                          '${r.precioTotal.toStringAsFixed(0)} \$',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
