# Pokédex CRUD · Flutter + PokeAPI

App en Flutter que **consume la API de PokeAPI** y hace un **CRUD completo** con los 4 verbos HTTP.

| Operación | Verbo | Dónde |
|-----------|-------|-------|
| **R**ead – Pokédex y detalle | `GET` | PokeAPI (`/pokemon`, `/pokemon/{id}`, `/pokemon-species`, `/generation`) |
| **C**reate – añadir al equipo | `POST` | Mi equipo |
| **R**ead – listar equipo | `GET` | Mi equipo |
| **U**pdate – editar apodo/nivel/notas | `PUT` | Mi equipo |
| **D**elete – liberar Pokémon | `DELETE` | Mi equipo |

> PokeAPI es de **solo lectura**, así que "Mi equipo" se guarda en el dispositivo por defecto.
> Para usar tu API del proyecto formativo cambia `useRemoteBackend` en `lib/core/app_config.dart`.

## Estructura

```
lib/
├── core/                 tema, config, generaciones, tipos
├── features/
│   ├── pokedex/          domain · data (PokeAPI) · presentation
│   └── team/             domain · data (local / remota) · presentation
├── home_shell.dart       navegación inferior
└── main.dart
```

## Correr

```bash
flutter pub get
flutter run            # elige dispositivo (Chrome, emulador, etc.)
flutter test
```

## Conectar tu API REST

En `lib/core/app_config.dart`:

```dart
static const bool useRemoteBackend = true;
static const String backendUrl = 'http://10.0.2.2:3000/api'; // emulador Android
```

Tu API debe exponer `GET/POST /team` y `PUT/DELETE /team/{id}` con JSON
`{ pokemonId, pokemonName, nickname, level, notes }` (acepta `_id` o `id`).
