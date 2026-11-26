import 'package:flutter/foundation.dart';

class ApiConstants {
  // URL por defecto especificada en los requerimientos
  static const String defaultBaseUrl = 'https://bnb-backend.loca.lt';

  // Configuración dinámica para permitir cambiar la URL desde la app si el túnel cambia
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
}
