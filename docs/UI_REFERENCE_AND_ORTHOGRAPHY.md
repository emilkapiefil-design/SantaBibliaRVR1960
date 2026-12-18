# Referencias visuales y corrección ortográfica

Fecha: 17/12/2026

## Imágenes de referencia facilitadas por el usuario

| Archivo | Resolución | Contenido detectado (OCR) |
|---|---|---|
| `image.png` (Inicio) | 852 x 1846 | `Inicio`, `Santa Biblia`, `RVR1960`, `Versículo del Día`, Jeremías 29:11, `Continuar Leyendo`, Génesis 1:1, `Antiguo Testamento`, `Nuevo Testamento`, `Favoritos`, `Plan de Lectura`, `Historial`, `Biblioteca`, `Notas`, `Buscar Versículos`, `Compartir`, `Más` |
| `image.png` (Lector) | 941 x 1672 | `Génesis`, `Capítulo 1`, `30%`, selector `1 2 3`, `CAPÍTULO 1 / 2 / 3`, texto de Génesis 1, `Capítulos`, `Letra`, `Audio`, `LEYENDO: Génesis 1:1` |

El muestreo de píxeles del Inicio confirma un degradado de cielo azul, franja de montañas, zona dorada y tarjetas sobre fondo azul noche. El lector usa fondo pergamino, tipografía serif y una barra inferior integrada con herramientas y estado de lectura.

## Defectos encontrados y corregidos

El usuario indicó: *"así es que deve de verse y que cada palabra este bien escrita"*.

Se encontró **mojibake real** en `lib/screens/home_screen.dart` (UTF-8 doble-codificado):

| Texto corrupt | Texto correcto | Repeticiones |
|---|---|---|
| `creÃ³` | `creó` | 1 |
| `VersÃ­culos` | `Versículos` | 6 |
| `BÃ­blicos` | `Bíblicos` | 2 |
| `ConfiguraciÃ³n` | `Configuración` | 1 |
| `Lǭmpara` | `Lámpara` | 1 |
| `Rǭpidos` | `Rápidos` | 1 |
| `VersÃ­culo del DÃ­a` | `Versículo del Día` | 1 |

Total: **12 palabras reparadas**. Después de la reparación los únicos codepoints no ASCII del archivo son `U+00E1`, `U+00ED`, `U+00F3` (á, í, ó), todos correctos.

Otros defectos corregidos:

- `'Juegos\\nBíblicos'` contenía un `\\n` literal que se mostraba como texto; ahora es el escape Dart `\n` correcto.
- `Icons.flutter_dash` (logo genérico de Flutter) fue eliminado del Inicio, sustituido por la ilustración propia.

## Implementación visual actual

- **Inicio**: usa `assets/images/home_hero.jpg` como fondo de la cabecera, con degradado de legibilidad y títulos `Santa Biblia` / `RVR1960`. Debajo: `Versículo del Día`, `Continuar Leyendo`, accesos a Testamentos, Favoritos, Notas, Plan, Búsqueda, Historial, Juegos Bíblicos y navegación inferior (`Inicio`, `Biblioteca`, `Favoritos`, `Compartir`, `Más`).
- **Lector**: usa `assets/images/parchment_bg.jpg` (o `paper_cream.jpg`, `paper_antique.jpg`, `classic_book_bg.jpg` según la textura elegida), selector horizontal `CAPÍTULO n`, barra de herramientas `Capítulos / Letra / Audio / Pantalla` y estado `LEYENDO:`.
- **Tipografía**: se empaquetó **Libre Baskerville** (SIL Open Font License, desde Google Fonts) como familia `SerifBible`, con variante itálica. Licencia incluida en `assets/fonts/LibreBaskerville-OFL.txt` y registrada en `pubspec.yaml`. Se sustituyeron las 32 referencias a `fontFamily: 'serif'` por la familia real.
- **Textos**: centralizados en `lib/l10n/app_strings.dart` para garantizar ortografía consistente en todos los idiomas de interfaz.

## Estado

- **IMPLEMENTADO**: corrección ortográfica, ilustración del Inicio, pergamino real, tipografía serif empaquetada, textos centralizados.
- **VERIFICADO**: análisis de mojibake en todo `lib/` (sin coincidencias) y presencia de las cadenas de referencia.
- **PENDIENTE**: comparación visual final en dispositivo y capturas frente a las imágenes entregadas.
