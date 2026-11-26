import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../models/search_filter_model.dart';
import '../../providers/places_provider.dart';
import '../../widgets/place_card.dart';
import 'mock_map_view_screen.dart';
import 'place_detail_screen.dart';

class SearchResultsScreen extends StatelessWidget {
  final SearchFilterModel filter;
  final String title;

  const SearchResultsScreen({
    super.key,
    required this.filter,
    this.title = 'Resultados de Búsqueda',
  });

  @override
  Widget build(BuildContext context) {
    final placesProvider = Provider.of<PlacesProvider>(context);
    final places = placesProvider.places;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (places.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.map_outlined),
              tooltip: 'Vista de mapa',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MockMapViewScreen(
                      places: places,
                      filter: filter,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      body: placesProvider.isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Buscando alojamientos...', style: TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
            )
          : places.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text(
                          'No se encontraron alojamientos',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          filter.ciudad.isNotEmpty
                              ? 'No hay alojamientos disponibles en "${filter.ciudad}" para los filtros seleccionados.'
                              : 'Intenta modificar tus criterios o fechas de búsqueda.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Modificar búsqueda'),
                        ),
                      ],
                    ),
                  ),
                )
              : Stack(
                  children: [
                    // ==========================================
                    // LISTA DE LUGARES QUE CORRESPONDEN
                    // "La lista deberá mostrar la primera foto del lugar, el nombre,
                    // la descripción, la cantidad de personas que alberga y el precio por noche."
                    // ==========================================
                    ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                      itemCount: places.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${places.length} alojamiento${places.length > 1 ? "s" : ""} encontrado${places.length > 1 ? "s" : ""}',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                if (filter.ciudad.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      filter.ciudad,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.primary,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }

                        final place = places[index - 1];
                        return PlaceCard(
                          place: place,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PlaceDetailScreen(
                                  place: place,
                                  filter: filter,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),

                    // ==========================================
                    // BOTÓN INFERIOR "VISTA DE MAPA"
                    // Requisito específico: "También debajo de la lista debería tener un botón
                    // que diga 'Vista de mapa' que muestre los mismos datos en un mapa..."
                    // ==========================================
                    Positioned(
                      bottom: 22,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MockMapViewScreen(
                                  places: places,
                                  filter: filter,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.map_outlined, size: 18),
                          label: const Text('Vista de mapa'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.textPrimary,
                            foregroundColor: Colors.white,
                            elevation: 6,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
