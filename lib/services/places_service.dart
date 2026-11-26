import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../models/place_model.dart';
import '../models/reservation_model.dart';
import '../models/search_filter_model.dart';
import 'api_service.dart';

class PlacesService {
  final ApiService _apiService = ApiService();
  static const String _hostPlacesKey = 'airbnb_host_saved_places';

  // Lista en memoria para alojamientos creados o editados por el arrendatario
  static final List<PlaceModel> _hostCustomPlaces = [];

  static String _normalizeText(String text) {
    var result = text.toLowerCase().trim();
    result = result
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n');
    return result;
  }

  // Búsqueda simple (POST /lugares/search)
  Future<ApiResponse<List<PlaceModel>>> searchLugares(SearchFilterModel filter) async {
    final body = filter.toSimpleSearchJson();
    final response = await _apiService.post(ApiConstants.lugaresSearch, body);
    final localPlaces = await _cargarLugaresLocales();

    if (response.isSuccess) {
      List<PlaceModel> places = _parsePlacesList(response.data);

      // Combinar los lugares creados por el arrendatario
      final Set<int?> ids = places.map((p) => p.id).toSet();
      for (final lp in localPlaces) {
        if (!ids.contains(lp.id)) {
          places.insert(0, lp);
        }
      }

      // El servidor retorna todos los lugares si no filtra en base de datos;
      // aseguramos filtrar client-side por la ciudad consultada para exactitud.
      if (filter.ciudad.trim().isNotEmpty) {
        final query = _normalizeText(filter.ciudad);
        final filtered = places.where((p) {
          final city = _normalizeText(p.ciudad);
          return city.contains(query) || query.contains(city);
        }).toList();
        places = filtered;
      }
      return ApiResponse.success(places);
    } else {
      // Fallback si el túnel está caído
      if (ApiConstants.useMockFallbackNotifier.value &&
          (response.statusCode == 503 || response.statusCode == null)) {
        final mockResults = _getMockPlacesFiltered(filter);
        final Set<int?> ids = mockResults.map((p) => p.id).toSet();
        for (final lp in localPlaces) {
          if (!ids.contains(lp.id)) {
            mockResults.insert(0, lp);
          }
        }
        return ApiResponse.success(mockResults);
      }
      return ApiResponse.error(response.errorMessage ?? 'Error al buscar alojamientos');
    }
  }

  // Búsqueda avanzada (POST /lugares/advancedsearch)
  Future<ApiResponse<List<PlaceModel>>> advancedSearchLugares(SearchFilterModel filter) async {
    final body = filter.toAdvancedSearchJson();
    final response = await _apiService.post(ApiConstants.lugaresAdvancedSearch, body);
    final localPlaces = await _cargarLugaresLocales();

    if (response.isSuccess) {
      List<PlaceModel> places = _parsePlacesList(response.data);

      final Set<int?> ids = places.map((p) => p.id).toSet();
      for (final lp in localPlaces) {
        if (!ids.contains(lp.id)) {
          places.insert(0, lp);
        }
      }

      if (filter.ciudad.trim().isNotEmpty) {
        final query = _normalizeText(filter.ciudad);
        places = places.where((p) {
          final city = _normalizeText(p.ciudad);
          return city.contains(query) || query.contains(city);
        }).toList();
      }
      if (filter.huespedes > 1) {
        places = places.where((p) => p.cantidadPersonas >= filter.huespedes).toList();
      }
      if (filter.habitaciones != null && filter.habitaciones! > 0) {
        places = places.where((p) => p.cantidadHabitaciones >= filter.habitaciones!).toList();
      }
      if (filter.camas != null && filter.camas! > 0) {
        places = places.where((p) => p.cantidadCamas >= filter.camas!).toList();
      }
      if (filter.banos != null && filter.banos! > 0) {
        places = places.where((p) => p.cantidadBanos >= filter.banos!).toList();
      }
      return ApiResponse.success(places);
    } else {
      // Fallback si el túnel está caído
      if (ApiConstants.useMockFallbackNotifier.value &&
          (response.statusCode == 503 || response.statusCode == null)) {
        final mockResults = _getMockPlacesFiltered(filter, isAdvanced: true);
        final Set<int?> ids = mockResults.map((p) => p.id).toSet();
        for (final lp in localPlaces) {
          if (!ids.contains(lp.id)) {
            mockResults.insert(0, lp);
          }
        }
        return ApiResponse.success(mockResults);
      }
      return ApiResponse.error(response.errorMessage ?? 'Error al realizar búsqueda avanzada');
    }
  }

