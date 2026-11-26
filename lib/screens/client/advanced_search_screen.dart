import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../models/search_filter_model.dart';
import '../../providers/places_provider.dart';
import '../../widgets/counter_selector.dart';
import '../../widgets/custom_text_field.dart';
import 'search_results_screen.dart';

class AdvancedSearchScreen extends StatefulWidget {
  final SearchFilterModel? initialFilter;

  const AdvancedSearchScreen({super.key, this.initialFilter});

  @override
  State<AdvancedSearchScreen> createState() => _AdvancedSearchScreenState();
}

class _AdvancedSearchScreenState extends State<AdvancedSearchScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ciudadController;
  late TextEditingController _fechaLlegadaController;
  late TextEditingController _fechaSalidaController;
  late TextEditingController _precioMaxController;

  DateTime? _fechaLlegada;
  DateTime? _fechaSalida;
  int _huespedes = 1;
  int _camas = 1;
  int _banos = 1;
  int _habitaciones = 1;
  bool _tieneWifi = false;
  bool _tieneParqueo = false;
  int _vehiculosParqueo = 1;

  @override
  void initState() {
    super.initState();
    final f = widget.initialFilter ?? SearchFilterModel();
    _ciudadController = TextEditingController(text: f.ciudad);
    _fechaLlegada = f.fechaLlegada ?? DateTime.now().add(const Duration(days: 1));
    _fechaSalida = f.fechaSalida ?? DateTime.now().add(const Duration(days: 4));
    _huespedes = f.huespedes > 0 ? f.huespedes : 2;
    _camas = f.camas ?? 1;
    _banos = f.banos ?? 1;
    _habitaciones = f.habitaciones ?? 1;
    _tieneWifi = f.wifi ?? true;
    _tieneParqueo = f.tieneParqueo ?? false;
    _vehiculosParqueo = f.vehiculosParqueo ?? 1;

    _fechaLlegadaController = TextEditingController(
      text: DateFormat('dd/MM/yyyy').format(_fechaLlegada!),
    );
    _fechaSalidaController = TextEditingController(
      text: DateFormat('dd/MM/yyyy').format(_fechaSalida!),
    );
    _precioMaxController = TextEditingController(
      text: f.precioMax != null ? f.precioMax!.toStringAsFixed(0) : '',
    );
  }

  @override
  void dispose() {
    _ciudadController.dispose();
    _fechaLlegadaController.dispose();
    _fechaSalidaController.dispose();
    _precioMaxController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isCheckIn}) async {
    final now = DateTime.now();
    final initial = isCheckIn
        ? (_fechaLlegada ?? now)
        : (_fechaSalida ?? (_fechaLlegada?.add(const Duration(days: 1)) ?? now.add(const Duration(days: 1))));

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          _fechaLlegada = picked;
          _fechaLlegadaController.text = DateFormat('dd/MM/yyyy').format(picked);
          // Si salida es anterior a llegada, ajustarla
          if (_fechaSalida != null && _fechaSalida!.isBefore(picked)) {
            _fechaSalida = picked.add(const Duration(days: 1));
            _fechaSalidaController.text = DateFormat('dd/MM/yyyy').format(_fechaSalida!);
          }
        } else {
          _fechaSalida = picked;
          _fechaSalidaController.text = DateFormat('dd/MM/yyyy').format(picked);
        }
      });
    }
  }

  Future<void> _submitAdvancedSearch() async {
    if (!_formKey.currentState!.validate()) return;

    final filter = SearchFilterModel(
      ciudad: _ciudadController.text.trim(),
      fechaLlegada: _fechaLlegada,
      fechaSalida: _fechaSalida,
      huespedes: _huespedes,
      camas: _camas,
      banos: _banos,
      habitaciones: _habitaciones,
      wifi: _tieneWifi,
      tieneParqueo: _tieneParqueo,
      vehiculosParqueo: _tieneParqueo ? _vehiculosParqueo : 0,
      precioMax: double.tryParse(_precioMaxController.text.trim()),
    );

    final placesProvider = Provider.of<PlacesProvider>(context, listen: false);
    await placesProvider.advancedSearch(filter);

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SearchResultsScreen(
          filter: filter,
          title: 'Resultados Búsqueda Avanzada',
        ),
      ),
    );
  }

  void _resetFilters() {
    setState(() {
      _ciudadController.clear();
      _huespedes = 1;
      _camas = 1;
      _banos = 1;
      _habitaciones = 1;
      _tieneWifi = false;
      _tieneParqueo = false;
      _vehiculosParqueo = 1;
      _precioMaxController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final placesProvider = Provider.of<PlacesProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Búsqueda Avanzada'),
        actions: [
          TextButton(
            onPressed: _resetFilters,
            child: const Text(
              'Limpiar',
              style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Ciudad
                CustomTextField(
                  controller: _ciudadController,
                  label: 'Ciudad o Destino',
                  hint: 'Ej. Santa Cruz, La Paz, Cochabamba...',
                  prefixIcon: Icons.location_city_outlined,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Por favor ingresa la ciudad';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Fechas Llegada / Salida
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _fechaLlegadaController,
                        label: 'Fecha de llegada',
                        hint: 'dd/mm/aaaa',
                        prefixIcon: Icons.calendar_today_outlined,
                        readOnly: true,
                        onTap: () => _pickDate(isCheckIn: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        controller: _fechaSalidaController,
                        label: 'Fecha de salida',
                        hint: 'dd/mm/aaaa',
                        prefixIcon: Icons.event_available_outlined,
                        readOnly: true,
                        onTap: () => _pickDate(isCheckIn: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                const Divider(height: 32),
                const Text(
                  'Capacidad y Espacios',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),

                // Huéspedes
                CounterSelector(
                  title: 'Cantidad de huéspedes',
                  subtitle: 'Número total de personas',
                  value: _huespedes,
                  min: 1,
                  max: 20,
                  onChanged: (val) => setState(() => _huespedes = val),
                ),
                const Divider(height: 16),

                // Habitaciones
                CounterSelector(
                  title: 'Cantidad de habitaciones',
                  subtitle: 'Dormitorios disponibles',
                  value: _habitaciones,
                  min: 1,
                  max: 10,
                  onChanged: (val) => setState(() => _habitaciones = val),
                ),
                const Divider(height: 16),

                // Camas
                CounterSelector(
                  title: 'Cantidad de camas',
                  subtitle: 'Camas para los huéspedes',
                  value: _camas,
                  min: 1,
                  max: 15,
                  onChanged: (val) => setState(() => _camas = val),
                ),
                const Divider(height: 16),

                // Baños
                CounterSelector(
                  title: 'Cantidad de baños',
                  subtitle: 'Completos o de visitas',
                  value: _banos,
                  min: 1,
                  max: 10,
                  onChanged: (val) => setState(() => _banos = val),
                ),

                const Divider(height: 32),
                const Text(
                  'Servicios y Comodidades',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),

                // Wi-Fi
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.wifi, color: AppTheme.primary),
                  title: const Text(
                    'Tiene Wi-Fi',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  subtitle: const Text(
                    'Conexión a internet inalámbrica',
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                  value: _tieneWifi,
                  activeThumbColor: AppTheme.primary,
                  onChanged: (val) => setState(() => _tieneWifi = val),
                ),
                const Divider(height: 16),

                // Parqueo
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.directions_car_outlined, color: AppTheme.primary),
                  title: const Text(
                    'Tiene Parqueo',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  subtitle: const Text(
                    'Estacionamiento seguro en las instalaciones',
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                  value: _tieneParqueo,
                  activeThumbColor: AppTheme.primary,
                  onChanged: (val) => setState(() => _tieneParqueo = val),
                ),

                if (_tieneParqueo) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: CounterSelector(
                      title: 'Vehículos para parqueo',
                      subtitle: 'Cantidad de autos que caben',
                      value: _vehiculosParqueo,
                      min: 1,
                      max: 5,
                      onChanged: (val) => setState(() => _vehiculosParqueo = val),
                    ),
                  ),
                ],

                const Divider(height: 32),
                const Text(
                  'Precio',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),

                // Precio Máximo
                CustomTextField(
                  controller: _precioMaxController,
                  label: 'Precio máximo por noche (\$USD)',
                  hint: 'Ej. 100',
                  prefixIcon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 30),

                // Botón Buscar
                ElevatedButton(
                  onPressed: placesProvider.isLoading ? null : _submitAdvancedSearch,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: placesProvider.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text(
                          'Buscar Alojamientos con Filtros',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
