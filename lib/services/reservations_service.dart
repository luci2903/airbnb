import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../models/reservation_model.dart';
import 'api_service.dart';

class ReservationsService {
  final ApiService _apiService = ApiService();
  static const String _localReservationsKey = 'airbnb_local_reservations';

  // Lista en memoria para reservas añadidas durante la sesión
  static final List<ReservationModel> _inMemoryReservations = [];

  // Crear una nueva reserva (POST /reservas)
  Future<ApiResponse<ReservationModel>> crearReserva(ReservationModel reserva) async {
    final body = reserva.toJson();
    final response = await _apiService.post(ApiConstants.reservas, body);

    // Guardar siempre copia local para que se refleje inmediatamente en "Mis Reservas"
    final reservaFinal = reserva.id == null
        ? ReservationModel(
            id: DateTime.now().millisecondsSinceEpoch % 10000,
            idLugar: reserva.idLugar,
            idCliente: reserva.idCliente,
            lugarNombre: reserva.lugarNombre,
            primeraFoto: reserva.primeraFoto,
            ciudad: reserva.ciudad,
            noches: reserva.noches,
            fechaLlegada: reserva.fechaLlegada,
            fechaSalida: reserva.fechaSalida,
            anfitrionNombre: reserva.anfitrionNombre,
            huespedes: reserva.huespedes,
            precioNoche: reserva.precioNoche,
            costoLimpieza: reserva.costoLimpieza,
            cobroServicio: reserva.cobroServicio,
            precioTotal: reserva.precioTotal,
            estado: 'Confirmada',
          )
        : reserva;

    await _guardarReservaLocal(reservaFinal);

    if (response.isSuccess) {
      if (response.data is Map<String, dynamic>) {
        try {
          return ApiResponse.success(ReservationModel.fromJson(response.data as Map<String, dynamic>));
        } catch (_) {}
      }
      return ApiResponse.success(reservaFinal);
    } else {
      // Si el túnel está caído pero el modo fallback está activo
      if (ApiConstants.useMockFallbackNotifier.value &&
          (response.statusCode == 503 || response.statusCode == null)) {
        return ApiResponse.success(reservaFinal);
      }
      return ApiResponse.error(response.errorMessage ?? 'Error al enviar la reserva');
    }
  }

  // Obtener reservas de un cliente (GET /reservas/cliente/:id)
  Future<ApiResponse<List<ReservationModel>>> obtenerReservasCliente(int idCliente) async {
    final response = await _apiService.get(ApiConstants.reservasCliente(idCliente));

    final List<ReservationModel> locales = await _cargarReservasLocales();

    if (response.isSuccess && response.data != null) {
      final List<ReservationModel> remotas = _parseReservationsList(response.data);
      // Combinar remotas y locales sin duplicados
      final Set<int?> ids = remotas.map((r) => r.id).toSet();
      final List<ReservationModel> combinadas = [...remotas];
      for (var l in locales) {
        if (!ids.contains(l.id)) {
          combinadas.insert(0, l);
        }
      }
      return ApiResponse.success(combinadas);
    } else {
      // Fallback si el servidor está caído
      if (ApiConstants.useMockFallbackNotifier.value) {
        final mockList = _getMockReservations();
        final Set<int?> ids = mockList.map((r) => r.id).toSet();
        final List<ReservationModel> combinadas = [...locales];
        for (var m in mockList) {
          if (!ids.contains(m.id)) {
            combinadas.add(m);
          }
        }
        return ApiResponse.success(combinadas);
      }
      return ApiResponse.error(response.errorMessage ?? 'Error al obtener las reservas');
    }
  }

  List<ReservationModel> _parseReservationsList(dynamic data) {
    List<ReservationModel> results = [];
    if (data is List) {
      for (var item in data) {
        if (item is Map<String, dynamic>) {
          results.add(ReservationModel.fromJson(item));
        }
      }
    } else if (data is Map<String, dynamic>) {
      final list = data['reservas'] ?? data['data'] ?? data['results'];
      if (list is List) {
        for (var item in list) {
          if (item is Map<String, dynamic>) {
            results.add(ReservationModel.fromJson(item));
          }
        }
      }
    }
    return results;
  }

  Future<void> _guardarReservaLocal(ReservationModel reserva) async {
    _inMemoryReservations.insert(0, reserva);
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> list = prefs.getStringList(_localReservationsKey) ?? [];
      list.insert(0, jsonEncode(reserva.toJson()));
      await prefs.setStringList(_localReservationsKey, list);
    } catch (_) {}
  }

  Future<List<ReservationModel>> _cargarReservasLocales() async {
    List<ReservationModel> list = [..._inMemoryReservations];
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = prefs.getStringList(_localReservationsKey) ?? [];
      final Set<int?> ids = list.map((r) => r.id).toSet();
      for (var str in rawList) {
        final decoded = jsonDecode(str);
        final r = ReservationModel.fromJson(decoded);
        if (!ids.contains(r.id)) {
          list.add(r);
          ids.add(r.id);
        }
      }
    } catch (_) {}
    return list;
  }

  List<ReservationModel> _getMockReservations() {
    return [
      ReservationModel(
        id: 101,
        idLugar: 1,
        idCliente: 1,
        lugarNombre: 'Moderno Loft Equipetrol con Vista',
        primeraFoto: 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=900&auto=format&fit=crop&q=80',
        ciudad: 'Santa Cruz',
        noches: 5,
        fechaLlegada: '04/11/2026',
        fechaSalida: '10/11/2026',
        anfitrionNombre: 'Juan Ramirez',
        huespedes: 4,
        precioNoche: 50.0,
        costoLimpieza: 30.0,
        cobroServicio: 15.0,
        precioTotal: 295.0,
        estado: 'Confirmada',
      ),
      ReservationModel(
        id: 102,
        idLugar: 2,
        idCliente: 1,
        lugarNombre: 'Suite de Lujo en Calacoto - Zona Sur',
        primeraFoto: 'https://images.unsplash.com/photo-1502005229762-ee1b2da97e06?w=900&auto=format&fit=crop&q=80',
        ciudad: 'La Paz',
        noches: 3,
        fechaLlegada: '15/11/2026',
        fechaSalida: '18/11/2026',
        anfitrionNombre: 'Ana María Gutierrez',
        huespedes: 2,
        precioNoche: 55.0,
        costoLimpieza: 20.0,
        cobroServicio: 15.0,
        precioTotal: 200.0,
        estado: 'Completada',
      ),
    ];
  }
}
