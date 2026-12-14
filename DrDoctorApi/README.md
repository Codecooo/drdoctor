# DrDoctor API

The API uses .NET 11, PostgreSQL, Entity Framework Core, and ASP.NET Core Identity. It authenticates the Flutter client with Identity bearer tokens.

## Prerequisites

- .NET 11 SDK
- PostgreSQL

## Configure PostgreSQL

Set the connection string through configuration or an environment variable. Do not commit credentials.

```sh
export ConnectionStrings__DefaultConnection='Host=localhost;Database=drdoctor;Username=<user>;Password=<password>'
```

The API fails at startup with a clear configuration error if this connection string is missing.

## Restore, migrate, and run

Run these commands from this directory:

```sh
dotnet restore
dotnet tool restore
dotnet dotnet-ef database update --project DrDoctorApi.csproj
dotnet run --project DrDoctorApi.csproj
```

Generate a migration after changing the EF model with:

```sh
dotnet dotnet-ef migrations add <MigrationName> --project DrDoctorApi.csproj
```

The database connection string must be set for EF commands that build the API host. `database update` also requires a reachable PostgreSQL database.

## Identity bearer flow

Identity endpoints are mapped under `/api/auth`. Register with `POST /api/auth/register`, then authenticate with `POST /api/auth/login?useCookies=false`. Use the returned bearer access token in the `Authorization: Bearer <token>` header. Identity's built-in bearer token endpoint also provides `/api/auth/refresh`.

Access tokens expire after one hour and refresh tokens after 14 days. These are framework-protected tokens, not JWTs; clients should store them using platform-secure storage and send only the access token as a bearer credential.

## Import compiler stage data

The importer is an explicit command; normal API startup never imports stage data. It currently accepts compiler version `0.1.0` and schema version `3`, using the manifest's `complete`, `partial`, and `skipped` statuses. `complete` and `partial` stage files are SHA-256 verified and stored unchanged as JSONB. `skipped` records have no output file and are counted without deleting or changing existing stage records. Per-stage errors are reported and do not stop independent files; the command exits nonzero if any stage fails.

Run it after applying the database migration:

```sh
ConnectionStrings__DefaultConnection='Host=localhost;Database=drdoctor;Username=<user>;Password=<password>' \
  dotnet run --project DrDoctorApi.csproj -- --import-stages /path/to/compiler-output
```

The input directory must contain `manifest.json` and its referenced stage files. The importer validates manifest and stage metadata, ensures output paths remain inside the input directory, and uses the manifest's source revision and hashes for idempotent upserts.

## Stage catalog endpoints

- `GET /api/stages?page=1&pageSize=20&category=MAIN` returns a paginated, lightweight stage listing. `page` starts at 1; `pageSize` defaults to 20 and is capped at 100. The optional `category` filter matches imported stage metadata.
- `GET /api/stages/{stageId}` returns the complete normalized stage document plus its schema version, source revision, compiler status, content hash, and update time.

## Deployment plan document contract

Plan content uses version `1` with a required `placements` array (which may be empty) and optional document/placement notes. Each placement requires a unique `id` and `operatorId`, a logical grid `position` (`x` rightward, `y` downward from the top-left), a cardinal `direction` (`Up`, `Right`, `Down`, or `Left`), and a unique positive `deploymentOrder`. Repeated operator IDs are rejected.

Recommendations are optional. Promotion is `E0`, `E1`, or `E2`; skill index and skill level must be supplied together, skill level is 1-7, and mastery is 0-3 and requires a selected skill. Operator level must be positive; promotion-specific caps and operator skill availability are not checked without an authoritative operator catalog. Enum values are serialized as strings, not numeric ordinals.

The structural validator rejects unsupported document versions, limits a plan to 100 placements and 256 KiB of serialized JSON, and checks map bounds when dimensions are supplied. The HTTP server also limits request bodies to 1 MiB. This is structural validation only; it does not simulate combat or enforce terrain-specific deployment rules.

## Plan endpoints

- `POST /api/plans` creates a private plan for the authenticated user. The stage must already be imported; the owner, ID, timestamps, visibility, and content version are assigned by the server.
- `GET /api/plans/mine?page=1&pageSize=20` returns a paginated list of the authenticated user's plans.
- `GET /api/plans/{planId}` returns a public plan or a private plan owned by the caller. Missing and unauthorized private plans both return `404`.
- `PUT /api/plans/{planId}` updates title, description, video URL, and document for the owner without changing stage, owner, creation time, or fork lineage.
- `PUT /api/plans/{planId}/publish` and `PUT /api/plans/{planId}/unpublish` change visibility for the owner. Repeating either operation is idempotent. `PublishedAt` records the first publication time and is preserved after unpublishing and republishing.
- `GET /api/plans/public?page=1&pageSize=20&stageId=...` anonymously returns paginated public plan summaries, optionally filtered by stage; private plans are never included.
- `POST /api/plans/{planId}/fork` creates a private copy of a public plan for the authenticated user. Forking private plans is not permitted, including by their owner. A fork copies the source title, metadata, stage, and plan document, while receiving a new ID, owner, timestamps, and parent reference.
- `DELETE /api/plans/{planId}` deletes an owned plan and returns `204`.

All plan request and response bodies use DTOs; EF entities are not exposed.

## Tests

The API suite includes model, importer, TestServer endpoint, and Identity bearer registration/login coverage. EF Core InMemory is used for those endpoint tests. A separate PostgreSQL suite applies migrations to a fresh database and verifies JSONB round-tripping and relational delete behavior with Testcontainers.

Run the API test suite with:

```sh
dotnet test ../DrDoctorApi.Tests/DrDoctorApi.Tests.csproj
```

Run the PostgreSQL integration test suite with Docker available:

```sh
dotnet test ../DrDoctorApi.PostgresTests/DrDoctorApi.PostgresTests.csproj
```
