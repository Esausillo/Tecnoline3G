# Tecnoline 3G

Universidad Tecnológica del Norte de Guanajuato · Desarrollo de Aplicaciones Móviles
Docente: Anastacio Rodriguez Garcia · Grupo: GTID235

**Integrantes**
- Aguilar Ortiz Gael Alejandro (1225100273)
- Guzmán Almaguer Esaú Rafael (1225100308)

## 1. Descripción breve

Tecnoline 3G es una app móvil para un taller de reparación de equipos (celulares, laptops, PC y tablets) de Dolores Hidalgo, Gto. Permite registrar equipos, asignarlos a un técnico, cambiar su estado en cada etapa (Recibido, En diagnóstico, En reparación, En control de calidad, Listo para entrega, Entregado), cotizar servicios, cobrar la entrega y notificar al cliente en cada cambio. El cliente también puede consultar su reparación con el folio, sin iniciar sesión.

El código sigue el modelo de dominio del proyecto: `Cliente`, `Equipo`, `Cita`, `Cotizacion`, `Servicio`, `Reparacion`, `Tecnico`, `HistorialEstado`, `Notificacion` y el enum `Etapa`, con las multiplicidades del diagrama.

## 2. Los 3 tipos de usuario y sus dashboards

| Rol | Dashboard | Qué puede hacer |
|---|---|---|
| **Administrador** | Inicio con estadísticas de todo el taller (equipos en taller, en diagnóstico, reparando, listos) y pestañas Inicio, Equipos, Clientes y Perfil | Registrar equipos, ver todos los equipos, cambiar estados, cobrar entregas, administrar clientes, repuestos, reportes y usuarios |
| **Técnico (operador)** | Inicio con estadísticas solo de los equipos que tiene asignados y pestañas Inicio, Equipos y Perfil | Ver sus equipos, cambiar estado y dejar notas (sin marcar "Entregado"), ver repuestos y sus tareas del día |
| **Cliente** | "Mis equipos" y pestañas Mis equipos, Consultar y Perfil | Ver solo sus equipos, seguir el avance, aprobar o rechazar cotizaciones y consultar por folio |

**Cuentas de prueba**

| Rol | Correo | Contraseña |
|---|---|---|
| Admin | `admin@tecnoline.com` | `admin123` |
| Técnico (Carlos) | `carlos@tecnoline.com` | `tecnico123` |
| Técnico (Laura) | `laura@tecnoline.com` | `tecnico123` |
| Cliente (Ana) | `ana@correo.com` | `cliente123` |
| Cliente (Luis) | `luis@correo.com` | `cliente123` |

Los permisos se aplican en dos capas: se oculta lo que el rol no puede usar (pestañas y botones) y `abrirOrden()` elige la pantalla según el rol y el estado de la orden. Además, cada rol solo recibe de `AppState.visibles` las reparaciones que le corresponden.

## 3. Manejo de estado elegido (y por qué)

Se usa **`ChangeNotifier` con `ListenableBuilder`** (incluidos en Flutter), con una clase central `AppState` (`lib/data/app_state.dart`) expuesta como instancia única.

Por qué:
- **Sin dependencias externas:** no hace falta Provider, Riverpod ni Bloc, así que el proyecto es más simple de instalar y de explicar.
- **El tamaño del proyecto lo permite:** hay un solo estado compartido (sesión, reparaciones, clientes, repuestos y notificaciones) y las pantallas solo necesitan reaccionar cuando cambia.
- **Se actualiza solo:** al cambiar un estado, cobrar o agregar un cliente, `notifyListeners()` reconstruye las pantallas que lo muestran (contadores del inicio, listas y notificaciones).
- **Respeta el modelo:** la lógica de negocio vive en las clases del dominio (`Reparacion.cambiarEstatus()` registra el `HistorialEstado` y genera la `Notificacion`) y `AppState` solo las coordina.

Limitación: los datos viven en memoria y se reinician al cerrar la app. El siguiente paso sería conectar SQLite o Firebase a `AppState` sin cambiar las pantallas.

## 4. Cómo ejecutar la app

Requisitos: Flutter 3.10 o superior (Dart 3), Android Studio o el SDK de Android y un emulador o celular con depuración USB.

```bash
# 1. Clonar o descargar el proyecto y entrar a la carpeta
cd tecnoline3g

# 2. Instalar dependencias
flutter pub get

# 3. Ver dispositivos disponibles
flutter devices

# 4. Ejecutar (con emulador o celular conectado)
flutter run -d <id_del_dispositivo>
```

Para abrir el emulador:
```bash
flutter emulators --launch medium_phone
```

Para generar el APK e instalarlo en un celular:
```bash
flutter build apk --release
# Resultado: build/app/outputs/flutter-apk/app-release.apk
```

Estructura principal:
```
lib/
├── main.dart
├── core/       (tema, widgets reutilizables, navegación por rol)
├── models/     (clases del modelo de dominio, Rol y Usuario)
├── data/       (AppState: estado y datos de ejemplo)
└── screens/    (pantallas)
assets/logo.png
```

## 5. Demostración al docente

- Dispositivo/emulador usado: Android · Xiaomi/Redmi 23122PCD1G · Android 14 (API 34) [confirma si fue este o el emulador Medium Phone]
- Fecha y modalidad de la demostración: [DD/MM/2026] · [presencial / videollamada]

## 6. Screenshots

### Splashscreen
![Splash](screenshots/01-splash.jpeg)

### Autenticación
![Login](screenshots/02-login.jpeg)
![Registro](screenshots/02-login.jpeg)

### Dashboards
![Dashboard Admin](screenshots/04-dashboard-admin.jpeg)
![Dashboard Cliente](screenshots/05-dashboard-cliente.jpeg)
![Dashboard Operador](screenshots/06-dashboard-operador.jpeg)

### Listas
![Lista principal](screenshots/07-lista-principal.jpg)
![Lista detalle](screenshots/08-lista-detalle.jpg)
![Estado vacío](screenshots/09-lista-vacia.jpg)

### Evidencia funcional
![Foto equipo](screenshots/11-foto-equipo.jpg)
![Navegación](screenshots/12-navegacion.jpg)