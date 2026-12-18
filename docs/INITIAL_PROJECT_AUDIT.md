# Auditoría Inicial y Estado del Proyecto

- **Ruta:** `C:\Users\Francisco\Desktop\RV1960-JSON-master`
- **Tecnología:** Flutter / Dart (Android, Gradle 9.1.0, AGP 9.0.1, Kotlin 2.3.20).
- **Respaldo creado antes de editar:** `C:\Users\Francisco\.gemini\antigravity\brain\1300bf6d-7a0b-479b-92be-8e808692806a\scratch\backup\` (copia de `lib/` y `pubspec.yaml`).

## Datos bíblicos
- 66 libros (39 Antiguo Testamento + 27 Nuevo Testamento) indexados en `assets/bible/books-index.json`.
- 1,189 capítulos en archivos JSON locales (`assets/bible/<libro>/<libro>-<capitulo>.json`).

## Recursos gráficos y fuentes
- Tipografía incluida: `LibreBaskerville-Regular.ttf` y `LibreBaskerville-Italic.ttf` (familia `SerifBible`, registrada en `pubspec.yaml`).
- Iconos de aplicación: `ic_launcher.png` en `mipmap-mdpi` a `mipmap-xxxhdpi` e ícono adaptable `drawable/ic_launcher_foreground.png` + `values/ic_launcher_background.xml`.
- Ilustración y texturas reales agregadas en `assets/images/`: `home_hero.jpg`, `parchment_bg.jpg`, `paper_antique.jpg`, `paper_cream.jpg`, `paper_soft.jpg`, `classic_book_bg.jpg`.

## Dependencias (`pubspec.yaml`)
- `shared_preferences: ^2.3.4`
- `flutter_tts: ^4.2.2`
- `share_plus: ^10.1.4`
- `cupertino_icons: ^1.0.8`

## Problemas detectados y corregidos
1. Faltaba `id("org.jetbrains.kotlin.android")` en `android/app/build.gradle.kts` para compilar con `android.builtInKotlin=false`.
2. La pantalla de Inicio y el Lector no usaban ilustración hero real ni texturas reales de pergamino registradas en `pubspec.yaml`.
3. Faltaban: sistema de idiomas de interfaz, pantalla de idiomas/versiones bíblicas, juego «¿Quién soy?» con estadísticas persistentes, personalización visual avanzada (8 paletas, colores personalizados, 7 texturas, tipografías, márgenes/espaciado) y búsqueda indexada.
