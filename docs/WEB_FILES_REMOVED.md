# Archivos web eliminados / conservados

## Eliminados del raíz (respaldados)
- `index.html` (eliminado del raíz; copia en `_backup_web_original/index.html`)
- `styles.css` (eliminado del raíz; copia en `_backup_web_original/styles.css`)

## Motivo
- La app fue migrada a una aplicación Android nativa (Flutter). Estos archivos eran de la versión web estática y ya no son el punto de entrada del producto.
- `index.html` referenciaba `app.js` que no existía en el proyecto original (funcionalidad web incompleta).

## Recursos conservados
- `assets/bible/` (66 libros + `books-index.json`) preservado íntegramente.
- `README.md` original respaldado en `_backup_web_original/README.md` (también permanece la referencia histórica en respaldo).
- `_backup_web_original/` conserva los archivos web originales.

## Verificación
- No quedan referencias de ejecución a `index.html`/`styles.css` en `lib/` ni en configuración Android.
- Los datos bíblicos no fueron borrados ni reescritos.
