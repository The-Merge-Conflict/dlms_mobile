# DLMS Mobile (Flutter)

A Flutter mobile client for the **TheBookShelf / DLMS** backend — a Digital Library
Management System built on Clean Architecture + CQRS with an Omeka-S style
EAV (Entity–Attribute–Value) data model (Vocabularies, Properties, Resource
Templates, Items, Item Sets, Media).

## Features

- **Authentication** — JWT login with secure token storage and automatic
  session-expiry handling.
- **Items** — paginated browsing, full-text search, and detail view with a
  dynamic EAV metadata table.
- **Item Sets** — browse collections and drill into the items they contain.
- **Media** — gallery grid plus image/file upload (multipart).
- **Search** — debounced, paginated item search.
- **Localization** — English + Arabic (RTL) via `easy_localization`.
- **Theming** — Material 3 light/dark themes.

## Architecture

Feature-first Clean Architecture:

```
lib/
  core/        # constants, DI, error, network, router, storage, theme
  shared/      # shared models & widgets
  features/
    auth/  items/  item_sets/  media/  search/  home/
      data/         # models, data sources, repository impls
      domain/       # entities, repository interfaces
      presentation/ # blocs, pages, widgets
```

- **State management:** `flutter_bloc`
- **Networking:** `dio` (+ token interceptor, pretty logging)
- **DI:** `get_it`
- **Routing:** `go_router` (auth-aware redirects)
- **Storage:** `flutter_secure_storage` (tokens) + `shared_preferences`

## Getting started

1. Create a fresh Flutter project (or use your existing one) named `dlms_mobile`
   and drop in the contents of this archive (`lib/`, `assets/`, `pubspec.yaml`,
   `.env`, `analysis_options.yaml`).
2. Configure the backend base URL in `.env`:

   ```env
   BASE_URL=http://10.0.2.2:5000/api
   ```

   `10.0.2.2` is the Android emulator alias for your host machine's
   `localhost`. Use your machine's LAN IP for physical devices.
3. Install packages and run:

   ```bash
   flutter pub get
   flutter run
   ```

## Configuration notes

- The app reads `BASE_URL` from `.env` at startup; if absent it defaults to
  `http://10.0.2.2:5000/api`.
- API responses are parsed defensively: the data layer tolerates multiple common
  field names and envelope shapes (`data` / `items` / `results` / `value`), so it
  adapts to minor backend naming differences.
- Requires Flutter 3.27+ / Dart 3.3+ (uses Material 3 `ColorScheme.fromSeed`
  and `Color.withValues`).
