import 'package:intl/intl.dart';

class SearchFilterModel {
  String ciudad;
  DateTime? fechaLlegada;
  DateTime? fechaSalida;
  int huespedes;

  // Campos avanzados
  int? camas;
  int? banos;
  int? habitaciones;
  bool? wifi;
  bool? tieneParqueo;
  int? vehiculosParqueo;
  double? precioMax;

  SearchFilterModel({
    this.ciudad = '',
    this.fechaLlegada,
    this.fechaSalida,
    this.huespedes = 1,
    this.camas,
    this.banos,
    this.habitaciones,
    this.wifi,
    this.tieneParqueo,
    this.vehiculosParqueo,
    this.precioMax,
  });

  String get fechaLlegadaFormatted =>
      fechaLlegada != null ? DateFormat('yyyy-MM-dd').format(fechaLlegada!) : '';

  String get fechaSalidaFormatted =>
      fechaSalida != null ? DateFormat('yyyy-MM-dd').format(fechaSalida!) : '';

  int get cantidadNoches {
    if (fechaLlegada == null || fechaSalida == null) return 1;
    final diff = fechaSalida!.difference(fechaLlegada!).inDays;
    return diff > 0 ? diff : 1;
  }

  // Serializar para POST /lugares/search (Búsqueda simple)
  Map<String, dynamic> toSimpleSearchJson() {
    return {
      'ciudad': ciudad.trim(),
      'fecha_llegada': fechaLlegadaFormatted,
      'fecha_salida': fechaSalidaFormatted,
      'huespedes': huespedes,
      'cantPersonas': huespedes,
      'city': ciudad.trim(),
      'check_in': fechaLlegadaFormatted,
      'check_out': fechaSalidaFormatted,
      'cantidad_personas': huespedes,
    };
  }

  // Serializar para POST /lugares/advancedsearch (Búsqueda avanzada)
  Map<String, dynamic> toAdvancedSearchJson() {
    final Map<String, dynamic> data = {
      'ciudad': ciudad.trim(),
      'fecha_llegada': fechaLlegadaFormatted,
      'fecha_salida': fechaSalidaFormatted,
      'huespedes': huespedes,
      'cantPersonas': huespedes,
      'cantidad_personas': huespedes,
    };

    if (camas != null && camas! > 0) {
      data['camas'] = camas;
      data['cantCamas'] = camas;
      data['cantidad_camas'] = camas;
    }
    if (banos != null && banos! > 0) {
      data['banos'] = banos;
      data['cantBanios'] = banos;
      data['cantidad_banos'] = banos;
    }
    if (habitaciones != null && habitaciones! > 0) {
      data['habitaciones'] = habitaciones;
      data['cantHabitaciones'] = habitaciones;
      data['cantidad_habitaciones'] = habitaciones;
    }
    if (wifi != null) {
      data['wifi'] = wifi;
      data['tieneWifi'] = wifi! ? 1 : 0;
      data['tiene_wifi'] = wifi;
    }
    if (tieneParqueo != null) {
      data['parqueo'] = tieneParqueo;
      data['cantVehiculosParqueo'] = vehiculosParqueo ?? (tieneParqueo! ? 1 : 0);
    }
    if (precioMax != null && precioMax! > 0) {
      data['precioNoche'] = precioMax;
      data['precio_noche'] = precioMax;
      data['precio_max'] = precioMax;
    }

    return data;
  }

  SearchFilterModel clone() {
    return SearchFilterModel(
      ciudad: ciudad,
      fechaLlegada: fechaLlegada,
      fechaSalida: fechaSalida,
      huespedes: huespedes,
      camas: camas,
      banos: banos,
      habitaciones: habitaciones,
      wifi: wifi,
      tieneParqueo: tieneParqueo,
      vehiculosParqueo: vehiculosParqueo,
      precioMax: precioMax,
    );
  }
}
