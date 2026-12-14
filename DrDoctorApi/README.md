# DrDoctor API

The API uses .NET 11, PostgreSQL, Entity Framework Core, and ASP.NET Core Identity. It authenticates the Flutter client with Identity bearer tokens and serves the stage catalog, operator catalog, deployment plans, and community features.

## Prerequisites

- .NET 11 SDK
- PostgreSQL
- Docker (optional, for the default Testcontainers PostgreSQL integration suite)

## Configure PostgreSQL

Set the connection string through configuration or an environment variable. Do not commit credentials.

```sh
export ConnectionStrings__DefaultConnection='Host=localhost;Database=drdoctor;Username=<user>;Password=<password>'
```

The API fails at startup with a clear configuration error if this connection string is missing.

## Restore, migrate, and run

Run these commands from `DrDoctorApi/`:

```sh
dotnet restore
dotnet tool restore
dotnet tool run dotnet-ef database update --project DrDoctorApi.csproj
dotnet run --project DrDoctorApi.csproj
```

Generate a migration after changing the EF model with:

```sh
dotnet tool run dotnet-ef migrations add <MigrationName> --project DrDoctorApi.csproj
```

The database connection string must be set for EF commands that build the API host. `database update` also requires a reachable PostgreSQL database. Applying migrations also seeds the 10 initial curated tags idempotently.

## Identity bearer flow

Identity endpoints are mapped under `/api/auth`. Register with `POST /api/auth/register`, then authenticate with `POST /api/auth/login?useCookies=false`. Use the returned bearer access token in the `Authorization: Bearer <token>` header. Identity's built-in bearer token endpoint also provides `/api/auth/refresh`.

Access tokens expire after one hour and refresh tokens after 14 days. These are framework-protected tokens, not JWTs; clients should store them using platform-secure storage and send only the access token as a bearer credential.

## Import compiler game data (stages and operators)

All importer modes are explicit CLI commands; normal API startup never imports game data.

Expected compiler output layout (`arknights-stage-compiler` version `0.1.0`, stage schema `3`, operator schema `1`):

```text
<compiler-output>/
├── manifest.json
├── stages/
│   └── <stage-id>.json
└── operators/
    └── <operator-id>.json
```

### Combined import (recommended)

Apply database migrations first, then run the combined importer to import stages, import operators, and reconcile `PlanOperators` for existing plans from their JSONB `Content`:

```sh
ConnectionStrings__DefaultConnection='Host=localhost;Database=drdoctor;Username=<user>;Password=<password>' \
  dotnet run --project DrDoctorApi.csproj -- --import-game-data /path/to/compiler-output
```

The combined command prints separate summary counts for stages, operators, and plan-operator reconciliation, and exits nonzero if any stage, operator, or reconciliation failure occurs (or if the manifest lacks operator data or declares an unsupported schema version).

### Individual importer commands

```sh
# Compatibility stage-only import
ConnectionStrings__DefaultConnection='Host=localhost;Database=drdoctor;Username=<user>;Password=<password>' \
  dotnet run --project DrDoctorApi.csproj -- --import-stages /path/to/compiler-output

# Operator import + PlanOperators reconciliation
ConnectionStrings__DefaultConnection='Host=localhost;Database=drdoctor;Username=<user>;Password=<password>' \
  dotnet run --project DrDoctorApi.csproj -- --import-operators /path/to/compiler-output
```

### Importer semantics and nullable artwork

- Manifest statuses `complete` and `partial` are SHA-256 verified, validated for ID agreement and safe relative paths inside the input directory, and upserted idempotently with full JSONB preserved in `Stages.Data` and `Operators.Data`.
- `skipped` entries have no output file and are counted without modifying existing rows.
- `failed` entries are reported in failures without stopping independent valid records; any failure yields a nonzero exit code.
- Absent operators/stages in a later manifest are never automatically deleted, preserving existing plan foreign keys.
- `assets.avatar_url` and skill `icon_url` may legitimately be JSON `null`. Missing artwork never invalidates an operator or skill, and the importer never downloads or proxies image binaries.
- Plan-operator reconciliation parses each existing plan's JSONB `Content` and updates `PlanOperators` atomically per plan; if a plan references an operator missing from `Operators` or has malformed JSON, the failure is reported without erasing existing `PlanOperators` rows.

