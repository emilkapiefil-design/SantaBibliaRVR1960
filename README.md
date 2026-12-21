# Santa Biblia RVR1960 (Flutter — Android & iOS)

Aplicación bíblica offline desarrollada en **Flutter / Dart** para **Android** e **iOS** (preparada para compilación macOS en la nube mediante **Codemagic**).

## Características principales

- **66 libros y 1,189 capítulos** almacenados localmente (funcionamiento offline).
- **4 traducciones incluidas:** Reina-Valera 1960 (`RVR1960`, `es`), King James Version (`KJV`, `en`), Almeida Revisada (`AA`, `pt`) y La Bible de l'Épée (`APEE`, `fr`).
- **4 idiomas de interfaz:** Español, Inglés, Portugués y Francés.
- **Lector personalizable:** 8 paletas de color, 7 texturas de fondo, fuentes serif/sans, márgenes, interlineado y modo oscuro.
- **Lectura por voz (TTS):** `flutter_tts` (`AVSpeechSynthesizer` en iOS, motores del sistema en Android) con resaltado y desplazamiento automático.
- **Notificaciones diarias:** 8:00 AM, 1:00 PM y 7:00 PM (`AlarmManager` nativo en Android y ventana móvil `zonedSchedule` ≤ 42 pendientes en iOS).
- **Herramientas:** búsqueda indexada insensible a acentos, favoritos, notas, historial, progreso por libros, planes de lectura y 5 minijuegos bíblicos.

## Estructura principal

- `lib/` — código fuente Dart/Flutter (modelos, servicios, tema, localización y 17 pantallas).
- `android/` — configuración nativa Android/Kotlin (`MainActivity.kt`, `VerseAlarmReceiver.kt`).
- `ios_config/` — configuración versionada iOS (`Info.plist`, `AppDelegate.swift`, `Podfile`, `AppIcon.appiconset` opacos y `apply_ios_overlay.sh`).
- `assets/` — datos bíblicos JSON, tipografía `Libre Baskerville` e imágenes.
- `test/` — pruebas unitarias (`app_test.dart`) y pruebas de widgets (`widget_test.dart`).
- `codemagic.yaml` — workflow `santa-biblia-ios` para validación macOS/iOS sin firma.

## Documentación técnica

- [`GUIA_ADAPTACION_IOS.md`](GUIA_ADAPTACION_IOS.md) — guía completa de la adaptación a iOS y requisitos de Apple.
- [`PLAN_DE_COMPILACION_CODEMAGIC.md`](PLAN_DE_COMPILACION_CODEMAGIC.md) — pasos desde Windows para compilar en Codemagic.
- [`REGISTRO_DE_CAMBIOS.md`](REGISTRO_DE_CAMBIOS.md) — historial de fases y commits publicados en `ios-migration-clean`.
- [`INFORME_DE_PRUEBAS.md`](INFORME_DE_PRUEBAS.md) — pruebas ejecutadas localmente vs pendientes en Codemagic / iPhone real.
- [`ESTADO_DE_COMPATIBILIDAD.md`](ESTADO_DE_COMPATIBILIDAD.md) — matriz de compatibilidad Android / iOS.

## Titularidad y Licencias

- **Proyecto:** Santa Biblia RVR1960 (`com.santabiblia.rvr1960`)
- **Titular del software original:** Francisco Rosendo Diaz (persona física) — `cheodiaz2004@gmail.com`
- **Año:** 2026
- El código fuente original y demás componentes propios están protegidos bajo licencia propietaria con todos los derechos reservados ([`LICENSE`](LICENSE) y [`COPYRIGHT.md`](COPYRIGHT.md)).
- Las traducciones bíblicas (`RVR1960`, `KJV`, `PT_AA`, `FR_APEE`), dependencias de terceros, tipografías (`Libre Baskerville` — SIL OFL 1.1) y demás recursos externos **quedan excluidos** de la licencia propietaria y mantienen sus propias condiciones y autorizaciones ([`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md)).
- La autorización formal de distribución pública para `RVR1960` permanece pendiente.
- Guía informativa para eventual registro de la obra original ante ONDA (República Dominicana): [`REGISTRO_ONDA.md`](REGISTRO_ONDA.md).
