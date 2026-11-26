import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../models/place_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/places_service.dart';
import '../../widgets/server_config_dialog.dart';
import '../auth/login_screen.dart';
import '../client/client_home_screen.dart';
import 'place_form_screen.dart';

class HostHomeScreen extends StatefulWidget {
  const HostHomeScreen({super.key});

  @override
  State<HostHomeScreen> createState() => _HostHomeScreenState();
}

class _HostHomeScreenState extends State<HostHomeScreen> {
  bool _isLoading = true;
  List<PlaceModel> _hostPlaces = [];
  final PlacesService _placesService = PlacesService();

  @override
  void initState() {
    super.initState();
    _fetchHostPlaces();
  }

  Future<void> _fetchHostPlaces() async {
    setState(() => _isLoading = true);
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    final hostId = user?.id ?? 1;

    // Consulta GET /lugares/arrendatario/:id
    final res = await _placesService.getLugaresArrendatario(hostId);

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (res.isSuccess && res.data != null) {
          _hostPlaces = res.data!;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.apartment_rounded, color: AppTheme.primary, size: 24),
            const SizedBox(width: 8),
            Text(
              user != null ? 'Mis Alojamientos (${user.nombre.split(" ").first})' : 'Panel Arrendatario',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          // Botón para alternar a vista de cliente si se desea explorar
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ClientHomeScreen()),
              );
            },
            icon: const Icon(Icons.person_search_outlined, size: 16, color: AppTheme.secondary),
            label: const Text('Modo Cliente', style: TextStyle(color: AppTheme.secondary, fontSize: 12)),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Configuración Servidor',
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => const ServerConfigDialog(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Cerrar Sesión',
            onPressed: () async {
              final navigator = Navigator.of(context);
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Cerrar Sesión'),
                  content: const Text('¿Deseas salir del panel de arrendatario?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                    ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Salir')),
                  ],
                ),
              );

              if (confirm == true) {
                await authProvider.logout();
                navigator.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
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
                  Text('Cargando tus alojamientos...', style: TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
            )
          : _hostPlaces.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.home_work_outlined,
                            size: 64,
                            color: AppTheme.primary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'No tienes alojamientos publicados',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Comienza a publicar tus lugares para recibir reservas de viajeros.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () async {
                            final added = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(builder: (_) => const PlaceFormScreen()),
                            );
                            if (added == true) {
                              _fetchHostPlaces();
                            }
                          },
                          icon: const Icon(Icons.add, size: 20),
                          label: const Text('Agregar Primer Lugar'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchHostPlaces,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                    itemCount: _hostPlaces.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${_hostPlaces.length} Lugar${_hostPlaces.length > 1 ? "es" : ""} disponible${_hostPlaces.length > 1 ? "s" : ""}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              Text(
                                'Toca para editar',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final place = _hostPlaces[index - 1];

                      // Formato de tarjeta especificado en Página 1 y Página 5:
                      // En la lista se mostrará la primera foto, el nombre, la ciudad y el precio por noche.
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 2,
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: InkWell(
                          onTap: () async {
                            // Al seleccionar un lugar se abre el formulario de edición con los datos rellenados
                            final updated = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PlaceFormScreen(placeToEdit: place),
                              ),
                            );
                            if (updated == true) {
                              _fetchHostPlaces();
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                // Primera foto
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    place.primeraFoto,
                                    width: 100,
                                    height: 90,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      width: 100,
                                      height: 90,
                                      color: Colors.grey.shade200,
                                      child: const Icon(Icons.home, color: Colors.grey, size: 36),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),

                                // Nombre, Ciudad y Precio por noche
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        place.nombre,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: AppTheme.textPrimary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.location_on, size: 14, color: AppTheme.primary),
                                          const SizedBox(width: 4),
                                          Text(
                                            place.ciudad,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: AppTheme.textSecondary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '${place.precioNoche.toStringAsFixed(0)} \$',
                                            style: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.primary,
                                            ),
                                          ),
                                          const Row(
                                            children: [
                                              Text(
                                                'Editar',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppTheme.secondary,
                                                ),
                                              ),
                                              Icon(Icons.edit_outlined, size: 16, color: AppTheme.secondary),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

      // ==========================================
      // BOTÓN FLOTANTE [+] PARA AGREGAR NUEVOS LUGARES
      // Requisito específico: "También se mostrará un botón para agregar nuevos lugares."
      // ==========================================
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final added = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const PlaceFormScreen()),
          );
          if (added == true) {
            _fetchHostPlaces();
          }
        },
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Agregar Lugar',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
