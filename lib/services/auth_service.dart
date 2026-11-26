import '../constants/api_constants.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  // Registro de Cliente
  Future<ApiResponse<UserModel>> registroCliente({
    required String nombre,
    required String email,
    required String password,
    required String telefono,
  }) async {
    final body = {
      'nombre': nombre.trim(),
      'nombrecompleto': nombre.trim(),
      'nombre_completo': nombre.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'contrasena': password,
      'telefono': telefono.trim(),
    };

    final response = await _apiService.post(ApiConstants.clienteRegistro, body);

    if (response.isSuccess) {
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final user = UserModel.fromJson(data, role: UserRole.cliente);
        return ApiResponse.success(user);
      }
      return ApiResponse.success(
        UserModel(
          id: 1,
          nombre: nombre,
          email: email,
          telefono: telefono,
          role: UserRole.cliente,
        ),
      );
    } else {
      // Si el servidor localtunnel no está disponible y el modo mock está activo
      if (ApiConstants.useMockFallbackNotifier.value &&
          (response.statusCode == 503 || response.statusCode == null)) {
        return ApiResponse.success(
          UserModel(
            id: 101,
            nombre: nombre,
            email: email,
            telefono: telefono,
            token: 'mock-token-client',
            role: UserRole.cliente,
          ),
        );
      }
      return ApiResponse.error(response.errorMessage ?? 'Error al registrar cliente');
    }
  }

  // Login de Cliente
  Future<ApiResponse<UserModel>> loginCliente({
    required String email,
    required String password,
  }) async {
    final body = {
      'email': email.trim().toLowerCase(),
      'password': password,
      'contrasena': password,
    };

    final response = await _apiService.post(ApiConstants.clienteLogin, body);

    if (response.isSuccess) {
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final user = UserModel.fromJson(data, role: UserRole.cliente);
        return ApiResponse.success(user);
      }
      return ApiResponse.success(
        UserModel(
          id: 1,
          nombre: email.split('@').first,
          email: email,
          role: UserRole.cliente,
        ),
      );
    } else {
      // Fallback para pruebas si el túnel remoto está caído
      if (ApiConstants.useMockFallbackNotifier.value &&
          (response.statusCode == 503 || response.statusCode == null)) {
        return ApiResponse.success(
          UserModel(
            id: 101,
            nombre: email.split('@').first.toUpperCase(),
            email: email,
            telefono: '77312345',
            token: 'mock-token-client',
            role: UserRole.cliente,
          ),
        );
      }
      return ApiResponse.error(response.errorMessage ?? 'Credenciales incorrectas');
    }
  }

  // Registro de Arrendatario
  Future<ApiResponse<UserModel>> registroArrendatario({
    required String nombre,
    required String email,
    required String password,
    required String telefono,
  }) async {
    final body = {
      'nombre': nombre.trim(),
      'nombrecompleto': nombre.trim(),
      'nombre_completo': nombre.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'contrasena': password,
      'telefono': telefono.trim(),
    };

    final response = await _apiService.post(ApiConstants.arrendatarioRegistro, body);

    if (response.isSuccess) {
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final user = UserModel.fromJson(data, role: UserRole.arrendatario);
        return ApiResponse.success(user);
      }
      return ApiResponse.success(
        UserModel(
          id: 2,
          nombre: nombre,
          email: email,
          telefono: telefono,
          role: UserRole.arrendatario,
        ),
      );
    } else {
      if (ApiConstants.useMockFallbackNotifier.value &&
          (response.statusCode == 503 || response.statusCode == null)) {
        return ApiResponse.success(
          UserModel(
            id: 202,
            nombre: nombre,
            email: email,
            telefono: telefono,
            token: 'mock-token-host',
            role: UserRole.arrendatario,
          ),
        );
      }
      return ApiResponse.error(response.errorMessage ?? 'Error al registrar arrendatario');
    }
  }

  // Login de Arrendatario
  Future<ApiResponse<UserModel>> loginArrendatario({
    required String email,
    required String password,
  }) async {
    final body = {
      'email': email.trim().toLowerCase(),
      'password': password,
      'contrasena': password,
    };

    final response = await _apiService.post(ApiConstants.arrendatarioLogin, body);

    if (response.isSuccess) {
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final user = UserModel.fromJson(data, role: UserRole.arrendatario);
        return ApiResponse.success(user);
      }
      return ApiResponse.success(
        UserModel(
          id: 2,
          nombre: email.split('@').first,
          email: email,
          role: UserRole.arrendatario,
        ),
      );
    } else {
      if (ApiConstants.useMockFallbackNotifier.value &&
          (response.statusCode == 503 || response.statusCode == null)) {
        return ApiResponse.success(
          UserModel(
            id: 202,
            nombre: 'Anfitrión ${email.split('@').first}',
            email: email,
            telefono: '76543210',
            token: 'mock-token-host',
            role: UserRole.arrendatario,
          ),
        );
      }
      return ApiResponse.error(response.errorMessage ?? 'Credenciales incorrectas');
    }
  }
}