  // Obtener lugar por ID (GET /lugares/:id)
  Future<ApiResponse<PlaceModel>> getLugarById(int id) async {
    final response = await _apiService.get(ApiConstants.lugarPorId(id));

    if (response.isSuccess && response.data != null) {
      try {
        final place = PlaceModel.fromJson(response.data as Map<String, dynamic>);
        return ApiResponse.success(place);
      } catch (e) {
        return ApiResponse.error('Error al parsear el alojamiento: $e');
      }
    } else {
      if (ApiConstants.useMockFallbackNotifier.value) {
        final allPlaces = [..._hostCustomPlaces, ...mockPlaces];
        final match = allPlaces.firstWhere((p) => p.id == id, orElse: () => allPlaces.first);
        return ApiResponse.success(match);
      }
      return ApiResponse.error(response.errorMessage ?? 'No se encontró el alojamiento');
    }
  }

  // ==========================================
  // FUNCIONES DEL ARRENDATARIO
  // ==========================================

  // Obtener la lista de lugares de un arrendatario (GET /lugares/arrendatario/:id)
  Future<ApiResponse<List<PlaceModel>>> getLugaresArrendatario(int idArrendatario) async {
    final response = await _apiService.get(ApiConstants.lugaresArrendatario(idArrendatario));

    final localPlaces = await _cargarLugaresLocales();

    if (response.isSuccess && response.data != null) {
      final List<PlaceModel> remotePlaces = _parsePlacesList(response.data);
      final Set<int?> ids = remotePlaces.map((p) => p.id).toSet();
      final List<PlaceModel> combinados = [...remotePlaces];
      for (var lp in localPlaces) {
        if (!ids.contains(lp.id)) {
          combinados.add(lp);
        }
      }
      return ApiResponse.success(combinados);
    } else {
      // Fallback si el túnel está caído (error 503 o conexión)
      if (ApiConstants.useMockFallbackNotifier.value) {
        // Lugares iniciales para pruebas del arrendatario
        final initialHostPlaces = mockPlaces.take(3).toList();
        final Set<int?> ids = initialHostPlaces.map((p) => p.id).toSet();
        final List<PlaceModel> combinados = [...localPlaces];
        for (var p in initialHostPlaces) {
          if (!ids.contains(p.id)) {
            combinados.add(p);
          }
        }
        return ApiResponse.success(combinados);
      }
      return ApiResponse.error(response.errorMessage ?? 'Error al obtener lugares del arrendatario');
    }
  }

  // Guardar un nuevo lugar (POST /lugares sin fotos, luego POST /lugares/:id/foto)
  Future<ApiResponse<PlaceModel>> crearLugar(
    PlaceModel place, {
    Map<String, List<int>>? fotoBytesMap,
    Map<String, String>? fotoNameMap,
  }) async {
    final placeBodyWithoutPhotos = {
      'nombre': place.nombre.trim(),
      'descripcion': place.descripcion.trim(),
      'ciudad': place.ciudad.trim(),
      'cantPersonas': place.cantidadPersonas,
      'cantidad_personas': place.cantidadPersonas,
      'cantCamas': place.cantidadCamas,
      'cantidad_camas': place.cantidadCamas,
      'cantBanios': place.cantidadBanos,
      'cantidad_banos': place.cantidadBanos,
      'cantHabitaciones': place.cantidadHabitaciones,
      'cantidad_habitaciones': place.cantidadHabitaciones,
      'tieneWifi': place.tieneWifi ? 1 : 0,
      'wifi': place.tieneWifi,
      'cantVehiculosParqueo': place.tieneParqueo ? (place.vehiculosParqueo > 0 ? place.vehiculosParqueo : 1) : 0,
      'parqueo': place.vehiculosParqueo,
      'precioNoche': place.precioNoche.toStringAsFixed(2),
      'precio_noche': place.precioNoche,
      'costoLimpieza': place.costoLimpieza.toStringAsFixed(2),
      'costo_limpieza': place.costoLimpieza,
      'anfitrion': place.anfitrionNombre ?? 'Anfitrión',
      'arrendatario_id': place.idArrendatario ?? 1,
      if (place.idArrendatario != null) 'id_arrendatario': place.idArrendatario,
      'latitud': (place.latitud ?? -17.7833).toString(),
      'longitud': (place.longitud ?? -63.1821).toString(),
    };

    final response = await _apiService.post(ApiConstants.lugares, placeBodyWithoutPhotos);

    int newId = DateTime.now().millisecondsSinceEpoch % 10000;
    if (response.isSuccess && response.data is Map<String, dynamic>) {
      final rawId = response.data['id'] ?? response.data['id_lugar'];
      if (rawId != null) {
        newId = int.tryParse(rawId.toString()) ?? newId;
      }
    }

    // Guardar las fotografías enviando a POST /lugares/:id/foto según la especificación
    if (place.fotos.isNotEmpty) {
      for (var photoUrl in place.fotos) {
        if (photoUrl.trim().isNotEmpty) {
          final bytes = fotoBytesMap?[photoUrl];
          final name = fotoNameMap?[photoUrl];
          await subirFoto(newId, photoUrl, bytes: bytes, filename: name);
        }
      }
    }

    final createdPlace = place.copyWith(
      id: newId,
      fotos: place.fotos.isNotEmpty ? place.fotos : [place.primeraFoto],
    );

    await _guardarLugarLocal(createdPlace);

    if (response.isSuccess) {
      return ApiResponse.success(createdPlace);
    } else {
      if (ApiConstants.useMockFallbackNotifier.value) {
        return ApiResponse.success(createdPlace);
      }
      return ApiResponse.error(response.errorMessage ?? 'Error al guardar el lugar');
    }
  }

