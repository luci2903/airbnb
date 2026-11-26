import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../models/place_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/places_service.dart';
import '../../widgets/counter_selector.dart';
import '../../widgets/custom_text_field.dart';
import 'host_place_reservations_screen.dart';
import 'location_picker_screen.dart';

class PlaceFormScreen extends StatefulWidget {
  final PlaceModel? placeToEdit;

  const PlaceFormScreen({
    super.key,
    this.placeToEdit,
  });

  @override
  State<PlaceFormScreen> createState() => _PlaceFormScreenState();
}

class _PlaceFormScreenState extends State<PlaceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final PlacesService _placesService = PlacesService();

  late TextEditingController _nombreController;
  late TextEditingController _descripcionController;
  late TextEditingController _ciudadController;
  late TextEditingController _precioNocheController;
  late TextEditingController _costoLimpiezaController;

  int _cantidadPersonas = 2;
  int _cantidadCamas = 1;
  int _cantidadBanos = 1;
  int _cantidadHabitaciones = 1;
  bool _tieneWifi = true;
  bool _tieneParqueo = false;
  int _vehiculosParqueo = 1;

  double _latitud = -17.7833;
  double _longitud = -63.1821;

  List<String> _fotos = [];
  final ImagePicker _picker = ImagePicker();
  final Map<String, Uint8List> _fotoBytesMap = {};
  final Map<String, String> _fotoNameMap = {};
  bool _isSaving = false;

  bool get _isEditing => widget.placeToEdit != null;

  final List<Map<String, String>> _fotosSugeridas = [
    {
      'titulo': 'Loft / Sala',
      'url': 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=900&auto=format&fit=crop&q=80',
    },
    {
      'titulo': 'Sala Moderna',
      'url': 'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=900&auto=format&fit=crop&q=80',
    },
    {
      'titulo': 'Dormitorio Suite',
      'url': 'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=900&auto=format&fit=crop&q=80',
    },
    {
      'titulo': 'Cocina Equipada',
      'url': 'https://images.unsplash.com/photo-1502005229762-ee1b2da97e06?w=900&auto=format&fit=crop&q=80',
    },
    {
      'titulo': 'Casa / Jardín',
      'url': 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=900&auto=format&fit=crop&q=80',
    },
    {
      'titulo': 'Piscina / Lujo',
      'url': 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=900&auto=format&fit=crop&q=80',
    },
    {
      'titulo': 'Cabaña Rústica',
      'url': 'https://images.unsplash.com/photo-1580587771525-78b9dba3b914?w=900&auto=format&fit=crop&q=80',
    },
    {
      'titulo': 'Baño Elegante',
      'url': 'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?w=900&auto=format&fit=crop&q=80',
    },
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.placeToEdit;

    _nombreController = TextEditingController(text: p?.nombre ?? '');
    _descripcionController = TextEditingController(text: p?.descripcion ?? '');
    _ciudadController = TextEditingController(text: p?.ciudad ?? 'Santa Cruz');
    _precioNocheController = TextEditingController(
      text: p != null ? p.precioNoche.toStringAsFixed(0) : '50',
    );
    _costoLimpiezaController = TextEditingController(
      text: p != null ? p.costoLimpieza.toStringAsFixed(0) : '25',
    );

    if (p != null) {
      _cantidadPersonas = p.cantidadPersonas;
      _cantidadCamas = p.cantidadCamas;
      _cantidadBanos = p.cantidadBanos;
      _cantidadHabitaciones = p.cantidadHabitaciones;
      _tieneWifi = p.tieneWifi;
      _tieneParqueo = p.tieneParqueo;
      _vehiculosParqueo = p.vehiculosParqueo > 0 ? p.vehiculosParqueo : 1;
      _latitud = p.latitud ?? -17.7833;
      _longitud = p.longitud ?? -63.1821;
      _fotos = List<String>.from(p.fotos.isNotEmpty ? p.fotos : [p.primeraFoto]);
    } else {
      // Iniciar con 1 foto por defecto sugerida
      _fotos = [_fotosSugeridas.first['url']!];
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _ciudadController.dispose();
    _precioNocheController.dispose();
    _costoLimpiezaController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarDeGaleria() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _fotos.add(image.path);
          _fotoBytesMap[image.path] = bytes;
          _fotoNameMap[image.path] = image.name.isNotEmpty ? image.name : 'foto.jpg';
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('¡Fotografía agregada desde tus archivos!'),
              backgroundColor: AppTheme.success,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al seleccionar imagen: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _mostrarGaleriaSugerida() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Fotos Sugeridas de Airbnb'),
        content: SizedBox(
          width: 450,
          child: SingleChildScrollView(
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _fotosSugeridas.map((sugerida) {
                final url = sugerida['url']!;
                final titulo = sugerida['titulo']!;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _fotos.add(url);
                    });
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Foto "$titulo" agregada'),
                        backgroundColor: AppTheme.success,
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  child: Container(
                    width: 130,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.network(
                          url,
                          width: 130,
                          height: 85,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            height: 85,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.image, color: Colors.grey),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                          child: Text(
                            titulo,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoUrl() {
    final urlController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Ingresar URL de Imagen'),
        content: TextField(
          controller: urlController,
          decoration: const InputDecoration(
            hintText: 'https://images.unsplash.com/...',
            prefixIcon: Icon(Icons.link),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final url = urlController.text.trim();
              if (url.isNotEmpty) {
                setState(() {
                  _fotos.add(url);
                });
                Navigator.pop(ctx);
              }
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  void _abrirDialogoAgregarFoto() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'Agregar Fotografía',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.photo_library_rounded, color: AppTheme.primary, size: 26),
                ),
                title: const Text(
                  'Subir desde mi dispositivo / galería',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                subtitle: const Text('Seleccionar archivo de imagen de tu computadora o teléfono'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(ctx);
                  _seleccionarDeGaleria();
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.secondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.collections_rounded, color: AppTheme.secondary, size: 26),
                ),
                title: const Text(
                  'Elegir de fotos sugeridas de Airbnb',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                subtitle: const Text('Loft, sala, suite, cocina, piscina, cabaña...'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(ctx);
                  _mostrarGaleriaSugerida();
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.link_rounded, color: Colors.blue, size: 26),
                ),
                title: const Text(
                  'Ingresar enlace URL de internet',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                subtitle: const Text('Pegar enlace directo de una fotografía web'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(ctx);
                  _mostrarDialogoUrl();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _abrirSelectorUbicacion() async {
    final result = await Navigator.push<LocationPickerResult>(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initialLat: _latitud,
          initialLng: _longitud,
          initialCity: _ciudadController.text.trim(),
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _latitud = result.latitud;
        _longitud = result.longitud;
        _ciudadController.text = result.ciudad;
      });
    }
  }

  Future<void> _guardarAlojamiento() async {
    if (!_formKey.currentState!.validate()) return;

    if (_fotos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor agrega al menos una fotografía del lugar'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    final placeData = PlaceModel(
      id: widget.placeToEdit?.id,
      nombre: _nombreController.text.trim(),
      descripcion: _descripcionController.text.trim(),
      ciudad: _ciudadController.text.trim(),
      cantidadPersonas: _cantidadPersonas,
      cantidadCamas: _cantidadCamas,
      cantidadBanos: _cantidadBanos,
      cantidadHabitaciones: _cantidadHabitaciones,
      tieneWifi: _tieneWifi,
      tieneParqueo: _tieneParqueo,
      vehiculosParqueo: _tieneParqueo ? _vehiculosParqueo : 0,
      precioNoche: double.tryParse(_precioNocheController.text.trim()) ?? 50.0,
      costoLimpieza: double.tryParse(_costoLimpiezaController.text.trim()) ?? 25.0,
      anfitrionNombre: user?.nombre ?? 'Anfitrión',
      idArrendatario: user?.id ?? 1,
      latitud: _latitud,
      longitud: _longitud,
      fotos: _fotos,
    );

    final res = _isEditing
        ? await _placesService.actualizarLugar(
            placeData,
            fotoBytesMap: _fotoBytesMap,
            fotoNameMap: _fotoNameMap,
          )
        : await _placesService.crearLugar(
            placeData,
            fotoBytesMap: _fotoBytesMap,
            fotoNameMap: _fotoNameMap,
          );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (res.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? '¡Alojamiento actualizado con éxito!' : '¡Alojamiento publicado con éxito!'),
          backgroundColor: AppTheme.success,
        ),
      );
      Navigator.pop(context, true); // Vuelve a la pantalla anterior
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.errorMessage ?? 'Error al guardar el alojamiento'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildPhotoThumbnail(String photoUrl) {
    if (_fotoBytesMap.containsKey(photoUrl)) {
      return Image.memory(
        _fotoBytesMap[photoUrl]!,
        width: 110,
        height: 110,
        fit: BoxFit.cover,
      );
    }
    return Image.network(
      photoUrl,
      width: 110,
      height: 110,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        width: 110,
        height: 110,
        color: Colors.grey.shade300,
        child: const Icon(Icons.broken_image, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Alojamiento' : 'Agregar Nuevo Lugar'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ==========================================
              // SECCIÓN: FOTOGRAFÍAS (1 O MÁS FOTOS)
              // ==========================================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Fotos del lugar (${_fotos.length})',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                  ),
                  TextButton.icon(
                    onPressed: _abrirDialogoAgregarFoto,
                    icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                    label: const Text('Agregar Foto'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Carrusel de fotos agregadas con botón para eliminar
              SizedBox(
                height: 110,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _fotos.length + 1,
                  separatorBuilder: (context, index) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    if (index == _fotos.length) {
                      // Botón [+] al final de la lista
                      return GestureDetector(
                        onTap: _abrirDialogoAgregarFoto,
                        child: Container(
                          width: 100,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add, size: 32, color: AppTheme.primary),
                              SizedBox(height: 4),
                              Text('Agregar', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                            ],
                          ),
                        ),
                      );
                    }

                    final photoUrl = _fotos[index];
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _buildPhotoThumbnail(photoUrl),
                        ),
                        // Botón eliminar foto
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () {
                              if (_fotos.length > 1) {
                                setState(() {
                                  _fotos.removeAt(index);
                                });
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Debes conservar al menos 1 fotografía')),
                                );
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, size: 16, color: Colors.white),
                            ),
                          ),
                        ),
                        if (index == 0)
                          Positioned(
                            bottom: 4,
                            left: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Principal',
                                style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              const Divider(),

              // ==========================================
              // SECCIÓN: DATOS GENERALES
              // ==========================================
              const Text(
                'Información del Alojamiento',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 14),

              // Nombre del lugar
              CustomTextField(
                controller: _nombreController,
                label: 'Nombre del lugar',
                hint: 'Ej. Moderno Loft Equipetrol con Vista',
                prefixIcon: Icons.home_outlined,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Ingresa el nombre del lugar';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Descripción
              CustomTextField(
                controller: _descripcionController,
                label: 'Descripción',
                hint: 'Pequeña descripción con las comodidades y detalles...',
                prefixIcon: Icons.description_outlined,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Ingresa una descripción';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Ciudad
              CustomTextField(
                controller: _ciudadController,
                label: 'Ciudad',
                hint: 'Ej. Santa Cruz, La Paz, Cochabamba...',
                prefixIcon: Icons.location_city_outlined,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Ingresa la ciudad';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const Divider(),

              // ==========================================
              // SECCIÓN: CAPACIDAD Y ESPACIOS
              // ==========================================
              const Text(
                'Capacidad y Espacios',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),

              CounterSelector(
                title: 'Cantidad de personas que pueden alojarse',
                value: _cantidadPersonas,
                min: 1,
                max: 20,
                onChanged: (val) => setState(() => _cantidadPersonas = val),
              ),
              const Divider(height: 12),

              CounterSelector(
                title: 'Cantidad de camas que tiene',
                value: _cantidadCamas,
                min: 1,
                max: 15,
                onChanged: (val) => setState(() => _cantidadCamas = val),
              ),
              const Divider(height: 12),

              CounterSelector(
                title: 'Cantidad de baños que tiene',
                value: _cantidadBanos,
                min: 1,
                max: 10,
                onChanged: (val) => setState(() => _cantidadBanos = val),
              ),
              const Divider(height: 12),

              CounterSelector(
                title: 'Cantidad de habitaciones que tiene',
                value: _cantidadHabitaciones,
                min: 1,
                max: 10,
                onChanged: (val) => setState(() => _cantidadHabitaciones = val),
              ),
              const SizedBox(height: 16),
              const Divider(),

              // ==========================================
              // SECCIÓN: SERVICIOS (WI-FI Y PARQUEO)
              // ==========================================
              const Text(
                'Servicios',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),

              // Wi-Fi
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.wifi, color: AppTheme.primary),
                title: const Text('Tiene Wi-fi', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                value: _tieneWifi,
                activeThumbColor: AppTheme.primary,
                onChanged: (val) => setState(() => _tieneWifi = val),
              ),
              const Divider(height: 12),

              // Parqueo
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.directions_car_outlined, color: AppTheme.primary),
                title: const Text('Tiene parqueo', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                value: _tieneParqueo,
                activeThumbColor: AppTheme.primary,
                onChanged: (val) => setState(() => _tieneParqueo = val),
              ),

              if (_tieneParqueo)
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: CounterSelector(
                    title: '¿Para cuántos vehículos?',
                    value: _vehiculosParqueo,
                    min: 1,
                    max: 8,
                    onChanged: (val) => setState(() => _vehiculosParqueo = val),
                  ),
                ),
              const SizedBox(height: 16),
              const Divider(),

              // ==========================================
              // SECCIÓN: TARIFAS Y COSTOS
              // ==========================================
              const Text(
                'Precios y Tarifas',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _precioNocheController,
                      label: 'Precio por noche (\$USD)',
                      hint: 'Ej. 50',
                      prefixIcon: Icons.attach_money,
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'Ingresa el precio';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      controller: _costoLimpiezaController,
                      label: 'Costo de limpieza (\$USD)',
                      hint: 'Ej. 25',
                      prefixIcon: Icons.cleaning_services_outlined,
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'Ingresa el costo';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(),

              // ==========================================
              // SECCIÓN: UBICACIÓN EN EL MAPA
              // ==========================================
              const Text(
                'Ubicación exacta en el mapa',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: AppTheme.primary, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _ciudadController.text.isNotEmpty ? _ciudadController.text : 'Ubicación seleccionada',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            'Lat: ${_latitud.toStringAsFixed(4)}, Long: ${_longitud.toStringAsFixed(4)}',
                            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _abrirSelectorUbicacion,
                      icon: const Icon(Icons.map_outlined, size: 16),
                      label: const Text('Elegir en mapa'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ==========================================
              // BOTÓN GUARDAR (ENVÍA AL API Y VUELVE)
              // ==========================================
              ElevatedButton(
                onPressed: _isSaving ? null : _guardarAlojamiento,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                      )
                    : Text(
                        _isEditing ? 'Guardar Cambios' : 'Guardar Alojamiento',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
              ),
              const SizedBox(height: 14),

              // ==========================================
              // BOTÓN "VER RESERVAS" (SI ESTÁ EDITANDO)
              // Requisito específico: "Al seleccionar un lugar debe mostrarse el mismo formulario...
              // También aparecerá el botón 'ver reservas' el cuál llevará a una lista de reservas para ese lugar."
              // ==========================================
              if (_isEditing)
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HostPlaceReservationsScreen(
                          place: widget.placeToEdit!,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.calendar_month, color: AppTheme.secondary, size: 20),
                  label: const Text(
                    'Ver Reservas de este Lugar',
                    style: TextStyle(color: AppTheme.secondary, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppTheme.secondary, width: 1.5),
                  ),
                ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
