class ReservationModel {
  final int? id;
  final int idLugar;
  final int idCliente;
  final String lugarNombre;
  final String primeraFoto;
  final String ciudad;
  final int noches;
  final String fechaLlegada;
  final String fechaSalida;
  final String anfitrionNombre;
  final int huespedes;
  final double precioNoche;
  final double costoLimpieza;
  final double cobroServicio;
  final double precioTotal;
  final String estado;

  ReservationModel({
    this.id,
    required this.idLugar,
    required this.idCliente,
    required this.lugarNombre,
    required this.primeraFoto,
    this.ciudad = '',
    required this.noches,
    required this.fechaLlegada,
    required this.fechaSalida,
    this.anfitrionNombre = '',
    this.huespedes = 1,
    this.precioNoche = 0.0,
    this.costoLimpieza = 25.0,
    this.cobroServicio = 15.0,
    required this.precioTotal,
    this.estado = 'Confirmada',
  });

  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['id_reserva'] ?? json['reserva_id'];
    int? parsedId;
    if (rawId is int) {
      parsedId = rawId;
    } else if (rawId is String) {
      parsedId = int.tryParse(rawId);
    }

    final rawFoto = json['primera_foto'] ?? json['foto'] ?? json['imagen'] ?? '';
    final foto = rawFoto.toString().isNotEmpty
        ? rawFoto.toString()
        : 'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800&auto=format&fit=crop&q=80';

    return ReservationModel(
      id: parsedId,
      idLugar: int.tryParse(json['lugar_id']?.toString() ?? json['id_lugar']?.toString() ?? '1') ?? 1,
      idCliente: int.tryParse(json['cliente_id']?.toString() ?? json['id_cliente']?.toString() ?? '1') ?? 1,
      lugarNombre: (json['lugar_nombre'] ?? json['nombre'] ?? json['lugar'] ?? 'Alojamiento').toString(),
      primeraFoto: foto,
      ciudad: (json['ciudad'] ?? json['city'] ?? '').toString(),
      noches: int.tryParse(json['noches']?.toString() ?? json['cantidad_noches']?.toString() ?? '1') ?? 1,
      fechaLlegada: (json['fechaInicio'] ?? json['fecha_llegada'] ?? json['llegada'] ?? json['check_in'] ?? '').toString(),
      fechaSalida: (json['fechaFin'] ?? json['fecha_salida'] ?? json['salida'] ?? json['check_out'] ?? '').toString(),
      anfitrionNombre: (json['anfitrion'] ?? json['anfitrion_nombre'] ?? json['host'] ?? 'Anfitrión').toString(),
      huespedes: int.tryParse(json['huespedes']?.toString() ?? json['cantidad_personas']?.toString() ?? '1') ?? 1,
      precioNoche: double.tryParse(json['precio_noche']?.toString() ?? '0') ?? 0.0,
      costoLimpieza: double.tryParse(json['precioLimpieza']?.toString() ?? json['costo_limpieza']?.toString() ?? '25') ?? 25.0,
      cobroServicio: double.tryParse(json['precioServicio']?.toString() ?? json['cobro_servicio']?.toString() ?? json['servicio']?.toString() ?? '15') ?? 15.0,
      precioTotal: double.tryParse(json['precioTotal']?.toString() ?? json['precio_total']?.toString() ?? json['total']?.toString() ?? '0') ?? 0.0,
      estado: (json['estado'] ?? json['status'] ?? 'Confirmada').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final subtotal = (precioNoche > 0 ? precioNoche * noches : (precioTotal - costoLimpieza - cobroServicio)).clamp(0.0, 999999.0);
    return {
      if (id != null) 'id': id,
      'lugar_id': idLugar,
      'id_lugar': idLugar,
      'cliente_id': idCliente,
      'id_cliente': idCliente,
      'fechaInicio': fechaLlegada,
      'fecha_llegada': fechaLlegada,
      'fechaFin': fechaSalida,
      'fecha_salida': fechaSalida,
      'lugar_nombre': lugarNombre,
      'primera_foto': primeraFoto,
      'ciudad': ciudad,
      'noches': noches,
      'cantidad_noches': noches,
      'anfitrion': anfitrionNombre,
      'huespedes': huespedes,
      'precio_noche': precioNoche,
      'precioNoche': precioNoche,
      'precioNoches': subtotal.toStringAsFixed(2),
      'precio_noches': subtotal,
      'costo_limpieza': costoLimpieza,
      'precioLimpieza': costoLimpieza.toStringAsFixed(2),
      'cobro_servicio': cobroServicio,
      'precioServicio': cobroServicio.toStringAsFixed(2),
      'precio_total': precioTotal,
      'precioTotal': precioTotal.toStringAsFixed(2),
      'total': precioTotal,
      'estado': estado,
    };
  }
}
