# Informe de Pruebas — Santa Biblia RVR1960

**Fecha:** 20 de diciembre de 2026  
**Rama:** `ios-migration-clean`  
**Entorno local:** Windows (con `git 2.56.1.windows.2` y PowerShell 5.1; **sin `flutter`, `dart`, `java`, macOS, Xcode ni iPhone físico**).

---

## 1. Pruebas EJECUTADAS y verificadas localmente

| Prueba | Resultado | Evidencia |
|---|---|---|
| Integridad de `RVR1960` (`assets/bible/`) | **Aprobada** | 66 libros (39 AT / 27 NT), 1,189 capítulos, 31,102 versículos, 0 faltantes, 0 vacíos |
| Integridad de `KJV` (`en_kjv.json`) | **Aprobada** | 66 libros, 1,189 capítulos, 31,102 versículos, 0 vacíos, `chMismatch=0` |
| Integridad de `PT_AA` (`pt_aa.json`) | **Aprobada** | 66 libros, 1,189 capítulos, 31,104 versículos, 0 vacíos, `chMismatch=0` |
| Integridad de `FR_APEE` (`fr_apee.json`) | **Aprobada** | 66 libros, 1,189 capítulos, 30,975 versículos, 0 vacíos, `chMismatch=0`, texto verificado en francés |
| Mapa de nombres en francés (`BibleService._frenchBookNames`) | **Aprobada** | 66/66 `folder` exactos (`Missing: 0`, `Extra: 0`) |
| Paridad de claves i18n (`app_strings.dart`) | **Aprobada** | 216/216 claves en `es`, `en`, `pt`, `fr` (0 faltantes, 0 duplicadas) |
| Cobertura de `assets:` en `pubspec.yaml` | **Aprobada** | 72 entradas verificadas, 0 carpetas sin listar, 0 rutas rotas |
| Overlay iOS (`ios_config/`) | **Aprobada** | `Info.plist` XML válido; `AppIcon.appiconset` 19/19 entradas `Format24bppRgb` (sin alfa); `apply_ios_overlay.sh` en LF puro |
| `codemagic.yaml` | **Aprobada (estática)** | `hasTabs=False`, `hasCRLF=False`, clave raíz `workflows:` válida |
| Sintaxis / balanceo `{}` y `()` en archivos modificados | **Aprobada (estática)** | Verificado en todos los archivos Dart, Kotlin y Swift tocados en Fases 3–8 |
| Ausencia de `*.apk`, `*.aab`, `releases/` y secretos | **Aprobada** | `0` hits en `main` y `ios-migration-clean`; `0` keystores/certificados |
| Sincronización GitHub (`origin`) | **Aprobada** | SHAs remotos idénticos a locales en `main` (`38d9612`) e `ios-migration-clean` |

## 2. Pruebas NO EJECUTADAS localmente (pendientes de Codemagic / entorno Flutter)

No se declaran como aprobadas porque no hay Flutter SDK, Java ni macOS en esta máquina:
- `flutter doctor`
- `flutter pub get`
- `flutter analyze` *(se ejecutará en Codemagic)*
- `flutter test` (`test/app_test.dart`: 12 unit tests; `test/widget_test.dart`: 3 widget tests) *(se ejecutará en Codemagic)*
- `flutter build apk --debug` / `--release` *(pendiente en entorno con Flutter + Android SDK)*
- `pod install --repo-update` *(se ejecutará en Codemagic)*
- `flutter build ios --release --no-codesign` *(se ejecutará en Codemagic)*

## 3. Lista de pruebas pendientes en un iPhone físico real
1. Arranque en frío, navegación y gestos de retroceso en iPhone con notch / Dynamic Island y en pantalla compacta (SE/mini).
2. Lectura offline de las 4 traducciones (modo avión activo), incluyendo nombres en francés en `APEE`.
3. Favoritos, notas (confirmación de borrado y validación de nota vacía), historial, planes de lectura y progreso por libros tras cerrar/reabrir la app.
4. Búsqueda con palabras acentuadas y sin acentos en `es`, `pt` y `fr` (`coração`, `être`, `français`, `Ésaïe`).
5. TTS (`AVSpeechSynthesizer`):
   - Verificar que hable con el **interruptor físico de silencio activado**.
   - Audio por altavoz y Bluetooth A2DP.
   - Comportamiento al bloquear la pantalla / pasar a segundo plano.
   - Resaltado palabra por palabra y desplazamiento automático.
   - Comprobar que `VoiceSettingsScreen` oculte el selector de motor Android y muestre `AVSpeechSynthesizer (iOS)`.
6. Notificaciones diarias en iOS:
   - Solicitud inicial de permiso (`alert`, `badge`, `sound`).
   - Botón «Probar notificación ahora» y apertura directa del versículo exacto al tocarla.
   - Llegada real en horarios 8:00 AM / 1:00 PM / 7:00 PM y renovación de ventana de 14 días al reabrir.
7. Compartir (`Share.share`) en iPhone y en **iPad** (verificar popover anclado con `sharePositionOrigin`).
8. Los 5 minijuegos bíblicos en las 4 dificultades e idiomas (sin overflow con tamaño de texto aumentado).
9. Cambio entre las 8 paletas, 7 texturas y modo claro/oscuro/auto.
