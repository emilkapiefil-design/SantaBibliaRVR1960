# Informe de Juegos Bíblicos

## Juegos implementados (`lib/screens/games_screen.dart`)
1. **Preguntas bíblicas:** Opción múltiple con explicación y referencia bíblica.
2. **Completa el versículo:** Generación dinámica a partir de versículos reales de RVR1960 almacenados localmente.
3. **Verdadero o falso:** Afirmaciones bíblicas con explicación y cita.
4. **Adivina el libro:** Pistas progresivas basadas en los 66 libros reales de `books-index.json`.
5. **¿Quién soy?:** Personajes bíblicos con pistas progresivas, puntuación inversamente proporcional a las pistas usadas, referencia y explicación.

## Dificultades y persistencia
- 4 dificultades reales: `Fácil`, `Normal`, `Difícil`, `Experto` (modifican cantidad de rondas y longitud mínima de palabras ocultas).
- Persistencia en `AppState` (`game_history` y `game_best_scores` en `SharedPreferences`).
- Pantalla **Estadísticas** (`GameStatsScreen`) con partidas jugadas, ganadas, porcentaje de aciertos, juego más jugado e historial real de partidas.
