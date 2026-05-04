# InmoGestión - App de Gestión Inmobiliaria

Este es el repositorio base de la aplicación **InmoGestión**, desarrollada para facilitar la captación de propiedades y gestión de clientes de forma local.

## Características Implementadas
- **Registro de Propiedades:** Formulario completo con detalles técnicos, áreas, precios y fotos.
- **Geolocalización Real:** Captura de coordenadas GPS exactas usando el paquete `geolocator`.
- **Integraciones:**
  - Botón directo para abrir chat de **WhatsApp** con el cliente.
  - Botón para ver la ubicación de la propiedad en **Google Maps**.
- **Gestión de Datos:**
  - Base de datos local con `sqflite`.
  - Sistema de **Backup**: Exportación e importación de archivos `.db` para portabilidad de datos.
- **Interfaz:** Tema oscuro moderno, visualización en mapa y lista filtrable.

## Instrucciones para continuar en PC

Para compilar el APK o seguir desarrollando, sigue estos pasos en tu computadora:

### 1. Requisitos Previos
- Instalar [Flutter SDK](https://docs.flutter.dev/get-started/install).
- Instalar [Android Studio](https://developer.android.com/studio) y configurar el SDK de Android.
- Tener Git configurado.

### 2. Configuración del Proyecto
Clona el repositorio y entra en la carpeta:
```bash
git clone https://github.com/lopezlucho/inmogestion.git
cd inmogestion
```

Descarga las dependencias de Flutter:
```bash
flutter pub get
```

Genera la estructura necesaria para Android (esto creará la carpeta `/android` que no se subió por ser dependiente del entorno):
```bash
flutter create .
```

### 3. Generación del APK
Conecta tu dispositivo móvil o abre un emulador y ejecuta:
```bash
# Para generar un APK de prueba (más ligero)
flutter build apk --debug

# Para generar el APK final
flutter build apk --release
```

---
*Desarrollado con asistencia de Gemini CLI en entorno Termux.*
