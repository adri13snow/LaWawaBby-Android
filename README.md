# LaWawaBby · NIGHT DRIVE

App de música para Android e iOS hecha con Qt 6 / QML. Oscura, futurista, neón: tu música suena en una autopista de noche, con efectos que se tocan en tiempo real.

- **Diseño completo**: [`docs/DESIGN.md`](docs/DESIGN.md)
- **Compilar en Android / iOS / escritorio**: [`docs/PLATFORMS.md`](docs/PLATFORMS.md)

## Arranque rápido

1. Qt 6.5+ con *Multimedia*, *Quick*, *Quick Controls*, *Quick Dialogs*.
2. Qt Creator → abrir `CMakeLists.txt` → kit de escritorio → Ejecutar.
3. GARAGE → *Add my music* → elige archivos MP3/WAV/M4A/AAC/FLAC/OGG.
4. FX LAB: toca el pad XY, mantén TUNNEL / ECHO THROW / BRAKE.

## Estado

Primera versión del diseño completo. El DSP está probado en PC (`tests/dsp_test.cpp`); la compilación con Qt y la prueba en dispositivo están **pendientes** — ver sección 8 de `docs/DESIGN.md`.
