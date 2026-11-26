import 'package:flutter/material.dart';
import '../models/place_model.dart';
import '../models/search_filter_model.dart';
import '../services/places_service.dart';

class PlacesProvider extends ChangeNotifier {
  final PlacesService _placesService = PlacesService();

  List<PlaceModel> _places = [];
  SearchFilterModel _currentFilter = SearchFilterModel();
  bool _isLoading = false;
  String? _errorMessage;
  bool _isMapView = false;

  List<PlaceModel> get places => _places;
  SearchFilterModel get currentFilter => _currentFilter;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isMapView => _isMapView;

  // Realizar búsqueda simple
  Future<bool> search(SearchFilterModel filter) async {
    _currentFilter = filter.clone();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _placesService.searchLugares(filter);
    _isLoading = false;

    if (result.isSuccess && result.data != null) {
      _places = result.data!;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result.errorMessage ?? 'Error al buscar alojamientos';
      _places = [];
      notifyListeners();
      return false;
    }
  }

  // Realizar búsqueda avanzada
  Future<bool> advancedSearch(SearchFilterModel filter) async {
    _currentFilter = filter.clone();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _placesService.advancedSearchLugares(filter);
    _isLoading = false;

    if (result.isSuccess && result.data != null) {
      _places = result.data!;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result.errorMessage ?? 'Error en la búsqueda avanzada';
      _places = [];
      notifyListeners();
      return false;
    }
  }

  void toggleViewMode() {
    _isMapView = !_isMapView;
    notifyListeners();
  }

  void setMapView(bool value) {
    _isMapView = value;
    notifyListeners();
  }

  void clearResults() {
    _places = [];
    _errorMessage = null;
    notifyListeners();
  }
}
