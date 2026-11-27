# Tecnoline 3G

Universidad Tecnológica del Norte de Guanajuato · Desarrollo de Aplicaciones Móviles
Docente: Anastacio Rodriguez Garcia · Grupo: GTID241

**Integrantes**
- Aguilar Ortiz Gael Alejandro (1225100273)
- Guzmán Almaguer Esaú Rafael (1225100308)

## 1. Descripción breve

Tecnoline 3G es una app móvil para un taller de reparación de equipos (celulares, laptops, PC y tablets) de Dolores Hidalgo, Gto. Permite dar de alta una reparación en un solo paso (cliente, celular, equipo, falla, precio y anticipo), asignarla a un técnico, cambiar su etapa (Recibido, En diagnóstico, En reparación, En control de calidad, Listo para entrega, Entregado), cotizar servicios, agendar citas y avisar al cliente por WhatsApp con un mensaje ya redactado. El cliente puede registrarse, seguir su reparación y consultar por folio sin iniciar sesión.

El código sigue el modelo de dominio del proyecto: `Cliente`, `Equipo`, `Cita`, `Cotizacion`, `Servicio`, `Reparacion`, `Tecnico`, `HistorialEstado`, `Notificacion` y el enum `Etapa`, con las multiplicidades del diagrama.

## 2. Los 3 tipos de usuario y sus dashboards

| Rol | Dashboard | Qué puede hacer |
|---|---|---|
| **Administrador** | Reparaciones pendientes, citas próximas, cotizaciones solicitadas y accesos a servicios, técnicos y reparaciones | Alta de reparación, cobrar entregas, administrar servicios, técnicos, clientes, repuestos y reportes, restablecer contraseñas |
| **Técnico (operador)** | Reparaciones asignadas agrupadas por etapa, citas del día y diagnósticos pendientes | Registrar diagnóstico, recomendar servicios y actualizar la etapa de sus reparaciones |
| **Cliente** | Reparación activa con su etapa y fecha de entrega, próxima cita y notificaciones | Cotizar, agendar citas, ver sus equipos y reparaciones, aprobar o rechazar cotizaciones y editar su perfil |

**Primer arranque:** la app no trae datos precargados. Al abrirla por primera vez pide crear la cuenta del administrador y desde ahí se da de alta el taller. Los técnicos los crea el administrador y los clientes se registran desde el login.

Los permisos se aplican en dos capas: se oculta lo que el rol no puede usar y `abrirOrden()` elige la pantalla según el rol. Además, cada rol solo recibe de `AppState.visibles` las reparaciones que le corresponden.

## 3. Manejo de estado elegido (y por qué)

Se usa **`ChangeNotifier` con `ListenableBuilder`** (incluidos en Flutter), con una clase central `AppState` (`lib/data/app_state.dart`) expuesta como instancia única.

Por qué:
- **Sin dependencias extra para el estado:** no hace falta Provider, Riverpod ni Bloc, así que el proyecto es más simple de instalar y de explicar.
- **Un solo estado compartido:** sesión, reparaciones, clientes, citas y notificaciones. Las pantallas solo reaccionan cuando cambia.
- **Se actualiza solo:** `notifyListeners()` reconstruye contadores, listas y notificaciones tras cada cambio.
- **Respeta el modelo:** la lógica vive en las clases del dominio (`Reparacion.cambiarEstatus()` valida la transición, registra el `HistorialEstado` y genera la `Notificacion`); `AppState` solo las coordina.

**Base de datos:** los datos se guardan en **SQLite** (`sqflite`). `AppState` carga la base al iniciar y guarda cada cambio al instante, por lo que la información se conserva al cerrar la app.

**Seguridad:** las contraseñas se guardan con **SHA-256, sal aleatoria y 5000 iteraciones**, nunca en texto legible. El historial de estados es de solo lectura y los registros con historial se desactivan en lugar de borrarse.

## 4. Cómo ejecutar la app

Requisitos: Flutter 3.10 o superior (Dart 3), Android Studio o el SDK de Android y un emulador o celular con depuración USB.

```bash
# 1. Entrar a la carpeta del proyecto
cd tecnoline3g

# 2. Instalar dependencias
flutter pub get

# 3. Ver dispositivos disponibles
flutter devices

# 4. Ejecutar
flutter run -d <id_del_dispositivo>
```

Para abrir el emulador:
```bash
flutter emulators --launch medium_phone
```

Para generar el APK:
```bash
flutter build apk --release
# Resultado: build/app/outputs/flutter-apk/app-release.apk
```

Paquetes usados: `sqflite`, `crypto`, `shared_preferences` y `url_launcher`.

Estructura principal:
```
lib/
├── main.dart
├── core/       (tema, widgets, navegación por rol, seguridad, mensajes de WhatsApp)
├── models/     (clases del modelo de dominio, Rol y Usuario)
├── data/       (AppState y base de datos SQLite)
└── screens/    (pantallas)
assets/logo.png
```

## 6. Screenshots

### Splashscreen
![Splash](screenshots/01-splash.jpg)

### Autenticación
![Login](screenshots/02-login.jpg)
![Registro](screenshots/03-registro.jpg)
![Configuración inicial](screenshots/03b-configuracion-inicial.jpg)

### Dashboards
![Dashboard Admin](screenshots/04-dashboard-admin.jpg)
![Dashboard Cliente](screenshots/05-dashboard-cliente.jpg)
![Dashboard Operador](screenshots/06-dashboard-operador.jpg)

### Listas
![Lista principal](screenshots/07-lista-principal.jpg)
![Lista detalle](screenshots/08-lista-detalle.jpg)
![Estado vacío](screenshots/09-lista-vacia.jpg)

### Formularios
![Formulario dominio](screenshots/10-formulario.jpg)

### Evidencia funcional
![Mensaje WhatsApp](screenshots/11-whatsapp.jpg)
![Navegación](screenshots/12-navegacion.jpg)

## 7. Evidencia

- **Video de demostración:** [ENLACE_AQUÍ]
- **Repositorio:** https://github.com/Esausillo/Tecnoline3G
- **Pruebas manuales realizadas:**
  - Primer arranque: crear administrador
  - Alta de reparación con cliente nuevo y mensaje de WhatsApp
  - Cliente existente reutilizado por celular
  - Cambio de etapa con transiciones válidas
  - Aprobar y rechazar cotización (cliente)
  - Persistencia: cerrar la app y comprobar que los datos siguen en SQLite
  - Cierre de sesión por rol