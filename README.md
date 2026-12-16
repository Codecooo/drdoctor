# DrDoctor

**DrDoctor is an Arknights community strategy platform.** It is intended to help Doctors discover how other players approach a stage, share their own strategies, and eventually create reusable visual deployment plans.

The project is split into a Flutter client, an ASP.NET Core API, and a separate game-data compiler. PostgreSQL stores application data and imported game data; the compiler transforms an external Arknights data checkout into versioned JSON documents that the API can validate and import.

> **Development status:** The current MVP is a **video-based strategy showcase**. The interactive deployment editor is a later milestone. The backend already retains a versioned plan-document contract so the project can evolve toward visual deployment planning without treating the current client as a battle simulator.

## Contents

- [Project goals](#project-goals)
- [Current MVP scope](#current-mvp-scope)
- [Long-term product goal](#long-term-product-goal)
- [Architecture and repositories](#architecture-and-repositories)
- [Prerequisites](#prerequisites)
- [Getting started](#getting-started)
  - [1. Clone the repositories](#1-clone-the-repositories)
  - [2. Configure PostgreSQL](#2-configure-postgresql)
  - [3. Restore and migrate the API database](#3-restore-and-migrate-the-api-database)
  - [4. Compile Arknights game data](#4-compile-arknights-game-data)
  - [5. Import compiled data into the backend](#5-import-compiled-data-into-the-backend)
  - [6. Run the API](#6-run-the-api)
  - [7. Run the Flutter client](#7-run-the-flutter-client)
- [Database migrations](#database-migrations)
- [Stage compiler to backend data pipeline](#stage-compiler-to-backend-data-pipeline)
- [Testing](#testing)
- [Useful API endpoints](#useful-api-endpoints)
- [Configuration reference](#configuration-reference)
- [Data provenance and project boundaries](#data-provenance-and-project-boundaries)
- [Troubleshooting](#troubleshooting)

## Project goals

Arknights strategies are often shared as videos, written notes, screenshots, or deployment references across community platforms. DrDoctor aims to make those strategies easier to discover and organize around the **stage being cleared**.

The project has three related goals:

1. **Discoverability:** provide a searchable and browsable catalogue of Arknights stages and community strategy showcases.
2. **Community contribution:** let authenticated users publish strategy references, add descriptions and tags, upload thumbnails, star useful strategies, and discuss them through comments.
3. **Structured planning:** build toward a visual deployment-plan format backed by normalized stage and operator data, so a strategy can eventually be represented as editable, reusable game information rather than only a video link.

DrDoctor is an independent community project and is not an official Arknights product.

## Current MVP scope

The current MVP deliberately focuses on sharing **video-based stage strategy showcases**. Its central user journey is:

1. Browse or select an Arknights stage.
2. Discover public strategies associated with that stage.
3. Open a strategy to view its title, creator, description, thumbnail, tags, and engagement information.
4. Open the creator's strategy video using its stored URL.
5. Star a public strategy and read or add comments.
6. Sign in and publish a strategy with a selected stage, title, description, video URL, curated tags, and an optional uploaded thumbnail.
7. View and manage the strategies belonging to the signed-in account, subject to the operations exposed by the API/client.

### Included in the current product scope

- Stage catalogue and stage details backed by imported compiler data.
- Public strategy discovery and strategy detail pages.
- Video URL references. DrDoctor stores the URL and metadata; it does **not** host video files.
- Curated strategy tags.
- Strategy thumbnails uploaded to the API (JPEG, PNG, or WebP; maximum 5 MiB per the current API contract).
- Authentication using ASP.NET Core Identity bearer tokens.
- Stars and flat comments for public strategies.
- User-owned private/public strategy management where the API supports the action.
- Operator catalogue data is available in the backend and can support future client features; operator selection is not a substitute for the deferred deployment editor.

### Explicitly deferred from the MVP

- Drag-and-drop operator placement on a stage map.
- A visual deployment grid/editor, including placement coordinates, direction/facing, and deployment order editing.
- Operator promotion, level, skill, and mastery recommendation editing.
- Battle simulation, pathfinding, enemy movement, damage calculation, or skill timing simulation.
- Video hosting or video transcoding.
- User-created tags, a personalized recommendation engine, and event-management APIs.

The backend's plan `content` JSONB document remains versioned and validates a `placements` array. An empty array is valid, allowing the video-showcase MVP to create a strategy without exposing a visual deployment editor. The client must still follow the actual API request contract and include the required document.

### Current backend limitations to understand

- Public strategy listing supports documented filters such as stage, tag, and operator ID, plus sorting (`newest`, `popular`, and `updated`). The current API does not document a general full-text `q` filter. A client-side search must not be presented as server-side full-text search.
- There is no personalized recommendation endpoint. Popular/newest results can be presented as generic discovery sections, not personalized recommendations.
- There is no event/announcement catalogue endpoint. Any event content shown by the client is static or externally sourced and should be identified as such.
- Videos are external resources opened through their URLs. Availability and playback are controlled by the video provider.
- The available data for now may only contains Chinese language.

## Long-term product goal

The long-term goal is to evolve DrDoctor from a strategy-link community into a **visual Arknights deployment-planning and strategy-sharing tool**.

A mature strategy workflow should allow a Doctor to:

1. Select a stage and inspect its normalized battlefield map, tile information, routes, waves, and relevant enemy data.
2. Browse the operator catalogue and understand each operator's class, archetype, rarity, skills, and promotion phases.
3. Place operators on supported battlefield tiles using a visual editor.
4. Set each placement's facing direction and deployment order.
5. Attach optional recommendations for promotion, level, skill level, and mastery.
6. Save the visual plan, share it with the community, and let other users inspect, star, comment on, or fork it.
7. Keep a video or external reference alongside the structured deployment plan where useful.

The compiler and backend data model are designed to support this direction. The compiler normalizes game data; the API stores stage/operator records and validates plan documents; the Flutter client will eventually provide the visual authoring and community experience. This does **not** imply that a combat simulator or automated strategy solver is part of the roadmap.

## Architecture and repositories

The main repository contains the API, Flutter client, database migrations, and tests. The compiler is maintained separately.

| Component | Location | Responsibility |
|---|---|---|
| Flutter client | [`drdoctor/`](drdoctor/) | Mobile application, navigation, presentation, API integration, authentication, and community interactions. |
| ASP.NET Core API | [`DrDoctorApi/`](DrDoctorApi/) | Identity, stage/operator catalogue endpoints, strategy plans, tags, stars, comments, thumbnail handling, and compiler-data import commands. |
| API unit/integration tests | [`DrDoctorApi.Tests/`](DrDoctorApi.Tests/) | Endpoint, validation, importer, Identity, and persistence-model tests using test infrastructure. |
| PostgreSQL integration tests | [`DrDoctorApi.PostgresTests/`](DrDoctorApi.PostgresTests/) | Tests against a real PostgreSQL instance using Testcontainers by default. |
| Stage data compiler | [Codecooo/arknights-stage-compiler](https://github.com/Codecooo/arknights-stage-compiler) | Offline Python compiler that reads local Arknights game data and emits versioned stage/operator JSON plus a manifest. |
| Source game data | [Kengxxiao/ArknightsGameData](https://github.com/Kengxxiao/ArknightsGameData) | External upstream source for stage, enemy, character, and skill data. It is not included in this repository. |

### Technology overview

- **Client:** Flutter and Dart, Riverpod, GoRouter, Dio, secure token storage, SVG assets, image picker, and URL launcher.
- **API:** .NET 11, ASP.NET Core Minimal APIs, ASP.NET Core Identity bearer authentication, Entity Framework Core 11, and Npgsql.
- **Database:** PostgreSQL with EF Core migrations. JSONB stores normalized stage documents, operator details, and versioned strategy-plan content; relational tables store searchable metadata and community relationships.
- **Compiler:** Python 3.14+, Pydantic, `uv`, and `pytest`.
- **Remote artwork metadata:** the compiler checks the public HellaAssets GitHub repository for exact avatar/skill-icon filenames and emits immutable raw URLs. It does not download or bundle image files.

## Prerequisites

Install the tools needed by the components you plan to run:

| Tool | Requirement | Used by |
|---|---|---|
| Git | Recent version | All repositories |
| .NET SDK | .NET 11 | API, migrations, API tests |
| PostgreSQL | A reachable PostgreSQL instance | API and data import |
| Docker | Optional, but required for the default PostgreSQL Testcontainers tests | PostgreSQL integration tests |
| Flutter SDK | Flutter release containing Dart 3.13.3 or newer within the Dart 3.x range | Flutter client |
| Python | Python 3.14 | Stage compiler |
| `uv` | Current `uv` package/project manager | Stage compiler |

The compiler and API have their own detailed instructions in [`DrDoctorApi/README.md`](DrDoctorApi/README.md) and the [compiler README](https://github.com/Codecooo/arknights-stage-compiler/blob/master/README.md). This document describes the combined development workflow.

## Getting started

### 1. Clone the repositories

A convenient workspace layout is:

```text
workspace/
├── drdoctor/                 # This repository
├── arknights-stage-compiler/ # Separate compiler repository
└── ArknightsGameData/        # External upstream game-data checkout
```

Clone the application repository and its compiler:

```bash
git clone https://github.com/Codecooo/drdoctor.git
git clone https://github.com/Codecooo/arknights-stage-compiler.git
```

Clone the upstream source data separately. Do not copy the entire upstream game-data repository into DrDoctor or commit it:

```bash
git clone https://github.com/Kengxxiao/ArknightsGameData.git
```

The compiler expects a checkout containing (among other files):

```text
ArknightsGameData/
└── zh_CN/
    └── gamedata/
        ├── excel/
        │   ├── stage_table.json
        │   ├── character_table.json
        │   └── skill_table.json
        └── levels/
            └── enemydata/
                └── enemy_database.json
```

The compiler also supports a source root that directly contains `gamedata/`, which is useful for fixtures and alternate layouts.

### 2. Configure PostgreSQL

Create a PostgreSQL database and a user with permission to create and modify the application's schema. For local development, you can use an existing PostgreSQL installation or start a disposable instance with Docker:

```bash
docker run --name drdoctor-postgres \
  -e POSTGRES_USER=drdoctor \
  -e POSTGRES_PASSWORD=change-this-local-password \
  -e POSTGRES_DB=drdoctor \
  -p 5432:5432 \
  -d postgres:17
```

Set the connection string for the API and EF Core commands. Run this in the shell that will execute the following API commands:

```bash
export ConnectionStrings__DefaultConnection='Host=localhost;Port=5432;Database=drdoctor;Username=drdoctor;Password=change-this-local-password'
```

Do not commit real credentials or place production secrets in `appsettings.json`. The API requires `ConnectionStrings:DefaultConnection` and reports a configuration error when it is missing.

### 3. Restore and migrate the API database

Run the commands from the API project directory:

```bash
cd drdoctor/DrDoctorApi
dotnet restore
dotnet tool restore
dotnet tool run dotnet-ef database update --project DrDoctorApi.csproj
```

The repository includes a local .NET tool manifest for `dotnet-ef` 11.0.1. `dotnet tool restore` installs the pinned tool; a global EF tool installation is not required.

The migration command creates or upgrades the schema to the latest checked-in migration and applies the curated-tag seed. **Apply migrations before importing compiler data.** See [Database migrations](#database-migrations) for the schema history and future migration workflow.

### 4. Compile Arknights game data

In a separate terminal, install and run the compiler. From the compiler repository root:

```bash
cd ../arknights-stage-compiler
uv sync
```

Compile all eligible stages and the operator catalogue:

```bash
uv run arknights-stage-compiler compile \
  --source ../ArknightsGameData \
  --output output
```

This command reads the local Kengxxiao checkout and produces:

```text
arknights-stage-compiler/
└── output/
    ├── manifest.json
    ├── stages/
    │   └── <stage-id>.json
    └── operators/
        └── <operator-id>.json
```

The compiler uses the GitHub API to inspect HellaAssets metadata for exact operator avatar and skill-icon files. It emits immutable image URLs; it does not download image binaries. If you need a fully local compile without HellaAssets API requests, use:

```bash
uv run arknights-stage-compiler compile \
  --source ../ArknightsGameData \
  --output output \
  --skip-remote-assets
```

Missing artwork is represented by JSON `null` and should be rendered with a client placeholder; it does not by itself invalidate an operator or skill. If GitHub API rate limits are encountered, an optional `GITHUB_TOKEN` environment variable can increase the public API rate limit:

```bash
GITHUB_TOKEN='<token>' uv run arknights-stage-compiler compile \
  --source ../ArknightsGameData \
  --output output
```

For a quick single-stage iteration:

```bash
uv run arknights-stage-compiler compile \
  --source ../ArknightsGameData \
  --output output \
  --stage main_00-01
```

The compiler can also read `ARKNIGHTS_GAME_DATA` and `ARKNIGHTS_STAGE_OUTPUT` environment variables instead of explicit `--source` and `--output` options.

Before importing, inspect `output/manifest.json` and the compiler summary. The current backend importer expects compiler version `0.1.0`, stage schema version `3`, and operator schema version `1`. The compiler exits non-zero when it reports failed or unsupported stage records, or failed operator records. Resolve those diagnostics and regenerate the output before importing.

### 5. Import compiled data into the backend

After migrations have been applied and a compiler output directory exists, run the combined importer from `DrDoctorApi/`:

```bash
# Example for the workspace layout shown above.
COMPILER_OUTPUT='../../arknights-stage-compiler/output'

dotnet run --project DrDoctorApi.csproj -- --import-game-data "$COMPILER_OUTPUT"
```

The combined command performs three operations:

1. Imports/upserts stage documents into `Stages`.
2. Imports/upserts operator documents into `Operators`.
3. Reconciles `PlanOperators` for existing strategy documents by reading their JSONB `Content`.

The command prints separate imported/updated/unchanged/skipped/failed counts and exits non-zero if any stage import, operator import, or reconciliation failure occurs. Normal API startup does **not** automatically import game data; rerun this explicit command whenever you intentionally update the compiled catalogue.

Individual commands are also available:

```bash
# Import stages only
dotnet run --project DrDoctorApi.csproj -- --import-stages "$COMPILER_OUTPUT"

# Import operators and reconcile existing plan/operator links
dotnet run --project DrDoctorApi.csproj -- --import-operators "$COMPILER_OUTPUT"
```

#### Import behavior and important caveats

- The importer validates the manifest version, schema version, output paths, IDs, and SHA-256 hashes before applying each output document.
- Import is an idempotent upsert: unchanged files are counted as unchanged; changed files update their existing records.
- A later manifest does not automatically delete database stages or operators that are absent from that manifest. This protects existing plans and foreign-key relationships.
- `skipped` manifest entries do not create or update database records.
- Operator avatar and skill-icon URLs may be null; no artwork binaries are uploaded to the API.
- The current `StageDataImporter` accepts stage statuses `complete`, `partial`, and `skipped`. It rejects `failed` and `unsupported` stage statuses during manifest validation. Therefore, do not import a stage manifest containing either status; first resolve the compiler output problem and compile again. This is stricter than the operator importer, which records failed operator entries as import failures.
- The compiler's single-stage output is useful for inspection/testing, but it is not a replacement for a full catalogue import in a fresh database. Importing only one stage does not populate the rest of the catalogue.

### 6. Run the API

With PostgreSQL running and the connection string still set, start the API using the local HTTP launch profile:

```bash
cd drdoctor/DrDoctorApi
dotnet run --launch-profile http
```

The checked-in launch profile listens at `http://localhost:5147` in Development. Verify that the API is responding and that its OpenAPI document is available:

```bash
curl -f http://localhost:5147/openapi/v1.json
curl -f 'http://localhost:5147/api/stages?page=1&pageSize=20'
curl -f http://localhost:5147/api/tags
```

The stage request returns an empty page if the compiler catalogue has not been imported yet. The API's OpenAPI document is also the contract reference for the client. Development Scalar/OpenAPI UI is enabled by the API host.

### 7. Run the Flutter client

In another terminal:

```bash
cd drdoctor/drdoctor
flutter pub get
flutter run
```

The client reads its API base URL from the compile-time `API_BASE_URL` define. The default is `http://localhost:5147`, which is suitable for a client running on the same host as the API.

For an Android emulator, use the host machine alias `10.0.2.2`:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5147
```

For a physical device, bind the API to an interface reachable on your local network and pass the host computer's LAN IP address:

```bash
# Start API from DrDoctorApi/
dotnet run --urls http://0.0.0.0:5147

# Run Flutter from drdoctor/
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5147
```

Replace `192.168.1.10` with the actual LAN IP of the development machine and ensure the local firewall permits the connection. These HTTP examples are for local development only; use HTTPS and appropriate secrets/configuration for deployed environments.

## Database migrations

Database schema changes are managed with Entity Framework Core migrations in `DrDoctorApi/Migrations/`. The checked-in migration sequence currently covers:

1. **Initial schema:** Identity users/roles, stages, and strategy plans with versioned JSONB content.
2. **Strategy video URL:** adds `VideoUrl` to plans for the video-showcase MVP.
3. **Operator catalogue and community:** adds operators, plan/operator relationships, plan stars, flat comments, curated tags, and plan-thumbnail metadata/storage references.

Applying the latest migration also seeds the initial curated tags (idempotently). Do not manually create these tables or seed records when using the migration workflow.

### Create a migration after changing EF models

From `DrDoctorApi/`:

```bash
dotnet tool run dotnet-ef migrations add DescriptiveMigrationName --project DrDoctorApi.csproj
```

Review the generated migration and model snapshot before committing. Apply it to the configured database with:

```bash
dotnet tool run dotnet-ef database update --project DrDoctorApi.csproj
```

Useful commands:

```bash
# List applied and pending migrations
dotnet tool run dotnet-ef migrations list --project DrDoctorApi.csproj

# Generate a SQL script for review/deployment
dotnet tool run dotnet-ef migrations script --project DrDoctorApi.csproj
```

For an existing environment, back up the database before applying schema changes. To roll back a development database, target a known previous migration explicitly; do not delete migration files or edit the migration history table manually as a routine rollback method.

## Stage compiler to backend data pipeline

The stage compiler is a separate repository and is not executed automatically by the API. Its job is to turn upstream game files into a stable, application-owned data contract.

```text
Kengxxiao/ArknightsGameData (local checkout)
    │
    ├── stage_table.json
    ├── levels/**/*.json
    ├── enemy_database.json
    ├── character_table.json
    └── skill_table.json
            │
            ▼
Arknights Stage Compiler (Python / uv)
    │
    ├── validates source files and references
    ├── normalizes stage metadata and battle data
    ├── resolves referenced enemy profiles
    ├── normalizes playable operators and skill ranks
    ├── looks up exact remote HellaAssets filenames (metadata only)
    └── writes manifest + versioned JSON + SHA-256 hashes
            │
            ▼
DrDoctor API explicit import command
    │
    ├── validates compiler/schema versions and manifest entries
    ├── validates relative output paths and content hashes
    ├── upserts Stages.Data and Operators.Data (JSONB)
    └── reconciles PlanOperators from existing plan Content
            │
            ▼
PostgreSQL
    │
    └── exposed through stage/operator catalogue endpoints
            │
            ▼
Flutter client
```

### What is stored

- **Stages:** searchable metadata (`stageId`, code, name, category, status, version/source information) plus the full normalized stage document in JSONB. The normalized document includes supported map, route, wave, battle-rule, enemy-profile, restriction, and diagnostic/source-preservation fields.
- **Operators:** queryable catalogue metadata (name, appellation, rarity, backend `profession`, backend `subProfessionId`, position, tags, avatar URL) plus the full normalized operator document in JSONB. The document includes promotion phases, skill slots, skill unlock data, normal ranks, mastery ranks, and nullable artwork URLs.
- **Plans:** the user-authored versioned `Content` JSONB document and relational metadata for stage, owner, tags, thumbnail, operators, stars, and comments. Community data is not embedded in the plan document.

The API currently uses the following importer compatibility contract:

| Data | Compiler version | Schema version |
|---|---:|---:|
| Stages | `0.1.0` | `3` |
| Operators | `0.1.0` | `1` |

Keep these versions synchronized deliberately when changing compiler output or backend import logic. A schema change should be accompanied by importer validation/tests and a migration when the persisted relational shape changes.

The compiler README contains the detailed normalized stage/operator field semantics, source-preservation behavior, manifest structure, and known game-mechanic limitations: [arknights-stage-compiler README](https://github.com/Codecooo/arknights-stage-compiler/blob/master/README.md).

## Testing

Run tests per component. Do not treat a successful build as proof that the end-to-end data pipeline works.

### API tests

From `DrDoctorApi/`:

```bash
# Unit and TestServer integration tests
dotnet test ../DrDoctorApi.Tests/DrDoctorApi.Tests.csproj
```

These tests cover API endpoints, Identity, plan-document validation, data importers, and other application behavior using the test project's configured test providers.

### PostgreSQL integration tests

The PostgreSQL test project uses Testcontainers and starts a temporary PostgreSQL instance. Docker must be running:

```bash
dotnet test ../DrDoctorApi.PostgresTests/DrDoctorApi.PostgresTests.csproj
```

To run against a dedicated existing PostgreSQL test database instead, set `DRDOCTOR_TEST_POSTGRES_CONNECTION`:

```bash
DRDOCTOR_TEST_POSTGRES_CONNECTION='Host=localhost;Port=5432;Database=drdoctor_test;Username=drdoctor;Password=<test-password>' \
  dotnet test ../DrDoctorApi.PostgresTests/DrDoctorApi.PostgresTests.csproj
```

Use a disposable test database. The integration suite applies migrations and writes/deletes test records; never point it at a production database.

### Compiler tests

From the `arknights-stage-compiler/` repository root:

```bash
uv sync
uv run pytest
uv run ruff check src tests
uv run ruff format --check src tests
```

The compiler tests use fixtures and do not require the full game-data checkout. They cover source parsing, normalization, remote-asset metadata resolution, output/manifest behavior, and real-data regressions represented by the tests.

### Flutter tests and analysis

From `drdoctor/`:

```bash
flutter pub get
dart format .
flutter analyze
flutter test
```

`dart format .` formats the source tree. To check formatting in CI without rewriting files, use:

```bash
dart format --output=none --set-exit-if-changed lib test
```

### Manual end-to-end smoke test

After migrations, data import, API startup, and Flutter startup, exercise this basic flow:

1. Confirm `GET /api/stages` returns imported stage records.
2. Confirm `GET /api/tags` returns the curated tags.
3. Register a test account and log in.
4. Browse stages and open a stage detail page.
5. Browse public strategies and open a strategy detail page.
6. Create a video strategy using an external HTTP/HTTPS video URL and a selected stage.
7. Upload a JPEG, PNG, or WebP thumbnail (optional), then publish the strategy.
8. Open the public strategy anonymously, star it while signed in, and add/read comments.
9. Confirm the strategy appears in the owner's list and the public catalogue after successful publication.

Use a non-production database and test account. A video link may fail independently if the external provider removes or restricts the video.

## Useful API endpoints

The backend README and generated OpenAPI document are the authoritative route/schema references. The following are the main route groups used by the current product:

| Area | Routes |
|---|---|
| Authentication | `/api/auth/register`, `/api/auth/login?useCookies=false`, `/api/auth/refresh` |
| Stages | `GET /api/stages`, `GET /api/stages/{stageId}` |
| Operators | `GET /api/operators`, `GET /api/operators/{operatorId}` |
| Curated tags | `GET /api/tags`, `GET /api/tags/{slug}` |
| Strategies | `GET /api/plans/public`, `GET /api/plans/mine`, `GET /api/plans/{planId}`, `POST /api/plans`, `PUT /api/plans/{planId}` |
| Strategy visibility/ownership | `PUT /api/plans/{planId}/publish`, `PUT /api/plans/{planId}/unpublish`, `POST /api/plans/{planId}/fork`, `DELETE /api/plans/{planId}` |
| Stars | `PUT /api/plans/{planId}/star`, `DELETE /api/plans/{planId}/star` |
| Comments | `GET/POST /api/plans/{planId}/comments`, `PATCH/DELETE /api/plans/{planId}/comments/{commentId}` |
| Thumbnails | `PUT/GET/DELETE /api/plans/{planId}/thumbnail` |

The plan API creates a private plan by default. The current publish flow is create the plan, upload its optional thumbnail, then publish it. Preserve a private draft and report partial failure truthfully if a later step fails.

## Configuration reference

| Setting | Purpose | Example |
|---|---|---|
| `ConnectionStrings__DefaultConnection` | PostgreSQL connection used by the API, migrations, and imports | `Host=localhost;Port=5432;Database=drdoctor;Username=drdoctor;Password=...` |
| `ThumbnailStorage__RootPath` | Filesystem root for uploaded strategy thumbnails | `/var/lib/drdoctor/thumbnails` |
| `API_BASE_URL` | Flutter compile-time API host | `http://10.0.2.2:5147` for Android emulator |
| `ARKNIGHTS_GAME_DATA` | Default compiler source checkout | `/path/to/ArknightsGameData` |
| `ARKNIGHTS_STAGE_OUTPUT` | Default compiler output directory | `output` |
| `GITHUB_TOKEN` | Optional GitHub API token for compiler HellaAssets metadata lookup | Set in the shell; never commit it |
| `DRDOCTOR_TEST_POSTGRES_CONNECTION` | Optional dedicated PostgreSQL connection for Postgres tests | Use a disposable test database |

By default, thumbnails are stored under `DrDoctorApi/App_Data/thumbnails`. This is suitable for local development. Containerized or production deployments must mount persistent storage at the configured path or replace the local storage implementation with durable object storage; ephemeral container filesystems are not suitable for user-uploaded thumbnails.

## Data provenance and project boundaries

- The compiler reads an external [Kengxxiao/ArknightsGameData](https://github.com/Kengxxiao/ArknightsGameData) checkout. Keep that checkout outside this repository and retain its original notices and terms.
- HellaAssets artwork is referenced through remote immutable URLs. The compiler does not download or redistribute the image binaries. Confirm the relevant asset repository terms and intellectual-property requirements before public or commercial deployment.
- Game content, names, and artwork are associated with their respective rights holders. DrDoctor does not claim ownership of Arknights or third-party artwork.
- Keep compiler output reproducible and versioned. Do not hand-edit generated stage/operator JSON or manifest hashes to bypass importer validation.
- Do not place secrets, connection strings with real passwords, access tokens, or production files in Git.

## Troubleshooting

| Problem | Things to check |
|---|---|
| API exits because connection string is missing | Export `ConnectionStrings__DefaultConnection` in the same shell used for `dotnet run`, EF commands, or import commands. |
| EF command cannot find `dotnet-ef` | Run `dotnet tool restore` from `DrDoctorApi/` and confirm the local tool manifest is present. |
| Migration cannot connect | Confirm PostgreSQL is running, the database exists or the user can create it, and host/port/user/password are correct. |
| Compiler cannot find source files | Check the compiler `--source` path and confirm `zh_CN/gamedata/excel/stage_table.json`, `levels/`, `enemy_database.json`, `character_table.json`, and `skill_table.json` exist. |
| Compiler reports failed/unsupported records | Inspect manifest diagnostics and compiler output; fix the source/normalizer issue or update the importer contract intentionally before importing. |
| Importer reports unsupported version/schema | Use a compiler version/schema compatible with the current backend, or update importer validation/tests and schema handling as a coordinated change. |
| Importer reports SHA-256 mismatch | Regenerate compiler output and import the matching `manifest.json` and JSON files together. Do not mix outputs from separate compiler runs. |
| Imported stage endpoint returns no data | Confirm the combined or stage-only import completed successfully and that the API is connected to the same database that received the import. |
| Flutter cannot reach API | Set the correct `API_BASE_URL`; use `10.0.2.2` for Android emulator or a LAN IP for a physical device, and ensure the API is listening on a reachable interface. |
| Thumbnails disappear after container restart | Configure `ThumbnailStorage__RootPath` to a persistent mounted volume. |

---

For component-specific implementation rules, see [`drdoctor/AGENTS.md`](drdoctor/AGENTS.md). For API-specific setup and endpoint details, see [`DrDoctorApi/README.md`](DrDoctorApi/README.md). For compiler internals and the complete data contract, see the [stage compiler repository](https://github.com/Codecooo/arknights-stage-compiler).
