# Base de Datos - Campeonato Relámpago (`torneo-relampago-db`)

Esquema relacional **PostgreSQL** y migraciones versionadas para el sistema de gestión de campeonatos relámpago.

## Tablas principales

- `admins`: Correos autorizados como administradores (acceso de escritura mediante Google Sign-In).
- `tournaments`: Campeonatos configurados (cantidad de equipos, días, puntuación y estado).
- `tournament_days`: Configuración de cada jornada (cantidad de partidos, hora de inicio y hora objetivo de finalización del último encuentro).
- `team_slots`: Bolillos del sorteo (`Equipo 1..N`) y su asignación posterior a equipos reales.
- `matches`: Rol de partidos con orden diario, orden global, horario puntual, cruces por bolillo y marcadores.

## Desarrollo local

```bash
docker compose up -d
```