## Catalog endpoints

### Stages

- `GET /api/stages?page=1&pageSize=20&category=MAIN` returns a paginated, lightweight stage listing (`page` starts at 1; `pageSize` defaults to 20, max 100).
- `GET /api/stages/{stageId}` returns the complete normalized stage document plus metadata.

### Operators

- `GET /api/operators?page=1&pageSize=20&profession=CASTER&rarity=5&position=RANGED` returns a paginated operator catalog listing with relational query projections (`profession`, `rarity`, `position` filters supported; `data` JSONB omitted).
- `GET /api/operators/{operatorId}` returns operator detail including the complete normalized operator JSONB `data` (`phases`, `skills`, `normal_ranks`, `mastery_ranks`, `assets`) and nullable `avatarUrl`.
- Operator catalog records are read-only via the HTTP API; updates come exclusively from the importer.

### Curated tags

- `GET /api/tags` publicly lists active curated tags ordered by `displayOrder`, then `name`.
- `GET /api/tags/{slug}` publicly returns an active tag by slug (`404` for unknown or inactive tags).
- Initial curated tags: `1p-relay`, `low-rarity`, `afk`, `boss-kill`, `trust-farming`, `challenge-mode`, `event-stage`, `risk-18-plus`, `fast-clear`, `no-6-star`. Ordinary users cannot create or modify tags.

## Deployment plan document contract

Plan content remains version `1` (`Plans.Content` JSONB) with a required `placements` array (which may be empty) and optional document/placement notes. Each placement requires a unique `id` and `operatorId`, a logical grid `position` (`x` rightward, `y` downward from top-left), a cardinal `direction` (`Up`, `Right`, `Down`, or `Left`), and a unique positive `deploymentOrder`. Repeated operator IDs are rejected.

Recommendations are optional (`promotion`: `E0`/`E1`/`E2`, `level >= 1`, paired `skillIndex >= 1` and `skillLevel` 1-7, `mastery` 0-3 with selected skill). Enum values are serialized as strings.

Community metadata (stars, comments, tags, thumbnail metadata, operator summaries) is stored in PostgreSQL relational tables/columns, never inside `Plans.Content` JSONB. On plan create, update, and fork, every placement `operatorId` is validated against `Operators` and `PlanOperators` is synchronized in the same database transaction.

## Plan endpoints

- `POST /api/plans` (auth) creates a private plan. Validates stage, document, catalog `operatorId`s, and active `tagIds`.
- `GET /api/plans/mine?page=1&pageSize=20` (auth) returns paginated plans owned by the caller with community metadata (`author`, `thumbnailUrl`, `operators` ordered by first deployment order, `tags`, `starCount`, `commentCount`, `isStarred`) without returning the full `content` JSONB.
- `GET /api/plans/public?page=1&pageSize=20&stageId=...&tag=afk&tag=low-rarity&operatorId=char_002_amiya&sort=newest` (anonymous) returns public plans only.
  - Multiple `tag` query parameters use OR semantics; multiple `operatorId` query parameters use OR semantics; `stageId`, the `tag` group, and the `operatorId` group combine with AND.
  - `sort` supports `newest` (default, `PublishedAt DESC`), `popular` (`StarCount DESC`), and `updated` (`UpdatedAt DESC`), with stable secondary ordering.