  // Actualizar un lugar existente
  Future<ApiResponse<PlaceModel>> actualizarLugar(
    PlaceModel place, {
    Map<String, List<int>>? fotoBytesMap,
    Map<String, String>? fotoNameMap,
  }) async {
    if (place.id != null) {
      // Intentar actualizar vía API
      await _apiService.post(ApiConstants.lugarPorId(place.id!), place.toJson());

      // Guardar fotos adicionales si se añadieron
      for (var f in place.fotos) {
        final bytes = fotoBytesMap?[f];
        final name = fotoNameMap?[f];
        await subirFoto(place.id!, f, bytes: bytes, filename: name);
      }
    }

    await _guardarLugarLocal(place);
    return ApiResponse.success(place);
  }

  // Subir fotografía enviando archivo multipart real al endpoint Laravel
  Future<ApiResponse<dynamic>> subirFoto(
    int idLugar,
    String photoPath, {
    List<int>? bytes,
    String? filename,
  }) async {
    try {
      List<int>? fileBytes = bytes;
      String fName = filename ?? 'foto.jpg';

      if (fileBytes == null || fileBytes.isEmpty) {
        if (photoPath.startsWith('http://') || photoPath.startsWith('https://')) {
          final res = await http.get(Uri.parse(photoPath)).timeout(const Duration(seconds: 8));
          if (res.statusCode == 200 && res.bodyBytes.isNotEmpty) {
            fileBytes = res.bodyBytes;
            fName = photoPath.split('/').last.split('?').first;
            if (!fName.contains('.')) fName = 'foto.jpg';
          }
        }
      }

      if (fileBytes != null && fileBytes.isNotEmpty) {
        return await _apiService.uploadMultipart(ApiConstants.lugarFoto(idLugar), fileBytes, fName);
      } else {
        return await _apiService.post(ApiConstants.lugarFoto(idLugar), {
          'foto': photoPath.trim(),
        });
      }
    } catch (e) {
      return ApiResponse.error('Error al procesar foto para subida: $e');
    }
  }

  // Obtener reservas de un lugar específico (GET /reservas/lugar/:id)
  Future<ApiResponse<List<ReservationModel>>> getReservasPorLugar(int idLugar) async {
    final response = await _apiService.get(ApiConstants.reservasLugar(idLugar));

    if (response.isSuccess && response.data != null) {
      final List<ReservationModel> results = [];
      if (response.data is List) {
        for (var item in response.data) {
          if (item is Map<String, dynamic>) {
            results.add(ReservationModel.fromJson(item));
          }
        }
      }
      return ApiResponse.success(results);
    } else {
      // Fallback para pruebas si el backend localtunnel está caído
      if (ApiConstants.useMockFallbackNotifier.value) {
        final mockReservations = [
          ReservationModel(
            id: 201,
            idLugar: idLugar,
            idCliente: 1,
            lugarNombre: 'Moderno Loft Equipetrol con Vista',
            primeraFoto: 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=900&auto=format&fit=crop&q=80',
            ciudad: 'Santa Cruz',
            noches: 5,
            fechaLlegada: '04/11/2026',
            fechaSalida: '10/11/2026',
            anfitrionNombre: 'Cliente Juan David',
            huespedes: 2,
            precioNoche: 50.0,
            costoLimpieza: 25.0,
            cobroServicio: 15.0,
            precioTotal: 290.0,
            estado: 'Confirmada',
          ),
          ReservationModel(
            id: 202,
            idLugar: idLugar,
            idCliente: 2,
            lugarNombre: 'Moderno Loft Equipetrol con Vista',
            primeraFoto: 'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=900&auto=format&fit=crop&q=80',
            ciudad: 'Santa Cruz',
            noches: 3,
            fechaLlegada: '15/11/2026',
            fechaSalida: '18/11/2026',
            anfitrionNombre: 'Cliente Maria Lopez',
            huespedes: 3,
            precioNoche: 50.0,
            costoLimpieza: 25.0,
            cobroServicio: 15.0,
            precioTotal: 190.0,
            estado: 'Completada',
          ),
        ];
        return ApiResponse.success(mockReservations);
      }
      return ApiResponse.error(response.errorMessage ?? 'Error al obtener reservas del lugar');
    }
  }

