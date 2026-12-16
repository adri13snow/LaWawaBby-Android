# LaWawaBby · NIGHT DRIVE — Documento de diseño

Artista: SasaRecords · Plataformas: Android + iOS (y escritorio para desarrollar) · Qt 6.5+ / QML / C++17

## 1. Concepto

**NIGHT DRIVE**: escuchar tu música como si condujeras de noche por una autopista de neón.
La app no es "un reproductor con skin oscura": la carretera, el sol y el horizonte *son* el visualizador, y los efectos se tocan con los dedos como una mesa de DJ.

Tres principios que deciden cualquier duda de diseño:

1. **Tu música, tu mundo.** Cero catálogos, cero cuentas. Importas tus archivos y suenan.
2. **El audio manda.** Todo lo que se mueve en pantalla sale del audio real (FFT), no de animaciones decorativas.
3. **Interactivo, no configurable.** Los efectos se tocan y se oyen en ~100 ms; no hay menús de ajustes para sonar distinto.

## 2. Sistema visual

| Elemento | Valor | Uso |
|---|---|---|
| Fondo | `#04050A` / `#070614` | Casi negro azulado (el negro puro mata el brillo del neón) |
| Cian | `#00E5FF` | Información, progreso, HOME |
| Magenta | `#FF2BD6` | Acción principal, reproducción, DRIVE |
| Violeta | `#8A3DFF` | Efectos, FX LAB |
| Menta | `#31F5B0` | Biblioteca, estados "ok", GARAGE |
| Ámbar | `#FFB020` | Sol, frenado, avisos |

- **Tipografía**: títulos en fuente display con tracking amplio (recomendada *Orbitron Bold*, licencia OFL: copia `Orbitron-Bold.ttf` en `assets/fonts/` y se empaqueta sola; sin ella usa la del sistema). Texto de apoyo en la del sistema, 9–14 px, mayúsculas con `letterSpacing`.
- **Brillo**: componente `NeonFrame` = 3 anillos translúcidos (barato, sin shaders). El desenfoque real (`MultiEffect`) se reserva para el visualizador, y se apaga con `Theme.glow = false` en móviles lentos.
- **Movimiento**: la rejilla avanza más rápido con los graves; el sol "late" con la energía de graves; un halo violeta rodea la carretera cuando hay efectos activos.
- Todos los valores viven en `qml/Theme.qml`; ninguna pantalla define colores propios.

## 3. Pantallas

```
 HOME                 DRIVE                  FX LAB                 GARAGE
┌──────────────┐    ┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│ RADIO  [SASA]│    │   ☀ sol      │     │ FX LAB [RESET]│    │ GARAGE    ⇄  │
│  carretera   │    │ ▁▃▅▇▅▃▁ skyl.│     │ [CLEAN][TUNNEL│    │ [+ ADD MUSIC]│
│              │    │ ═══ rejilla  │     │ ┌──────────┐ │     │ 01 Track…  ✕ │
│ NIGHT DRIVE  │    │ NOW DRIVING  │     │ │  XY PAD  │ │     │ 02 Track…  ✕ │
│ [START DRIVE]│    │ Título       │     │ └──────────┘ │     │ 03 Track…  ✕ │
│ recientes ×3 │    │ ▂▅▇▅▂ onda   │     │[TUNNEL][THROW]│    │              │
│              │    │ ⏮  ▶  ⏭  +   │     │ ▐ ▐ ▐ ▐ ▐    │     │ [mini player]│
│              │    │ VOL ━━●━     │     │ faders       │     │              │
│              │    │ [HOLD BRAKE] │     │              │     │              │
├──────────────┤    ├──────────────┤     ├──────────────┤     ├──────────────┤
│ HOME DRIVE.. │    │ HOME DRIVE.. │     │ HOME DRIVE.. │     │ HOME DRIVE.. │
└──────────────┘    └──────────────┘     └──────────────┘     └──────────────┘
          barra inferior común: HOME · DRIVE · FX LAB · GARAGE
```

- **HOME** — portada y atajo. "START DRIVE" reanuda la última pista (o abre el selector si la biblioteca está vacía).
- **DRIVE** — escucha. Horizonte con espectro de 32 bandas, forma de onda real para buscar (toca/arrastra), transporte, volumen y pad **BRAKE** (parada de cinta) siempre a mano.
- **FX LAB** — efectos: presets, pad XY, 3 pads momentáneos y 5 faders.
- **GARAGE** — biblioteca. Importar (multi-selección), tocar para reproducir, ✕ para quitar (solo borra la copia interna).
- El **mini-reproductor** aparece sobre la barra inferior en todas las pantallas excepto DRIVE.

