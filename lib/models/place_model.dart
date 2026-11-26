class PlaceModel {
  final int? id;
  final String nombre;
  final String descripcion;
  final String ciudad;
  final int cantidadPersonas;
  final int cantidadCamas;
  final int cantidadBanos;
  final int cantidadHabitaciones;
  final bool tieneWifi;
  final bool tieneParqueo;
  final int vehiculosParqueo;
  final double precioNoche;
  final double costoLimpieza;
  final String? anfitrionNombre;
  final int? idArrendatario;
  final double? latitud;
  final double? longitud;
  final List<String> fotos;

  PlaceModel({
    this.id,
    required this.nombre,
    required this.descripcion,
    required this.ciudad,
    required this.cantidadPersonas,
    required this.cantidadCamas,
    required this.cantidadBanos,
    required this.cantidadHabitaciones,
    required this.tieneWifi,
    required this.tieneParqueo,
    this.vehiculosParqueo = 0,
    required this.precioNoche,
    this.costoLimpieza = 25.0,
    this.anfitrionNombre,
    this.idArrendatario,
    this.latitud,
    this.longitud,
    this.fotos = const [],
  });

  String get primeraFoto {
    if (fotos.isNotEmpty && fotos.first.trim().isNotEmpty) {
      return fotos.first;
    }
    // Imagen por defecto elegante si no tiene foto
    return 'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800&auto=format&fit=crop&q=80';
  }

  List<String> get todasLasFotos {
    if (fotos.length >= 2) return fotos;
    if (fotos.length == 1) {
      return [
        fotos[0],
        'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=900&auto=format&fit=crop&q=80',
        'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=900&auto=format&fit=crop&q=80',
        'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=900&auto=format&fit=crop&q=80',
      ];
    }
    return [
      'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=900&auto=format&fit=crop&q=80',
      'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=900&auto=format&fit=crop&q=80',
      'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=900&auto=format&fit=crop&q=80',
      'https://images.unsplash.com/photo-1502005229762-ee1b2da97e06?w=900&auto=format&fit=crop&q=80',
    ];
  }

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    // Parser flexible para fotos
    List<String> parsedFotos = [];
    if (json['fotos'] is List) {
      parsedFotos = (json['fotos'] as List).map((e) => e.toString()).toList();
    } else if (json['foto'] != null && json['foto'].toString().isNotEmpty) {
      parsedFotos = [json['foto'].toString()];
    } else if (json['primera_foto'] != null) {
      parsedFotos = [json['primera_foto'].toString()];
    }

    final rawId = json['id'] ?? json['id_lugar'] ?? json['lugar_id'];
    int? parsedId;
    if (rawId is int) {
      parsedId = rawId;
    } else if (rawId is String) {
      parsedId = int.tryParse(rawId);
    }

    // WiFi can be bool, int, or string
    bool wifi = false;
    final rawWifi = json['wifi'] ?? json['tiene_wifi'] ?? json['wi-fi'];
    if (rawWifi is bool) {
      wifi = rawWifi;
    } else if (rawWifi is int) {
      wifi = rawWifi == 1;
    } else if (rawWifi is String) {
      wifi = rawWifi.toLowerCase() == 'true' || rawWifi == '1' || rawWifi.toLowerCase() == 'si';
    }

    // Parqueo
    int parqueoVehiculos = 0;
    bool parqueo = false;
    final rawParqueo = json['parqueo'] ?? json['tiene_parqueo'] ?? json['estacionamiento'];
    final rawParqueoCant = json['parqueo_vehiculos'] ?? json['cantidad_vehiculos'] ?? json['vehiculos_parqueo'];
    if (rawParqueoCant != null) {
      parqueoVehiculos = int.tryParse(rawParqueoCant.toString()) ?? 0;
    }
    if (rawParqueo is bool) {
      parqueo = rawParqueo;
    } else if (rawParqueo is int) {
      parqueo = rawParqueo > 0;
      if (parqueoVehiculos == 0) parqueoVehiculos = rawParqueo;
    } else if (rawParqueo is String) {
      parqueo = rawParqueo.toLowerCase() == 'true' || rawParqueo == '1' || rawParqueo.toLowerCase() == 'si';
    }

    return PlaceModel(
      id: parsedId,
      nombre: (json['nombre'] ?? json['titulo'] ?? json['name'] ?? 'Alojamiento acogedor').toString(),
      descripcion: (json['descripcion'] ?? json['description'] ?? 'Hermoso lugar con todas las comodidades').toString(),
      ciudad: (json['ciudad'] ?? json['city'] ?? 'Sin ciudad').toString(),
      cantidadPersonas: int.tryParse(json['cantidad_personas']?.toString() ?? json['huespedes']?.toString() ?? '2') ?? 2,
      cantidadCamas: int.tryParse(json['cantidad_camas']?.toString() ?? json['camas']?.toString() ?? '1') ?? 1,
      cantidadBanos: int.tryParse(json['cantidad_banos']?.toString() ?? json['banos']?.toString() ?? '1') ?? 1,
      cantidadHabitaciones: int.tryParse(json['cantidad_habitaciones']?.toString() ?? json['habitaciones']?.toString() ?? '1') ?? 1,
      tieneWifi: wifi,
      tieneParqueo: parqueo || parqueoVehiculos > 0,
      vehiculosParqueo: parqueoVehiculos,
      precioNoche: double.tryParse(json['precio_noche']?.toString() ?? json['precio']?.toString() ?? '50') ?? 50.0,
      costoLimpieza: double.tryParse(json['costo_limpieza']?.toString() ?? json['limpieza']?.toString() ?? '20') ?? 20.0,
      anfitrionNombre: json['anfitrion'] ?? json['anfitrion_nombre'] ?? json['host_name'],
      idArrendatario: int.tryParse(json['id_arrendatario']?.toString() ?? ''),
      latitud: double.tryParse(json['latitud']?.toString() ?? json['lat']?.toString() ?? '-17.7833'),
      longitud: double.tryParse(json['longitud']?.toString() ?? json['lng']?.toString() ?? '-63.1821'),
      fotos: parsedFotos,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'ciudad': ciudad,
      'cantidad_personas': cantidadPersonas,
      'cantidad_camas': cantidadCamas,
      'cantidad_banos': cantidadBanos,
      'cantidad_habitaciones': cantidadHabitaciones,
      'wifi': tieneWifi,
      'parqueo': vehiculosParqueo,
      'precio_noche': precioNoche,
      'costo_limpieza': costoLimpieza,
      'anfitrion': anfitrionNombre,
      if (idArrendatario != null) 'id_arrendatario': idArrendatario,
      if (latitud != null) 'latitud': latitud,
      if (longitud != null) 'longitud': longitud,
      'fotos': fotos,
    };
  }

  PlaceModel copyWith({
    int? id,
    String? nombre,
    String? descripcion,
    String? ciudad,
    int? cantidadPersonas,
    int? cantidadCamas,
    int? cantidadBanos,
    int? cantidadHabitaciones,
    bool? tieneWifi,
    bool? tieneParqueo,
    int? vehiculosParqueo,
    double? precioNoche,
    double? costoLimpieza,
    String? anfitrionNombre,
    int? idArrendatario,
    double? latitud,
    double? longitud,
    List<String>? fotos,
  }) {
    return PlaceModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      ciudad: ciudad ?? this.ciudad,
      cantidadPersonas: cantidadPersonas ?? this.cantidadPersonas,
      cantidadCamas: cantidadCamas ?? this.cantidadCamas,
      cantidadBanos: cantidadBanos ?? this.cantidadBanos,
      cantidadHabitaciones: cantidadHabitaciones ?? this.cantidadHabitaciones,
      tieneWifi: tieneWifi ?? this.tieneWifi,
      tieneParqueo: tieneParqueo ?? this.tieneParqueo,
      vehiculosParqueo: vehiculosParqueo ?? this.vehiculosParqueo,
      precioNoche: precioNoche ?? this.precioNoche,
      costoLimpieza: costoLimpieza ?? this.costoLimpieza,
      anfitrionNombre: anfitrionNombre ?? this.anfitrionNombre,
      idArrendatario: idArrendatario ?? this.idArrendatario,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      fotos: fotos ?? this.fotos,
    );
  }
}