  // ==========================================
  // HELPERS DE ALMACENAMIENTO LOCAL
  // ==========================================
  Future<void> _guardarLugarLocal(PlaceModel place) async {
    _hostCustomPlaces.removeWhere((p) => p.id == place.id);
    _hostCustomPlaces.insert(0, place);

    // Actualizar también en mockPlaces para que aparezca en el buscador
    mockPlaces.removeWhere((p) => p.id == place.id);
    mockPlaces.insert(0, place);

    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> list = prefs.getStringList(_hostPlacesKey) ?? [];
      list.removeWhere((str) {
        try {
          final decoded = jsonDecode(str);
          return decoded['id'] == place.id;
        } catch (_) {
          return false;
        }
      });
      list.insert(0, jsonEncode(place.toJson()));
      await prefs.setStringList(_hostPlacesKey, list);
    } catch (_) {}
  }

  Future<List<PlaceModel>> _cargarLugaresLocales() async {
    List<PlaceModel> list = [..._hostCustomPlaces];
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = prefs.getStringList(_hostPlacesKey) ?? [];
      final Set<int?> ids = list.map((p) => p.id).toSet();
      for (var str in rawList) {
        final decoded = jsonDecode(str);
        final p = PlaceModel.fromJson(decoded);
        if (!ids.contains(p.id)) {
          list.add(p);
          ids.add(p.id);
        }
      }
    } catch (_) {}
    return list;
  }

  // Helper para parsear listas de lugares desde JSON
  List<PlaceModel> _parsePlacesList(dynamic data) {
    List<PlaceModel> results = [];
    if (data is List) {
      for (var item in data) {
        if (item is Map<String, dynamic>) {
          results.add(PlaceModel.fromJson(item));
        }
      }
    } else if (data is Map<String, dynamic>) {
      final list = data['lugares'] ?? data['data'] ?? data['results'];
      if (list is List) {
        for (var item in list) {
          if (item is Map<String, dynamic>) {
            results.add(PlaceModel.fromJson(item));
          }
        }
      }
    }
    return results;
  }

  // Filtrado de mock data para pruebas offline
  List<PlaceModel> _getMockPlacesFiltered(SearchFilterModel filter, {bool isAdvanced = false}) {
    final all = [..._hostCustomPlaces, ...mockPlaces];
    return all.where((place) {
      if (filter.ciudad.isNotEmpty) {
        final cityQuery = filter.ciudad.toLowerCase().trim();
        final placeCity = place.ciudad.toLowerCase();
        final placeName = place.nombre.toLowerCase();
        if (!placeCity.contains(cityQuery) && !placeName.contains(cityQuery)) {
          return false;
        }
      }

      if (place.cantidadPersonas < filter.huespedes) {
        return false;
      }

      if (isAdvanced) {
        if (filter.camas != null && place.cantidadCamas < filter.camas!) {
          return false;
        }
        if (filter.banos != null && place.cantidadBanos < filter.banos!) {
          return false;
        }
        if (filter.habitaciones != null && place.cantidadHabitaciones < filter.habitaciones!) {
          return false;
        }
        if (filter.wifi != null && filter.wifi == true && !place.tieneWifi) {
          return false;
        }
        if (filter.tieneParqueo != null && filter.tieneParqueo == true && !place.tieneParqueo) {
          return false;
        }
        if (filter.precioMax != null && place.precioNoche > filter.precioMax!) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  // Datos mock iniciales con fotos reales y datos acordes a la especificación
  static final List<PlaceModel> mockPlaces = [
    PlaceModel(
      id: 1,
      nombre: 'Moderno Loft Equipetrol con Vista',
      descripcion: 'Hermoso departamento ubicado en la zona más exclusiva. Cuenta con piscina, aire acondicionado central, balcón amplio y acabados de lujo.',
      ciudad: 'Santa Cruz',
      cantidadPersonas: 4,
      cantidadCamas: 2,
      cantidadBanos: 2,
      cantidadHabitaciones: 2,
      tieneWifi: true,
      tieneParqueo: true,
      vehiculosParqueo: 1,
      precioNoche: 65.0,
      costoLimpieza: 25.0,
      anfitrionNombre: 'Carlos Mendoza',
      idArrendatario: 1,
      latitud: -17.7689,
      longitud: -63.1956,
      fotos: [
        'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=900&auto=format&fit=crop&q=80',
        'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=900&auto=format&fit=crop&q=80',
        'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=900&auto=format&fit=crop&q=80',
      ],
    ),
    PlaceModel(
      id: 2,
      nombre: 'Suite de Lujo en Calacoto - Zona Sur',
      descripcion: 'Departamento soleado y cálido con calefacción, vistas panorámicas de las montañas y cercano a centros comerciales.',
      ciudad: 'La Paz',
      cantidadPersonas: 2,
      cantidadCamas: 1,
      cantidadBanos: 1,
      cantidadHabitaciones: 1,
      tieneWifi: true,
      tieneParqueo: true,
      vehiculosParqueo: 1,
      precioNoche: 55.0,
      costoLimpieza: 20.0,
      anfitrionNombre: 'Ana María Gutierrez',
      idArrendatario: 2,
      latitud: -16.5367,
      longitud: -68.0874,
      fotos: [
        'https://images.unsplash.com/photo-1502005229762-ee1b2da97e06?w=900&auto=format&fit=crop&q=80',
        'https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=900&auto=format&fit=crop&q=80',
      ],
    ),
    PlaceModel(
      id: 3,
      nombre: 'Chalet Colonial con Jardín',
      descripcion: 'Encantadora casa familiar con amplio jardín, parrillero churrasquero y ambiente tranquilo para descansar.',
      ciudad: 'Cochabamba',
      cantidadPersonas: 6,
      cantidadCamas: 4,
      cantidadBanos: 2,
      cantidadHabitaciones: 3,
      tieneWifi: true,
      tieneParqueo: true,
      vehiculosParqueo: 2,
      precioNoche: 85.0,
      costoLimpieza: 30.0,
      anfitrionNombre: 'Rodrigo Flores',
      idArrendatario: 3,
      latitud: -17.3895,
      longitud: -66.1568,
      fotos: [
        'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=900&auto=format&fit=crop&q=80',
        'https://images.unsplash.com/photo-1600566753376-12c8ab7fb75b?w=900&auto=format&fit=crop&q=80',
      ],
    ),
    PlaceModel(
      id: 4,
      nombre: 'Apartamento Centro Histórico Sucre',
      descripcion: 'A sólo 2 cuadras de la Plaza 25 de Mayo. Balcones blancos con vistas a la catedral y techos de teja colonial.',
      ciudad: 'Sucre',
      cantidadPersonas: 3,
      cantidadCamas: 2,
      cantidadBanos: 1,
      cantidadHabitaciones: 2,
      tieneWifi: true,
      tieneParqueo: false,
      vehiculosParqueo: 0,
      precioNoche: 42.0,
      costoLimpieza: 18.0,
      anfitrionNombre: 'Valeria Torrez',
      idArrendatario: 4,
      latitud: -19.0431,
      longitud: -65.2592,
      fotos: [
        'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=900&auto=format&fit=crop&q=80',
        'https://images.unsplash.com/photo-1613490493576-7fde63acd811?w=900&auto=format&fit=crop&q=80',
      ],
    ),
    PlaceModel(
      id: 5,
      nombre: 'Cabaña Campestre en la Ruta del Vino',
      descripcion: 'Disfruta de la tranquilidad de los viñedos con piscina privada, hamacas y vistas a los cerros de Tarija.',
      ciudad: 'Tarija',
      cantidadPersonas: 5,
      cantidadCamas: 3,
      cantidadBanos: 2,
      cantidadHabitaciones: 2,
      tieneWifi: true,
      tieneParqueo: true,
      vehiculosParqueo: 2,
      precioNoche: 70.0,
      costoLimpieza: 22.0,
      anfitrionNombre: 'Mauricio Paz',
      idArrendatario: 5,
      latitud: -21.5355,
      longitud: -64.7296,
      fotos: [
        'https://images.unsplash.com/photo-1580587771525-78b9dba3b914?w=900&auto=format&fit=crop&q=80',
      ],
    ),
  ];
}
