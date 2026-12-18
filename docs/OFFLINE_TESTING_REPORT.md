# Reporte de pruebas offline (modo avión)

Estado: **NO EJECUTADO EN DISPOSITIVO/EMULADOR EN ESTE ENTORNO** (no se certifica).

## Pruebas requeridas
| Prueba | Estado | Nota |
|---|---|---|
| Abrir app en modo avión | PENDIENTE | No hubo instalación en dispositivo/emulador en esta sesión. |
| Navegar libros/capítulos (66 libros) | PENDIENTE (ejecución) / APROBADA (código: lectura desde `assets/bible/` local) | Datos empaquetados localmente. |
| Búsqueda local | PENDIENTE (ejecución) | Implementada sobre JSON local. |
| Favoritos/Notas/Historial/Plan/Continuar leyendo | PENDIENTE (ejecución) | Persisten con SharedPreferences local. |
| Juegos (contenido local) | PENDIENTE (ejecución) | Lógica local; usa textos RVR1960 incluidos. |
| TTS offline | PENDIENTE | Depende de voz TTS en español instalada localmente en el dispositivo. |
| Compartir/copiar | PENDIENTE (ejecución) | Funciona localmente (share sheet del SO). |

## Dependencias / limitaciones
- TTS offline: requiere motor/voz instalada en el dispositivo (Android). La app detecta/usa el motor del sistema pero no instala voces.
- No se realizó prueba real en modo avión; por lo tanto **no se declara “100% offline verificado en ejecución”**.
