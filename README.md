# Airbnb Clone - Programación de Aplicaciones Móviles 2

Aplicación móvil desarrollada en **Flutter** y **Dart** correspondiente al clon de Airbnb para **Clientes** y **Arrendatarios**.

---

## 🚀 Módulos Implementados

### 1. Autenticación y Acceso
- **Inicio de Sesión (`LoginScreen`)**: Selector de rol (Cliente / Arrendatario), validaciones de correo y contraseña.
- **Registro de Cliente (`RegisterClientScreen`)**: `POST /cliente/registro`.
- **Registro de Arrendatario (`RegisterHostScreen`)**: `POST /arrendatario/registro`.
- **Persistencia de sesión**: `SharedPreferences` para mantener la sesión iniciada.
- **Alternador de rol**: Botones en el AppBar para alternar rápidamente entre "Modo Cliente" y "Modo Anfitrión".

### 2. Módulo del Cliente
- **Pantalla Principal (`ClientHomeScreen`)**:
  - Buscador por ciudad (con accesos directos a ciudades de Bolivia: Santa Cruz, La Paz, Cochabamba, Sucre, Tarija).
  - Selector de fechas de llegada y salida (`DatePicker`).
  - Contador de huéspedes (+ / -).
  - Botón **Buscar** (`POST /lugares/search`).
  - Botón **Búsqueda Avanzada** (`POST /lugares/advancedsearch`).
  - Botón **Ver Reservas** (`GET /reservas/cliente/:id`).
- **Resultados y Mapa (`SearchResultsScreen` & `MockMapViewScreen`)**:
  - Lista de alojamientos con primera foto, nombre, descripción, capacidad y precio por noche.
  - Botón **"Vista de mapa"** para ver marcadores interactivos con los precios (\$50, \$65, etc.).
  - Botón **"Vista de lista"** para volver a los resultados.
- **Detalle del Alojamiento (`PlaceDetailScreen`)**:
  - Foto principal más grande y carrusel de fotos pequeñas; al tocar una pequeña se muestra en grande.
  - Capacidad: personas, camas, baños, habitaciones.
  - Anfitrión, descripción completa y servicios (Wi-Fi y parqueo con cantidad de vehículos).
  - Conexión a `GET /lugares/:id`.
- **Confirmación de Reserva (`ConfirmReservationScreen`)**:
  - Cálculo de noches $\times$ precio por noche.
  - Suma de costo de limpieza + cobro por servicio (\$15 fijo).
  - Cálculo del total a pagar (ej. \$250 + \$30 + \$15 = \$295).
  - Envío al endpoint `POST /reservas`.
- **Historial de Reservas (`ClientReservationsScreen`)**:
  - Tarjeta con primera foto, nombre, noches, total en \$, fechas de inicio y fin, anfitrión y personas (`GET /reservas/cliente/:id`).

### 3. Módulo del Arrendatario (Administración de Alojamientos)
- **Pantalla Principal del Arrendatario (`HostHomeScreen`)**:
  - Lista de todos los lugares disponibles para alquilar (`GET /lugares/arrendatario/:id`).
  - Cada tarjeta muestra: **primera foto**, **nombre**, **ciudad** y **precio por noche**.
  - Botón flotante **(+)** para agregar nuevos lugares.
  - Al presionar cualquier lugar existente, se abre en modo edición.
- **Formulario de Agregar y Editar Alojamientos (`PlaceFormScreen`)**:
  - **Fotografías**: Selector para agregar 1 o más fotos (por URL o sugerencias preset), previsualización y botón para eliminar.
  - **Datos completos**: Nombre, descripción, ciudad, personas, camas, baños, habitaciones, switch de Wi-Fi, switch de parqueo (y cantidad de vehículos), precio por noche y costo de limpieza.
  - **Selección de ubicación en mapa (`LocationPickerScreen`)**: Mapa interactivo donde el arrendatario puede tocar para colocar el pin marcador y confirmar latitud/longitud exactas o seleccionar por ciudad.
  - **Guardar en la API**: Envía `POST /lugares` para los datos base, seguido de `POST /lugares/:id/foto` para cada fotografía.
  - **Modo Edición**: Al editar un lugar existente, se rellenan todos sus datos y se habilita el botón **"Ver Reservas de este Lugar"**.
- **Reservas Recibidas por Alojamiento (`HostPlaceReservationsScreen`)**:
  - Conectado a `GET /reservas/lugar/:id`.
  - Tarjetas con: primera foto, cantidad de noches, fecha de llegada ("Inicio de..."), fecha de salida ("Fin de..."), nombre del cliente que reservó y precio total.

---

## ⚙️ Tolerancia a Fallos y Configuración del Servidor
- Si el túnel remoto `https://bnb-backend.loca.lt/` se encuentra inactivo (error `503 Service Unavailable`), la aplicación activa automáticamente el modo de respaldo de datos mock offline para permitir probar todos los flujos sin interrupciones.
- Se puede presionar el icono ⚙️ en el AppBar para cambiar dinámicamente la URL del backend (ej. IP local `http://192.168.1.X:3000` o `http://10.0.2.2:3000`).

---

## 🧪 Pruebas Automatizadas
Para ejecutar las pruebas:
```bash
flutter test
```
Resultados: **8/8 pruebas aprobadas (100%)**.

Para verificar el análisis de código:
```bash
dart analyze lib
```
Resultado: **0 errores, 0 advertencias**.