## 4. Efectos interactivos

| Control | Qué hace | Cómo se oye |
|---|---|---|
| **XY pad** | X: filtro DJ (izq. paso-bajo, der. paso-alto) · Y: reverb | Mientras tocas manda; al soltar vuelve al centro con muelle |
| **TUNNEL** (mantener) | Reverb + paso-bajo + graves + ancho, con rampa | Entrar en un túnel; al soltar la cola se desvanece 1.2 s |
| **ECHO THROW** (mantener) | Envío al eco ping-pong oscuro | "Lanzas" el sonido al eco; al soltar las repeticiones mueren solas |
| **BRAKE** (mantener) | Frena la lectura hasta 0 (tono baja) y vuelve al soltar | Tape-stop |
| Faders | FILTER · BASS (−6…+12 dB) · WIDTH (0…200 %) · ECHO · REVERB | Estado permanente |
| Presets | CLEAN · HIGHWAY · TUNNEL · NEON · AFTERGLOW | Animan los faders en 450 ms |

Los efectos se combinan en **tres capas que se suman en un único punto** (`Controller.qml`): base (faders/presets) + pad XY + pads momentáneos. Así ninguna pantalla pisa a otra y los pads se pueden pulsar a la vez (multitáctil).

Cadena DSP (`src/audio/Dsp.h`): `Low-shelf 110 Hz → Filtro DJ (LP/HP biquad, resonancia creciente) → Eco ping-pong (realimentación LP 3.5 kHz) → Reverb Freeverb → Ancho M/S → Limitador suave`.

## 5. Arquitectura

```
                 ┌────────────────────── QML (hilo UI) ──────────────────────┐
                 │ Main · screens/* · components/*                            │
                 │ Theme (singleton)   Controller (singleton: nav+cola+FX)    │
                 └───────────────┬───────────────────────────┬────────────────┘
                     propiedades │ / señales                 │ modelo
                 ┌───────────────▼─────────────┐   ┌─────────▼─────────┐
                 │ AudioEngine  (QML "Audio")  │   │ LibraryModel      │
                 │ estado · posición · FFT 30Hz│   │ ("Library")       │
                 └───┬───────────────────┬─────┘   │ importa → copia   │
          decodifica │                   │ atómicos│ a AppData + JSON  │
                 ┌───▼────────┐   ┌──────▼───────────────────┐ └───────────────────┘
                 │QAudioDecoder│   │ Core (compartido)        │
                 │ → PCM Int16 │   │ track · pos · rate · vol │
                 └───┬────────┘   │ FxChain · SpectrumAnalyzer│
                     └──track────►└──────┬───────────────────┘
                                          │ pull
                                   ┌──────▼───────┐
                                   │ PcmSource    │  ← hilo de audio: sin locks,
                                   │ (QIODevice)  │    sin memoria dinámica, sin Qt
                                   └──────┬───────┘
                                      QAudioSink → altavoz
```

### Decisiones clave (y por qué)

1. **No se usa `QMediaPlayer` para reproducir.** No permite tocar la señal, y los efectos son el corazón de la app. Se decodifica con `QAudioDecoder` y se reproduce con **Oboe** en Android (`src/platform/OboeOutput.*`, la ruta de salida la decide el sistema) y con `QAudioSink` en iOS y escritorio.
2. **La pista se decodifica entera a PCM Int16 en memoria** (~10 MB/min). Ventajas: búsqueda instantánea, forma de onda exacta y "frenado" fraccionario con interpolación lineal (algo imposible con un decoder que no permite `seek`). Coste: límite de **15 min por pista** (aviso en pantalla). Streaming por bloques → fase 2.
3. **DSP sin Qt** (`Dsp.h`, `Spectrum.h`): C++ estándar con parámetros `std::atomic`. Se prueba en cualquier PC (`tests/dsp_test.cpp`) y no puede bloquear el hilo de audio.
4. **Importar = copiar** a la carpeta privada de la app. Evita permisos de almacenamiento y los problemas de URIs `content://` de Android; el selector del sistema (SAF / Files) ya da acceso puntual a los archivos elegidos.
5. **Latencia ~100 ms en iOS/escritorio** (`kSinkBufferMs`; en Android la fija Oboe). Es el compromiso entre que los efectos respondan al tacto y no haber *underruns* en Android de gama baja.
6. **Casi sin dependencias externas** (ni FFT, ni reverb, ni taglib): la única es Oboe, solo en Android, descargada por CMake.

