import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../models/place_model.dart';
import '../../models/reservation_model.dart';
import '../../models/search_filter_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/reservations_service.dart';
import 'client_reservations_screen.dart';

class ConfirmReservationScreen extends StatefulWidget {
  final PlaceModel place;
  final SearchFilterModel filter;

  const ConfirmReservationScreen({
    super.key,
    required this.place,
    required this.filter,
  });

  @override
  State<ConfirmReservationScreen> createState() => _ConfirmReservationScreenState();
}

class _ConfirmReservationScreenState extends State<ConfirmReservationScreen> {
  bool _isSubmitting = false;
  late int _noches;
  late int _huespedes;
  final ReservationsService _reservationsService = ReservationsService();

  @override
  void initState() {
    super.initState();
    _noches = widget.filter.cantidadNoches > 0 ? widget.filter.cantidadNoches : 5;
    _huespedes = widget.filter.huespedes > 0 ? widget.filter.huespedes : 2;
  }

  @override
  Widget build(BuildContext context) {
    final place = widget.place;
    final filter = widget.filter;

    // ==========================================
    // CÁLCULOS ESPECIFICADOS EN EL DOCUMENTO
    // 1. Precio total de noches = noches * precioNoche
    // 2. Costo de limpieza
    // 3. Cobro por servicio ($15)
    // 4. Suma total de todos los gastos
    // ==========================================
    final double subtotalNoches = place.precioNoche * _noches;
    final double costoLimpieza = place.costoLimpieza;
    const double tarifaServicio = 15.0; // Tarifa de servicio especificada
    final double totalCalculado = subtotalNoches + costoLimpieza + tarifaServicio;

    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    final String fechaLlegadaTxt = filter.fechaLlegadaFormatted.isNotEmpty
        ? filter.fechaLlegadaFormatted
        : '04/11/2026';
    final String fechaSalidaTxt = filter.fechaSalidaFormatted.isNotEmpty
        ? filter.fechaSalidaFormatted
        : '10/11/2026';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmar Reserva'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ==========================================
            // TARJETA DE RESUMEN DEL ALOJAMIENTO
            // ==========================================
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        place.primeraFoto,
                        width: 95,
                        height: 95,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 95,
                          height: 95,
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.home_work, color: Colors.grey, size: 36),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            place.nombre,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 14, color: AppTheme.primary),
                              const SizedBox(width: 2),
                              Text(
                                place.ciudad,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Anfitrión: ${place.anfitrionNombre ?? "Juan Ramirez"}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${place.cantidadPersonas} personas • ${place.cantidadHabitaciones} hab. • ${place.cantidadCamas} camas',
                            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ==========================================
            // DETALLES DE LA ESTADÍA (FECHAS Y HUÉSPEDES)
            // ==========================================
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detalles del viaje',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    'Fechas seleccionadas',
                    '$fechaLlegadaTxt  →  $fechaSalidaTxt',
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Cantidad de noches', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline, size: 20),
                            onPressed: _noches > 1 ? () => setState(() => _noches--) : null,
                          ),
                          Text(
                            '$_noches noches',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline, size: 20),
                            onPressed: () => setState(() => _noches++),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  _buildDetailRow(
                    'Huéspedes',
                    '$_huespedes persona(s)',
                  ),
                  const Divider(height: 20),
                  _buildDetailRow(
                    'Cliente que reserva',
                    user?.nombre ?? 'Cliente Registrado',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ==========================================
            // DESGLOSE EXACTO DEL PRECIO (SE SEGÚN WIREFRAME PÁG. 4)
            // [ 5 Noches: 250 $ ]
            // [ 50 $ / noche ]
            // [ Costo de limpieza: 30 $ ]
            // [ Servicio: 15 $ ]
            // [ Total: 295 $ ]
            // ==========================================
            const Text(
              'Desglose del precio',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Noches y precio por noche
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$_noches Noches',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            '\$${place.precioNoche.toStringAsFixed(0)} / noche',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '\$${subtotalNoches.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Costo de limpieza
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Costo de limpieza',
                        style: TextStyle(fontSize: 14, color: AppTheme.textPrimary),
                      ),
                      Text(
                        '\$${costoLimpieza.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Cobro por el servicio ($15)
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Cobro por el servicio',
                        style: TextStyle(fontSize: 14, color: AppTheme.textPrimary),
                      ),
                      Text(
                        '\$15',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 28, thickness: 1.2),

                  // Total a pagar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total a pagar',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        '\$${totalCalculado.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ==========================================
            // BOTÓN "CONFIRMAR RESERVA" -> ENVIAR AL API
            // ==========================================
            ElevatedButton(
              onPressed: _isSubmitting ? null : () => _ejecutarConfirmacionReserva(totalCalculado, fechaLlegadaTxt, fechaSalidaTxt),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                    )
                  : const Text(
                      'Confirmar Reserva',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _ejecutarConfirmacionReserva(
    double totalCalculado,
    String fechaLlegadaTxt,
    String fechaSalidaTxt,
  ) async {
    setState(() => _isSubmitting = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    final reserva = ReservationModel(
      idLugar: widget.place.id ?? 1,
      idCliente: user?.id ?? 1,
      lugarNombre: widget.place.nombre,
      primeraFoto: widget.place.primeraFoto,
      ciudad: widget.place.ciudad,
      noches: _noches,
      fechaLlegada: fechaLlegadaTxt,
      fechaSalida: fechaSalidaTxt,
      anfitrionNombre: widget.place.anfitrionNombre ?? 'Juan Ramirez',
      huespedes: _huespedes,
      precioNoche: widget.place.precioNoche,
      costoLimpieza: widget.place.costoLimpieza,
      cobroServicio: 15.0,
      precioTotal: totalCalculado,
      estado: 'Confirmada',
    );

    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    // Enviar a la API POST /reservas
    final res = await _reservationsService.crearReserva(reserva);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res.isSuccess) {
      if (!context.mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: AppTheme.success, size: 28),
              SizedBox(width: 8),
              Text('¡Reserva Confirmada!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tu reserva en "${widget.place.nombre}" ha sido enviada con éxito.',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    _buildDialogRow('Noches:', '$_noches noches'),
                    const SizedBox(height: 4),
                    _buildDialogRow('Huéspedes:', '$_huespedes personas'),
                    const SizedBox(height: 4),
                    _buildDialogRow('Total pagado:', '\$${totalCalculado.toStringAsFixed(0)}'),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                navigator.pop(); // cierra pantalla de confirmación
                navigator.pop(); // cierra pantalla de detalles
              },
              child: const Text('Volver al inicio'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                navigator.pop();
                navigator.pop();
                navigator.push(
                  MaterialPageRoute(builder: (_) => const ClientReservationsScreen()),
                );
              },
              child: const Text('Ver mis Reservas'),
            ),
          ],
        ),
      );
    } else {
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(res.errorMessage ?? 'Error al enviar la reserva a la API'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildDialogRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
