# Compilar y publicar

Requisitos comunes: **Qt 6.5 o superior** (recomendado la última LTS) con los módulos *Qt Multimedia*, *Qt Quick*, *Qt Quick Controls*, *Qt Quick Dialogs* instalados para cada kit. CMake 3.21+.

## Escritorio (para desarrollar rápido)

1. Qt Creator → *File ▸ Open File or Project* → `CMakeLists.txt`.
2. Kit de escritorio (Desktop Qt 6.x) → Ejecutar. La ventana mide 430×880 para simular un móvil.
3. Pruebas del DSP sin Qt: `cmake -DND_BUILD_TESTS=ON …` o directamente
   `g++ -std=c++17 -O2 -Isrc/audio tests/dsp_test.cpp -o dsp_test && ./dsp_test`

## Android

1. Qt Creator → *Preferences ▸ Devices ▸ Android*: JDK, SDK y NDK (los que pida tu versión de Qt).
2. Kit *Android Qt 6.x arm64-v8a* (añade armeabi-v7a si quieres gama baja antigua).
3. Conecta un móvil con depuración USB y ejecuta. Oboe (salida de audio) lo descarga CMake de GitHub en la primera configuración: hace falta `git` e internet.
4. Paquete: `com.lawawa.bby` · SDK mínimo 26 (Android 8) · ya configurado en `CMakeLists.txt`.
5. **Permisos**: no hacen falta de almacenamiento; el selector del sistema da acceso a los archivos elegidos y la app los copia a su carpeta.
6. Para publicar: *Projects ▸ Build Steps ▸ Build Android App Bundle (.aab)* con tu keystore.

### Reproducción en segundo plano (fase 3)
Sin esto Android puede suspender el audio al bloquear la pantalla. Hace falta un `Service` en primer plano con notificación de medios. En `AndroidManifest.xml` (Qt Creator → *Projects ▸ Build ▸ Create Templates*; copia a `android/`, que ya está configurada en el CMake, y pon `android:icon="@mipmap/ic_launcher"` en `<application>`):

```xml
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<service android:name=".PlaybackService"
         android:foregroundServiceType="mediaPlayback"
         android:exported="false"/>
```
y una clase Java/Kotlin `PlaybackService` que se arranca/para desde C++ con `QJniObject`.

## iOS

Necesitas un Mac con Xcode, el kit *iOS* de Qt y una cuenta de desarrollador de Apple (la gratuita sirve para probar en tu iPhone).

1. Abre `CMakeLists.txt` con el kit iOS. En `CMakeLists.txt` descomenta y rellena `XCODE_ATTRIBUTE_DEVELOPMENT_TEAM` con tu Team ID (o elígelo en Xcode ▸ *Signing & Capabilities*).
2. Genera/abre el proyecto de Xcode desde Qt Creator y ejecuta en el dispositivo.
3. Ya incluido:
   - `ios/Info.plist.in` con `UIBackgroundModes = audio` (suena con pantalla bloqueada).
   - `src/platform/AudioSession_ios.mm`: categoría *Playback* (suena con el interruptor de silencio activado).
4. Qt para iOS es **estático**: los módulos QML (`QtQuick.Shapes`, `QtQuick.Effects`, `QtQuick.Dialogs`) se enlazan solos porque cada `import` se detecta al compilar con `qt_add_qml_module`. Si falta alguno en el *linker*, añade el plugin con `qt_import_qml_plugins(LaWawaBby)`.
5. El Info.plist propio sustituye al de Qt: si Xcode se queja de una clave, compara con el Info.plist que genera Qt por defecto (carpeta de compilación) y copia la clave que falte.

### Controles de bloqueo (fase 3)
`MPRemoteCommandCenter` + `MPNowPlayingInfoCenter` desde un segundo fichero `.mm`, con señales hacia `Controller`.

## Fuente neón (opcional)
Descarga *Orbitron* (Google Fonts, licencia OFL), copia `Orbitron-Bold.ttf` a `assets/fonts/` y recompila: `CMake` la empaqueta y `Main.qml` la detecta sola.

## Iconos y splash
Icono puesto: Android en `android/res/mipmap-*` (necesita Qt 6.9+) e iOS en `ios/Assets.xcassets`. Splash pendiente (fase 5). Colores base: fondo `#04050A`, magenta `#FF2BD6`, cian `#00E5FF`.
