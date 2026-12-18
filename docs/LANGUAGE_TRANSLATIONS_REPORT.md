# Informe de Idiomas y Traducciones Bíblicas

## Idiomas de interfaz (`lib/l10n/app_strings.dart`)
- Español (`es`) — predeterminado.
- Inglés (`en`).
- Portugués (`pt`).
- Francés (`fr`).
- Persistente en `SharedPreferences` (`ui_language`).

## Traducciones bíblicas (`lib/services/bible_versions_service.dart`)
1. **Reina-Valera 1960 (`rvr1960`, Español):** Instalada localmente (66 libros, 1,189 capítulos JSON offline en `assets/bible/`).
2. **King James Version (`kjv`, Inglés):** Dominio público (1769). Instalada localmente offline en `assets/bible_kjv/en_kjv.json` (66 libros, 1,189 capítulos).
3. **Almeida Revisada (`pt_aa`, Portugués):** Dominio público (João Ferreira de Almeida). Instalada localmente offline en `assets/bible_pt/pt_aa.json` (66 libros, 1,189 capítulos).
4. **La Bible de l'Épée (`fr_apee`, Francés):** Dominio público. Instalada localmente offline en `assets/bible_fr/fr_apee.json` (66 libros, 1,189 capítulos).

No se inventaron traducciones automáticas ni se incluyeron textos con derechos restringidos sin autorización.

## Correspondencia con voz TTS
`TtsService` sincroniza automáticamente la voz del dispositivo con el idioma de la traducción bíblica seleccionada (`es`, `en`, `pt`, `fr`) o con el idioma elegido por el usuario.