## 6. Estructura del proyecto

```
LaWawaBby/
├─ CMakeLists.txt
├─ src/
│  ├─ main.cpp
│  ├─ audio/   AudioEngine.{h,cpp}  Dsp.h  Spectrum.h
│  ├─ library/ LibraryModel.{h,cpp}
│  └─ platform/AudioSession_ios.mm
├─ qml/
│  ├─ Main.qml  Theme.qml  Controller.qml
│  ├─ components/  NeonFrame NeonButton HoldPad Icon GridRoad Visualizer
│  │               WaveSeek NeonSlider XYPad NavBar MiniPlayer
│  └─ screens/     Home Drive FxLab Garage
├─ ios/Info.plist.in        (audio en segundo plano)
├─ assets/fonts/            (opcional: Orbitron-Bold.ttf)
├─ tests/dsp_test.cpp       (sin Qt)
└─ docs/  DESIGN.md  PLATFORMS.md
```

## 7. Qué cambia respecto a tu starter

- `MediaPlayer` → motor propio (única forma de tener efectos reales).
- El visualizador decorativo → espectro FFT real + carretera reactiva.
- Corregido: había **dos botones ▶** en la fila de transporte; ahora hay anterior/play-pausa/siguiente.
- Añadidas cola de reproducción (siguiente automático, aleatorio), biblioteca persistente y mini-reproductor.
- La estructura pasa de 3 ficheros a `src/` + `qml/` con componentes reutilizables.
- Nombre `LaWawaBby` en todo el proyecto (antes RadioLaWawa), paquete `com.lawawa.bby`, marca SasaRecords, `Qt 6.5+`, estilo `Basic`.

## 8. Estado y riesgos — léelo antes de compilar

- **Verificado aquí**: el DSP y el analizador de espectro (compilados y probados: filtros, graves, eco, reverb, limitador, FFT), la coherencia de `CMakeLists.txt` con los ficheros y el balance de llaves de todo el QML.
- **NO verificado**: la compilación con Qt, la ejecución en dispositivo y la parte visual. No había Qt en el entorno donde se diseñó. Espera pequeños errores de compilación/QML en la primera pasada (nombres de módulos, avisos de `qmllint`); son rápidos de corregir con el log de Qt Creator.
- **Puntos a vigilar en dispositivo**: (0) qué backend multimedia usa tu Qt (FFmpeg recomendado) y que `QAudioDecoder` abra tus formatos; (a) que `QAudioSink` acepte Int16 estéreo a la frecuencia preferida (el código lo comprueba y avisa); (b) que el selector devuelva URIs `content://` legibles con `QFile` en Android; (c) rendimiento del `MultiEffect` en gama baja (usar `Theme.glow = false`); (d) zonas seguras (`Theme.safeTop/Bottom` son estimaciones; con Qt ≥ 6.9 usar `SafeArea`).
- **Conocido y pendiente**: sin reproducción en segundo plano en Android (iOS sí, vía `UIBackgroundModes`), sin controles en pantalla de bloqueo, el fin de pista corta la cola de eco/reverb, sin etiquetas ID3/carátulas.

## 9. Hoja de ruta

| Fase | Contenido |
|---|---|
| **1 · Base** (este repositorio) | Motor + efectos + 4 pantallas + biblioteca |
| **2 · Pulido de audio** | Streaming por bloques (pistas largas), cola de efecto al terminar, crossfade, eco sincronizado a BPM, medidor de nivel |
| **3 · Móvil de verdad** | Android: servicio en primer plano + MediaSession; iOS/Android: controles de bloqueo (`MPRemoteCommandCenter`), gestión de interrupciones (llamadas), auriculares |
| **4 · Identidad** | Etiquetas ID3 y carátula (con paleta extraída para teñir la carretera), tilt con acelerómetro (inclinar = filtro), temas (SUNSET / MIAMI / TOKYO) |
| **5 · Publicación** | Iconos y splash, firma, pruebas en 5+ dispositivos, Play Store / App Store |
