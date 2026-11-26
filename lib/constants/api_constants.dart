import 'package:flutter/foundation.dart';

class ApiConstants {
  // URL definitiva especificada para el servicio del proyecto
  static const String defaultBaseUrl = 'https://api.airbnbmob2.online/api';

  // Configuración dinámica para permitir cambiar la URL desde la app si es necesario
  static String baseUrl = defaultBaseUrl;

  // Endpoints Cliente
  static const String clienteRegistro = '/cliente/registro';
  static const String clienteLogin = '/cliente/login';

  // Endpoints Arrendatario
  static const String arrendatarioRegistro = '/arrendatario/registro';
  static const String arrendatarioLogin = '/arrendatario/login';

  // Endpoints Lugares
  static const String lugaresSearch = '/lugares/search';
  static const String lugaresAdvancedSearch = '/lugares/advancedsearch';
  static const String lugares = '/lugares';
  static String lugarPorId(int id) => '/lugares/$id';
  static String lugaresArrendatario(int idArrendatario) => '/lugares/arrendatario/$idArrendatario';
  static String lugarFoto(int idLugar) => '/lugares/$idLugar/foto';

  // Endpoints Reservas
  static const String reservas = '/reservas';
  static String reservasCliente(int idCliente) => '/reservas/cliente/$idCliente';
  static String reservasLugar(int idLugar) => '/reservas/lugar/$idLugar';

  // Headers requeridos por localtunnel y REST API
  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'bypass-tunnel-reminder': 'true',
        'Bypass-Tunnel-Reminder': 'true',
      };

  // Switch de modo de prueba (útil cuando el túnel localtunnel está caído o con error 503)
  static ValueNotifier<bool> useMockFallbackNotifier = ValueNotifier<bool>(true);

  // Google Maps API Key y capas de mapa
  static const String googleMapsApiKey = 'AIzaSyCPod9BoU37UqvyfThyz1JBdAkMEAxhdio';
  static const String googleMapsTileUrl = 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}&key=$googleMapsApiKey';
  static const String googleMapsSatelliteUrl = 'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}&key=$googleMapsApiKey';
  static const String openStreetMapTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
}
