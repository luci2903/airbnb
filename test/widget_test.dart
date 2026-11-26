import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:airbnb/main.dart';
import 'package:airbnb/models/place_model.dart';
import 'package:airbnb/models/search_filter_model.dart';
import 'package:airbnb/providers/auth_provider.dart';
import 'package:airbnb/providers/places_provider.dart';
import 'package:airbnb/screens/client/client_reservations_screen.dart';
import 'package:airbnb/screens/client/confirm_reservation_screen.dart';
import 'package:airbnb/screens/client/mock_map_view_screen.dart';
import 'package:airbnb/screens/client/place_detail_screen.dart';
import 'package:airbnb/screens/host/host_home_screen.dart';
import 'package:airbnb/screens/host/host_place_reservations_screen.dart';
import 'package:airbnb/screens/host/place_form_screen.dart';

void main() {
  testWidgets('Airbnb smoke test - App renders login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Iniciar Sesión'), findsWidgets);
    expect(find.text('Cliente'), findsOneWidget);
    expect(find.text('Arrendatario'), findsOneWidget);
    expect(find.text('Registrarse como Cliente'), findsOneWidget);
    expect(find.text('Registrarse como Arrendatario'), findsOneWidget);
  });

  testWidgets('PlaceDetailScreen displays place info, photos, and services', (WidgetTester tester) async {
    final testPlace = PlaceModel(
      nombre: 'Moderno Loft Equipetrol con Vista',
      descripcion: 'Hermoso loft con vista y piscina.',
      ciudad: 'Santa Cruz',
      cantidadPersonas: 4,
      cantidadCamas: 2,
      cantidadBanos: 2,
      cantidadHabitaciones: 2,
      tieneWifi: true,
      tieneParqueo: true,
      vehiculosParqueo: 1,
      precioNoche: 50.0,
      costoLimpieza: 30.0,
      anfitrionNombre: 'Juan Ramirez',
      fotos: [
        'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=900',
        'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=900',
      ],
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => PlacesProvider()),
        ],
        child: MaterialApp(
          home: PlaceDetailScreen(place: testPlace),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Moderno Loft Equipetrol con Vista'), findsWidgets);
    expect(find.textContaining('Juan Ramirez'), findsOneWidget);
    expect(find.text('Personas'), findsOneWidget);
    expect(find.text('Habitaciones'), findsOneWidget);
    expect(find.text('Camas'), findsOneWidget);
    expect(find.text('Baños'), findsOneWidget);
    expect(find.text('Tiene Wi-fi'), findsOneWidget);
    expect(find.textContaining('Parqueo: Para 1 vehículo(s)'), findsOneWidget);
    expect(find.text('Reservar'), findsOneWidget);
  });

  testWidgets('ConfirmReservationScreen correctly calculates nights, cleaning, service and total', (WidgetTester tester) async {
    final testPlace = PlaceModel(
      id: 1,
      nombre: 'Casa Colonial',
      descripcion: 'Casa espaciosa.',
      ciudad: 'Cochabamba',
      cantidadPersonas: 4,
      cantidadCamas: 2,
      cantidadBanos: 2,
      cantidadHabitaciones: 2,
      tieneWifi: true,
      tieneParqueo: true,
      precioNoche: 50.0,
      costoLimpieza: 30.0,
      anfitrionNombre: 'Juan Ramirez',
    );

    final filter = SearchFilterModel(
      ciudad: 'Cochabamba',
      fechaLlegada: DateTime(2026, 11, 4),
      fechaSalida: DateTime(2026, 11, 9), // 5 noches
      huespedes: 4,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
        ],
        child: MaterialApp(
          home: ConfirmReservationScreen(
            place: testPlace,
            filter: filter,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('5 Noches'), findsOneWidget);
    expect(find.text('\$250'), findsOneWidget);
    expect(find.text('Costo de limpieza'), findsOneWidget);
    expect(find.text('\$30'), findsOneWidget);
    expect(find.text('Cobro por el servicio'), findsOneWidget);
    expect(find.text('\$15'), findsOneWidget);
    expect(find.text('Total a pagar'), findsOneWidget);
    expect(find.text('\$295'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Confirmar Reserva'), findsOneWidget);
  });

  testWidgets('ClientReservationsScreen displays title and reservations', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
        ],
        child: const MaterialApp(
          home: ClientReservationsScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Reservas Anteriores'), findsOneWidget);
  });

  testWidgets('HostHomeScreen displays host places and add place button', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => PlacesProvider()),
        ],
        child: const MaterialApp(
          home: HostHomeScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Agregar Lugar'), findsOneWidget);
  });

  testWidgets('PlaceFormScreen allows creating new place with all fields', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
        ],
        child: const MaterialApp(
          home: PlaceFormScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Agregar Nuevo Lugar'), findsOneWidget);
    expect(find.text('Nombre del lugar'), findsOneWidget);
    expect(find.text('Descripción'), findsOneWidget);
    expect(find.text('Tiene Wi-fi'), findsOneWidget);
    expect(find.text('Tiene parqueo'), findsOneWidget);
    expect(find.text('Guardar Alojamiento'), findsOneWidget);
  });

  testWidgets('PlaceFormScreen in edit mode displays place data and view reservations button', (WidgetTester tester) async {
    final existingPlace = PlaceModel(
      id: 1,
      nombre: 'Moderno Loft Equipetrol con Vista',
      descripcion: 'Hermoso loft.',
      ciudad: 'Santa Cruz',
      cantidadPersonas: 4,
      cantidadCamas: 2,
      cantidadBanos: 2,
      cantidadHabitaciones: 2,
      tieneWifi: true,
      tieneParqueo: true,
      precioNoche: 65.0,
      costoLimpieza: 25.0,
      anfitrionNombre: 'Carlos Mendoza',
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
        ],
        child: MaterialApp(
          home: PlaceFormScreen(placeToEdit: existingPlace),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Editar Alojamiento'), findsOneWidget);
    expect(find.text('Guardar Cambios'), findsOneWidget);
    expect(find.text('Ver Reservas de este Lugar'), findsOneWidget);
  });

  testWidgets('HostPlaceReservationsScreen displays reservations received for place', (WidgetTester tester) async {
    final testPlace = PlaceModel(
      id: 1,
      nombre: 'Moderno Loft Equipetrol con Vista',
      descripcion: 'Hermoso loft.',
      ciudad: 'Santa Cruz',
      cantidadPersonas: 4,
      cantidadCamas: 2,
      cantidadBanos: 2,
      cantidadHabitaciones: 2,
      tieneWifi: true,
      tieneParqueo: true,
      precioNoche: 50.0,
      costoLimpieza: 25.0,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: HostPlaceReservationsScreen(place: testPlace),
      ),
    );
    await tester.pump();

    expect(find.textContaining('Reservas de "Moderno Loft Equipetrol con Vista"'), findsOneWidget);
  });

  testWidgets('MockMapViewScreen renders real map, price markers and vista de lista button', (WidgetTester tester) async {
    final testPlace = PlaceModel(
      id: 32,
      nombre: 'Cabaña Rústica en Samaipata',
      descripcion: 'Hermosa cabaña en las montañas de Samaipata.',
      ciudad: 'Samaipata',
      cantidadPersonas: 4,
      cantidadCamas: 3,
      cantidadBanos: 2,
      cantidadHabitaciones: 2,
      tieneWifi: true,
      tieneParqueo: true,
      precioNoche: 110.0,
      costoLimpieza: 20.0,
      latitud: -18.1789,
      longitud: -63.8741,
    );

    final filter = SearchFilterModel(ciudad: 'Samaipata');

    await tester.pumpWidget(
      MaterialApp(
        home: MockMapViewScreen(
          places: [testPlace],
          filter: filter,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Mapa de Samaipata'), findsOneWidget);
    expect(find.text('Vista de lista'), findsOneWidget);
    expect(find.text('\$110'), findsWidgets);
    expect(find.text('Cabaña Rústica en Samaipata'), findsOneWidget);
  });
}
