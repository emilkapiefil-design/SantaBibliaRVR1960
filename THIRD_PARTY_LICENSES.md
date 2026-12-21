# Licencias de Terceros y Atribuciones

Este documento inventaria las dependencias, fuentes, recursos y textos bíblicos de terceros presentes en **Santa Biblia RVR1960** (`com.santabiblia.rvr1960`).  
Ninguno de los elementos listados aquí pasa a ser propiedad exclusiva de Francisco Rosendo Diaz; todos conservan sus propias licencias y condiciones originales.

---

## 1. Dependencias directas de Flutter / Dart (`pubspec.yaml` y caché local verificada)

| Paquete | Versión instalada verificada | Licencia verificada en caché `LICENSE` | Atribución / Copyright |
|---|---|---|---|
| `flutter` (SDK) | `3.44.8` (canal `stable`) | BSD-3-Clause | The Flutter Authors |
| `cupertino_icons` | `1.0.9` (`^1.0.8`) | MIT License | Copyright (c) 2016 Vladimir Kharlampidi |
| `shared_preferences` | `2.5.6` (`^2.3.4`) | BSD-3-Clause | Copyright 2013 The Flutter Authors |
| `flutter_tts` | `4.2.5` (`^4.2.2`) | MIT License | Copyright (c) 2018 Daniel Lutton |
| `share_plus` | `10.1.4` (`^10.1.4`) | BSD-3-Clause | Copyright 2017, the Flutter project authors |
| `flutter_local_notifications` | `18.0.1` (`^18.0.1`) | BSD-3-Clause | Copyright 2018 Michael Bui |
| `timezone` | `0.10.1` (`^0.10.0`) | BSD-3-Clause | Copyright (c) 2014, timezone project authors |
| `flutter_lints` *(dev)* | `6.0.0` (`^6.0.0`) | BSD-3-Clause | Copyright 2013 The Flutter Authors |

> *Nota:* Las dependencias transitivas resueltas por `pub` (registradas en `pubspec.lock`) mantienen sus respectivas licencias originales. Los avisos completos pueden consultarse también en tiempo de ejecución mediante la licencia estándar de Flutter o en los archivos `LICENSE` de cada paquete.

---

## 2. Plataforma Android / Kotlin / Compilación

| Componente | Uso | Licencia / Observación |
|---|---|---|
| Android SDK / AndroidX | Plataforma y bibliotecas de soporte Android | Apache License 2.0 (términos de Android SDK) |
| Kotlin / Gradle Plugin | Compilación de `MainActivity.kt` y `VerseAlarmReceiver.kt` | Apache License 2.0 |
| `com.android.tools:desugar_jdk_libs:2.1.4` | Desugaring Java para `flutter_local_notifications` | GPLv2 con Classpath Exception (estándar de distribución de biblioteca) |
| Motor TTS del dispositivo | Lectura por voz en tiempo de ejecución | Provisto por el sistema Android / Google TTS; sujeto a los términos del proveedor |

---

## 3. Tipografía incluida

| Fuente | Archivos | Licencia verificada | Atribución |
|---|---|---|---|
| **Libre Baskerville** | `assets/fonts/LibreBaskerville-Regular.ttf`, `assets/fonts/LibreBaskerville-Italic.ttf` | **SIL Open Font License, Version 1.1** (`assets/fonts/LibreBaskerville-OFL.txt`) | Copyright 2012 The Libre Baskerville Project Authors (Reserved Font Name: `Libre Baskerville`) |

---

## 4. Traducciones bíblicas (EXCLUIDAS de la licencia propietaria)

| Traducción | Ubicación | Procedencia conocida | Estado de licencia / autorización |
|---|---|---|---|
| **Reina-Valera 1960 (RVR1960)** — Español | `assets/bible/` (66 libros, 1,189 capítulos) | Archivos JSON preexistentes en el repositorio `RV1960-JSON` | **PENDIENTE DE VERIFICACIÓN / AUTORIZACIÓN.** La RVR1960 está protegida por derechos de autor (Sociedades Bíblicas Unidas / titulares correspondientes). Su inclusión no otorga derecho de redistribución pública ni comercial. |
| **King James Version (KJV)** — Inglés | `assets/bible_kjv/en_kjv.json` (66 libros, 1,189 capítulos) | Repositorio público `thiagobodruk/bible` (`json/en_kjv.json`) | Edición histórica (1769) generalmente considerada de dominio público (salvo restricciones de Crown Copyright en el Reino Unido para impresión comercial). **Verificar términos según jurisdicción antes de publicación.** |
| **Almeida Revisada (PT_AA)** — Portugués | `assets/bible_pt/pt_aa.json` (66 libros, 1,189 capítulos) | Repositorio público `thiagobodruk/bible` (`json/pt_aa.json`) | **PENDIENTE DE VERIFICACIÓN FORMAL.** Aunque deriva de la tradición histórica de João Ferreira de Almeida, debe confirmarse la edición exacta y sus condiciones de redistribución antes de uso comercial. |
| **La Bible de l'Épée (FR_APEE)** — Francés | `assets/bible_fr/fr_apee.json` (66 libros, 1,189 capítulos) | Repositorio público `thiagobodruk/bible` (`json/fr_apee.json`) | **PENDIENTE DE VERIFICACIÓN FORMAL.** Verificar los términos exactos de la edición APEE antes de distribución pública o comercial. |

> **Importante:** La presencia de archivos JSON en repositorios públicos **no** constituye prueba de licencia ni autorización legal de distribución.

---

## 5. Recursos gráficos e iconos

| Recurso | Ubicación | Origen / Estado |
|---|---|---|
| Iconos de interfaz | `Material Icons` (Flutter) | Apache License 2.0 |
| Ilustración Hero y texturas de papel/pergamino | `assets/images/*.jpg` (`home_hero.jpg`, `parchment_bg.jpg`, `paper_antique.jpg`, `paper_cream.jpg`, `paper_soft.jpg`, `classic_book_bg.jpg`) | Recursos generados / derivados para el proyecto. **Revisar términos de uso de las herramientas generadoras antes de explotación comercial.** |
| Icono lanzador Android (`ic_launcher.png`, `ic_launcher_foreground.png`) | `android/app/src/main/res/` | Imagen suministrada por el usuario. **El titular debe conservar evidencia de derechos o licencia de uso del arte original.** |