- `GET /api/plans/{planId}` (anonymous for public, owner-only for private) returns full plan detail including `content` JSONB and community metadata (`404` for missing or inaccessible private plans).
- `PUT /api/plans/{planId}` (owner) updates title, description, video URL, `content`, and `tagIds` (full replacement set; omitted/empty clears tags) and synchronizes `PlanOperators` and `PlanTags` transactionally.
- `PUT /api/plans/{planId}/publish` and `PUT /api/plans/{planId}/unpublish` (owner) toggle visibility idempotently (`PublishedAt` preserves the first publication timestamp). Unpublishing hides public interactions without deleting stored stars or comments.
- `POST /api/plans/{planId}/fork` (auth, source must be public) creates an independent private fork copying stage, metadata, document, active tags, and `PlanOperators`, without copying stars, comments, or thumbnail.
- `DELETE /api/plans/{planId}` (owner) deletes the plan, cascades dependent relational rows, and deletes any stored thumbnail blob (`204`).

## Community endpoints (stars and flat comments)

### Stars

- `PUT /api/plans/{planId}/star` (auth, public plan only) idempotently stars the plan and returns `{ "isStarred": true, "starCount": ... }`. Enforces one star per user per plan via composite primary key `(PlanId, UserId)`.
- `DELETE /api/plans/{planId}/star` (auth, public plan only) idempotently removes the caller's star and returns `{ "isStarred": false, "starCount": ... }`.

### Flat comments

- `GET /api/plans/{planId}/comments?page=1&pageSize=20` (anonymous, public plan only) returns paginated non-deleted comments ordered **newest-first** (`CreatedAt DESC, Id DESC`).
- `POST /api/plans/{planId}/comments` (auth, public plan only) creates a trimmed, non-empty plain-text comment (`1..2000` characters).
- `PATCH /api/plans/{planId}/comments/{commentId}` (comment author only, public plan only) edits the comment and sets `UpdatedAt`.
- `DELETE /api/plans/{planId}/comments/{commentId}` (comment author only, public plan only) soft-deletes the comment (`DeletedAt`); soft-deleted comments are excluded from listings and `commentCount`.

## Plan thumbnails

- `PUT /api/plans/{planId}/thumbnail` (owner) uploads or replaces a multipart form file (`file` field, max 5 MiB). Verifies JPEG, PNG, and WebP file signatures server-side (rejecting SVG and other formats), stores the file under a server-generated opaque key via `IPlanThumbnailStorage`, updates DB metadata, and removes the old blob.
- `GET /api/plans/{planId}/thumbnail` (public plan or owner only) streams the stored thumbnail with `Cache-Control: private, no-store` and `X-Content-Type-Options: nosniff` (`404` when absent or unauthorized).
- `DELETE /api/plans/{planId}/thumbnail` (owner) clears thumbnail metadata and removes the stored blob (`204`).

### Thumbnail storage configuration

Configure the local filesystem storage root via `ThumbnailStorage:RootPath` (or `ThumbnailStorage__RootPath`). When omitted, it defaults to `<ContentRootPath>/App_Data/thumbnails`.

> **Production storage warning:** Local filesystem storage is intended for local development or deployments backed by a mounted persistent volume. In production containerized deployments, do **not** store thumbnails inside an ephemeral container layer; mount persistent storage at `ThumbnailStorage:RootPath` or plug in an S3-compatible/object-store implementation of `IPlanThumbnailStorage`.

## Tests

Run the unit and TestServer integration test suite:

```sh
dotnet test ../DrDoctorApi.Tests/DrDoctorApi.Tests.csproj
```

Run the PostgreSQL integration test suite with Docker available (uses Testcontainers):

```sh
dotnet test ../DrDoctorApi.PostgresTests/DrDoctorApi.PostgresTests.csproj
```

If running against an existing/external PostgreSQL instance instead of Docker Testcontainers, set `DRDOCTOR_TEST_POSTGRES_CONNECTION`:

```sh
DRDOCTOR_TEST_POSTGRES_CONNECTION='Host=localhost;Port=5432;Database=drdoctor_test;Username=postgres;Password=postgres' \
  dotnet test ../DrDoctorApi.PostgresTests/DrDoctorApi.PostgresTests.csproj
```
