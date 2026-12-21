# Registro de Cambios — Migración a iOS (`ios-migration-clean`)

**Repositorio:** `https://github.com/emilkapiefil-design/SantaBibliaRVR1960.git`  
**Rama base (`main`):** `38d9612` (`chore: estado inicial verificado antes de mejoras`)  
**Política de publicación:** cero archivos `*.apk` / `*.aab` / `releases/` en el historial publicado.

## Commits por fase en `ios-migration-clean`

| Fase | Commit | Mensaje |
|---|---|---|
| Base heredada (limpia) | `3ec0b1d` | `chore: create ios-migration branch and harden .gitignore` |
| Base heredada (limpia) | `60062e6` | `fix(l10n): resolve ERR-01 dynamic version tags, ERR-02 UI strings, and ERR-03 localized game banks` *(sin APKs)* |
| Base heredada (limpia) | `cec441c` | `perf(tts,bible,search): add playback token guard and Isolate.run for JSON & indexing` |
| Base heredada (limpia) | `ab7266c` | `refactor(persistence,cleanup): harden decodeList against corrupt JSON, remove unused app_art.dart, expand unit tests` |
| Base heredada (limpia) | `0b85737` | `docs(qa): update voice evaluation and testing report on feature branch` |
| Base heredada (limpia) | `d76d588` | `fix(settings): guard context.mounted after async notification test` |
| Base heredada (limpia) | `a3cd1f9` | `feat(notifications,reader,tests): deep-link exact verse, clamp chapter bounds, expand Bible/search tests` |
| Legal / Licencias | `ea99a7e` | `docs: add copyright, license, third-party notices, and legal info UI` |
| **Fase 2 — Críticos** | `1309123` | `fix: stabilize SDK constraint, add release keystore config, and clarify license notes` |
| **Fase 3 — Altos** | `739f9a8` | `fix(services,android): fix TTS/search races, diacritics, French book names, and alarm ANR` |
| **Fase 3 — Altos** | `8017c56` | `fix(ui): dispose modal controllers, fix Unicode game regex, and guard mounted after awaits` |
| **Fase 4 — Optimización** | `d6fa71b` | `perf(services): add bounded LRU chapter cache, batch resets, and wire resumeLastPosition` |
| **Fase 4 — Calidad UI** | `806a22a` | `fix(ui): normalize local search, confirm deletes, fix dropdown keys, and align palettes` |
| **Fase 5 — Config iOS** | `90322a9` | `feat(ios): add versioned iOS overlay config, opaque app icons, and Codemagic apply script` |
| **Fase 6 — Servicios iOS** | `e78c2f0` | `feat(ios): adapt TTS audio session, iOS zoned notifications window, and iPad share origin` |
| **Fase 7 — UI iPhone** | `c233a67` | `fix(ui): prevent game overflows on compact iPhones, add SafeArea, status bar style, and tooltips` |
| **Fase 8 — Pruebas** | `fada63e` | `test: expand unit tests and add compact iPhone widget smoke tests` |
| **Fase 9 — Codemagic** | `92e418a` | `feat(ci): add Codemagic macOS workflow for unsigned iOS validation` |
| **Fase 10 — Docs** | *(este commit)* | `docs: update README and add iOS migration, Codemagic, QA, and compatibility reports` |

## Ramas y tags locales conservados intactos (NO publicados a GitHub)
- `feat/mejoras-santa-biblia-rvr1960` (`870647a`) — contiene `d2a5c5e` con APKs históricos.
- `ios-migration` (`d0f63a9`) — respaldo previo con APKs históricos.
- Tag `backup-before-final-fix` (`52692fe`).
- Tag `backup-before-ios-migration` (`870647a`).
