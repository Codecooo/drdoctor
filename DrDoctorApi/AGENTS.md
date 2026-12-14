# AGENT.md — DrDoctor ASP.NET Backend

> **Purpose:** This file is the implementation brief for the coding agent building the DrDoctor MVP backend. Treat it as the product and engineering boundary unless the project owner explicitly changes it.

## 1. Project goal

Build the backend for **DrDoctor**, a community application for creating, viewing, publishing, and forking visual Arknights deployment plans.

The selected MVP is a **visual deployment planner**, not a battle simulator. A user selects a stage, places operators on its map, sets each operator's facing direction and deployment order, and optionally records recommended promotion, level, skill, skill level, mastery, and notes.

The expected stack is:

- ASP.NET Core Web API and C#
- PostgreSQL
- Entity Framework Core with the Npgsql provider
- ASP.NET Core Identity for user accounts and password handling
- JSONB for imported stage documents and user-authored plan documents

Build a **modular monolith**. The goal is a working, testable backend that can be integrated with the existing client, not an elaborate enterprise architecture.

## 2. MVP scope

### Required features

1. Browse the imported stage catalog.
2. Retrieve a stage and its normalized map/game data.
3. Register and authenticate users.
4. Create, retrieve, update, and delete deployment plans.
5. Store visual operator placements using logical map-grid coordinates.
6. Store facing direction and deployment order for each placement.
7. Store optional operator promotion, level, skill, skill-level, and mastery recommendations.
8. Save plans as private by default.
9. Publish and unpublish plans.
10. Browse public plans, including plans associated with a stage.
11. Fork a public plan into a new, independently editable plan owned by the current user.
12. Enforce authentication, visibility, and ownership rules on the server.
13. Provide a documented stage-data import process using output from the existing Python compiler.

### Explicit non-goals

Do not implement these as part of the MVP unless the project owner explicitly changes scope:

- Battle simulation, damage calculations, or combat resolution.
- Enemy movement simulation or pathfinding.
- Automated strategy solving or deployment optimization.
- Skill activation timelines or automatic skill timing.
- Full deployment legality checks or terrain-specific gameplay rules.
- Comments, likes, ratings, reactions, bookmarks, or social feeds.
- Collaborative or real-time editing.
- Notifications.
- Full plan revision history or version-control features.
- Player account roster, owned-operator inventory, or recruitment simulation.
- A complete operator encyclopedia or operator-data ingestion pipeline.
- Microservices, message brokers, distributed caching, or a separate stage-data service.

A plan is a **human-authored visual arrangement and set of recommendations**. It is not a simulation result, a guarantee of success, or proof that the strategy is legal in-game.

## 3. Agent workflow and repository rules

Before editing:

1. Inspect the repository tree, solution, project files, existing coding conventions, configuration, tests, and README.
2. Determine whether this is a new or existing backend. Preserve useful existing work.
3. Inspect the current Python stage compiler output contract and representative generated stage JSON before implementing the importer or coordinate validation. Do not infer field names or map conventions from memory or examples alone.
4. Identify the target .NET version and use package versions compatible with it. Do not upgrade the target framework without a reason.
5. Summarize the existing state and a short implementation sequence before making broad changes.

While implementing:

- Work in small, buildable, testable milestones.
- Do not replace working code just to match the suggested folder structure below.
- Do not invent stage fields, operator data, game mechanics, or compiler behavior.
- Keep the Python compiler as an external producer. Do not port it into C# or redesign it as backend work.
- Do not add features outside the MVP scope.
- Do not add NuGet packages without a concrete need; prefer established Microsoft and Npgsql packages.
- Avoid generic repository layers that only wrap `DbSet<T>`.
- Avoid interfaces and abstractions for every class. Introduce them when they separate a real boundary or improve testability.
- Keep controllers thin; put application behavior in services/handlers appropriate to the existing architecture.
- Keep EF Core entities separate from API request and response DTOs.
- Use asynchronous I/O and propagate cancellation tokens where practical.
- Use `DateTimeOffset` with UTC timestamps.
- Never claim a build, migration, import, or test succeeded unless it was actually run and passed.

If the existing code or actual compiler output conflicts with this document, do not silently guess. Explain the conflict and choose the smallest safe resolution, or ask the project owner when the decision changes the product contract.

## 4. Suggested solution organization

Use this only as a starting point; adapt to the repository's existing structure.

```text
src/
├── DrDoctor.Api/
│   ├── Controllers/            # or minimal API endpoints, consistently
│   ├── Contracts/              # HTTP request/response DTOs
│   ├── Middleware/
│   └── Program.cs
├── DrDoctor.Core/
│   ├── Entities/
│   ├── Enums/
│   └── Interfaces/             # only meaningful boundaries
├── DrDoctor.Application/
│   ├── Stages/
│   ├── Plans/
│   └── Identity/
└── DrDoctor.Infrastructure/
    ├── Persistence/
    │   ├── Configurations/
    │   ├── Migrations/
    │   └── AppDbContext.cs
    ├── Identity/
    └── GameData/
        └── Import/
tests/
├── DrDoctor.UnitTests/
└── DrDoctor.IntegrationTests/
```

Do not create empty projects or folders merely to reproduce this tree. A simpler structure is acceptable if responsibilities remain clear.

## 5. Database design

Use PostgreSQL with EF Core and Npgsql. The MVP has three application-level concepts:

1. Identity users, managed by ASP.NET Core Identity.
2. Stages, imported from the Python compiler.
3. Plans, created and managed by users.

Do not create relational tables for every tile, route, wave, spawn action, enemy, or nested compiler structure in the MVP.

### 5.1 Users and Identity

- Use ASP.NET Core Identity with GUID keys, for example `IdentityUser<Guid>` and `IdentityRole<Guid>`.
- A custom `ApplicationUser : IdentityUser<Guid>` may contain a minimal `CreatedAt` field if useful.
- Do not implement password hashing, credential storage, or authentication cryptography manually.
- Do not add elaborate profile fields, roles, or permissions without an MVP requirement.
- Choose one authentication transport that fits the actual client and existing project: secure cookies for a suitable same-origin web client, or bearer tokens for the Flutter/mobile API client. Do not bolt on multiple authentication schemes without a requirement. Use supported framework/library facilities and document token/session lifetime and client storage assumptions.

### 5.2 `Stages` table

Use the upstream stage identifier as the primary key; it is not a generated GUID.

| Column | PostgreSQL type | Rules / purpose |
|---|---|---|
| `StageId` | `varchar(100)` | Primary key; upstream stage ID |
| `Code` | `varchar(100)` | Nullable display/search code |
| `Name` | `varchar(200)` | Nullable display name |
| `Category` | `varchar(100)` | Nullable stage category |
| `Status` | `varchar(30)` | Not null; preserve compiler completeness status |
| `Data` | `jsonb` | Not null; complete normalized stage document |
| `ContentHash` | `varchar(64)` | Not null; detect changed content |
| `SchemaVersion` | `integer` | Not null; compiler schema version |
| `SourceRevision` | `varchar(40)` | Not null; upstream game-data revision |
| `UpdatedAt` | `timestamptz` | Not null; successful import/update time |

Requirements:

- Store the **normalized compiler document**, not raw upstream files presented as interpreted data.
- Preserve the compiler's distinction between interpreted fields and unsupported/raw retained fields.
- Preserve stage completeness status; do not treat partial data as complete.
- Keep the full normalized document in `Data` JSONB. Extract only metadata needed for catalog search/filtering into relational columns.
- Stage records are read-only through normal public API endpoints. Only the import process updates them.
- Do not make the API invoke the Python compiler during startup or normal requests.
- Do not assume every stage has every optional field or mechanic.

The current compiler contract is **schema version 3** according to the project context. Verify the actual compiler output and repository before implementing. Treat schema v3 as the expected input unless the project owner has advanced it. Reject or explicitly handle unsupported schema versions; never silently reinterpret an incompatible document.

### 5.3 `Plans` table

| Column | PostgreSQL type | Rules / purpose |
|---|---|---|
| `Id` | `uuid` | Primary key |
| `UserId` | `uuid` | Required FK to Identity user |
| `StageId` | `varchar(100)` | Required FK to `Stages.StageId` |
| `ParentPlanId` | `uuid` | Nullable self-reference; source plan when forked |
| `Title` | `varchar(150)` | Required |
| `Description` | `text` | Nullable |
| `Visibility` | `varchar(20)` | Required; `Private` or `Public` |
| `Content` | `jsonb` | Required; versioned plan document |
| `ContentVersion` | `integer` | Required; starts at `1` |
| `CreatedAt` | `timestamptz` | Required |
| `UpdatedAt` | `timestamptz` | Required |
| `PublishedAt` | `timestamptz` | Nullable |
| `VideoUrl` | `string` | Nullable |

Relationships and constraints:

- Every plan has exactly one owner and one stage.
- A plan may have one parent plan; a parent may have many forks.
- `ParentPlanId` must use `ON DELETE SET NULL`. Deleting a parent must not delete its forks.
- Deleting a stage referenced by a plan must be restricted (`ON DELETE RESTRICT`).
- Configure user-deletion behavior explicitly. If account deletion is implemented, cascading deletion of that user's plans is acceptable and must be tested.
- Default visibility is `Private`.
- `ContentVersion` must be positive.
- Store the visibility value consistently as `Private` or `Public`; enforce allowed values in application validation and, where appropriate, a database check constraint.
- Add indexes for `(StageId, Visibility)`, `(UserId, UpdatedAt DESC)`, and `ParentPlanId`.
- An index on `Stages.ContentHash` may be useful for import comparisons.
- Do not add bookmarks, likes, comments, or other tables within this MVP.

### 5.4 Relational data versus JSONB

Use relational columns for identity, ownership, stage references, visibility, publication metadata, and fork lineage.

Use JSONB for:

- The complete normalized stage document.
- The user-authored deployment-plan document.

Never keep authorization or ownership facts only inside JSONB. Do not prematurely normalize every nested stage structure into separate tables.

### 5.5 Entity mapping and JSON persistence

Choose a JSON persistence approach supported by the repository's actual .NET and Npgsql versions. `JsonDocument`/`JsonElement` or typed JSON mapping may be used, but ensure the chosen approach correctly handles serialization, deserialization, EF tracking, and document lifetime.

Keep strongly typed plan DTOs/models at the application boundary even if the EF entity stores JSON as a JSON document/element. Do not expose EF entities directly from API endpoints.

## 6. Deployment-plan JSON contract

`Plans.Content` contains a versioned document. The initial format is version `1`:

```json
{
  "version": 1,
  "placements": [
    {
      "id": "placement-001",
      "operatorId": "char_002_amiya",
      "position": { "x": 3, "y": 2 },
      "direction": "Right",
      "deploymentOrder": 1,
      "recommendation": {
        "promotion": "E2",
        "level": 60,
        "skillIndex": 2,
        "skillLevel": 7,
        "mastery": 3
      },
      "notes": "Use as the primary damage dealer."
    }
  ],
  "notes": "General strategy notes for this stage."
}
```

### 6.1 Document fields

- `version`: required integer. Initial supported version is `1`.
- `placements`: required array. An empty array is valid.
- `notes`: optional plan-wide notes.

### 6.2 Placement fields

- `id`: required unique identifier within this plan document.
- `operatorId`: required non-empty operator/catalog identifier.
- `position.x`: required non-negative integer grid column.
- `position.y`: required non-negative integer grid row.
- `direction`: required cardinal direction: `Up`, `Right`, `Down`, or `Left`.
- `deploymentOrder`: required positive integer describing relative deployment order.
- `recommendation`: optional operator investment/skill recommendation.
- `notes`: optional placement-specific notes.

For the initial MVP, require deployment-order values to be unique within a plan unless the product owner explicitly chooses to support simultaneous placements. Do not infer a time duration from deployment order.

Default to rejecting duplicate `operatorId` values within one plan unless the product owner confirms that repeated instances are a required use case. Keep this rule isolated so it can be changed later.

### 6.3 Recommendation fields

All fields are optional:

- `promotion`: `E0`, `E1`, or `E2`.
- `level`: recommended operator level; validate basic positive/range constraints only when authoritative operator data is available.
- `skillIndex`: one-based skill slot index.
- `skillLevel`: recommended skill rank, from `1` through `7`.
- `mastery`: recommended mastery rank, from `0` through `3`.

Validation rules:

- `skillIndex` and `skillLevel` must either both be present or both be absent.
- Prefer requiring a selected skill when `mastery` is supplied.
- Validate basic numeric ranges.
- Do not claim that an operator has a particular skill or mastery option without an authoritative operator catalog.
- Do not duplicate operator names, portraits, rarity, class, or full skill descriptions in every placement. Those belong to a future operator catalog/data source.
- Recommendations are user-authored suggestions, not account requirements or verified operator builds.

### 6.4 Coordinate convention

The intended plan coordinate convention is logical map-grid coordinates, not screen pixels:

- `(0, 0)` is the top-left grid cell.
- `x` increases to the right.
- `y` increases downward.
- Coordinates are integer tile positions.

**Before implementation, inspect representative schema-v3 compiler output and verify its map grid ordering and coordinate representation.** Do not assume an upstream array index automatically equals an `(x, y)` coordinate. If the compiler's convention differs, document and implement one explicit conversion at the import/API boundary so the client and stored plan contract agree.

Validate coordinates against map bounds and existing tile positions only when the imported stage document provides enough reliable information to do so. Do not implement terrain-specific deployment legality or other gameplay rules.

### 6.5 Versioning and serialization

- Keep the database `ContentVersion` consistent with JSON `version`.
- Reject unsupported plan document versions rather than interpreting them as v1.
- If the plan format changes, add an explicit conversion/migration strategy.
- Plan document versioning is independent of stage compiler `SchemaVersion`.
- Serialize enums as strings (`Right`, `E2`), not numeric enum ordinals.
- Configure `System.Text.Json` consistently for request parsing, response output, and persisted documents.
- Apply reasonable JSON size and placement-count limits.

## 7. Stage compiler integration

The Python compiler is a separate project and remains the source of normalized stage documents. Expected output layout:

```text
output/
├── manifest.json
└── stages/
    ├── <stage-id>.json
    └── ...
```

Implement a separate importer entry point (for example, a CLI command or dedicated importer mode). Do not import all stage files on every API request.

Importer responsibilities:

1. Read and parse the manifest.
2. Check the compiler/schema version against supported versions.
3. Read each stage document.
4. Validate required document structure and metadata.
5. Extract relational columns only from fields verified in the actual output contract.
6. Store the complete normalized stage document in `Stages.Data`.
7. Store source revision, schema version, content hash, status, and update time.
8. Report imported, unchanged, skipped, and failed records.
9. Be idempotent: importing the same dataset twice must not create duplicate stages or unnecessary content changes.
10. Avoid deleting all existing stage records before the incoming dataset has been validated.

For the MVP, a straightforward upsert-based importer is enough. Do not build a complex dataset activation, rollback, or multi-version platform unless required.

If one stage is malformed, report it and continue with other independent stages when safe. Never silently report a failed stage as imported. Do not discard unknown normalized fields when storing a stage document.

## 8. API surface

Implement these MVP endpoints, adapting route conventions to the existing solution while preserving behavior:

| Method | Route | Access |
|---|---|---|
| `GET` | `/api/stages` | Public |
| `GET` | `/api/stages/{stageId}` | Public |
| `GET` | `/api/stages/{stageId}/plans` | Public plans only |
| `GET` | `/api/plans/{id}` | Public plan or owner |
| `POST` | `/api/plans` | Authenticated |
| `PUT` | `/api/plans/{id}` | Owner only |
| `DELETE` | `/api/plans/{id}` | Owner only |
| `POST` | `/api/plans/{id}/fork` | Authenticated; source public, or own plan if supported |
| `GET` | `/api/users/me/plans` | Authenticated |

Authentication endpoints must use ASP.NET Core Identity or a thin, deliberate API layer around Identity. Do not create a custom password system.

### 8.1 Stage endpoints

- Stage listing must be paginated.
- Return lightweight stage-list DTOs; do not return every large stage JSON document in a catalog listing.
- The stage detail endpoint returns the normalized stage document and its schema/source metadata.
- Filters should use metadata that actually exists in imported data.

### 8.2 Plan authorization and visibility

- Private plans are visible only to their owner.
- Public plans are readable anonymously.
- Only the owner can edit, publish/unpublish, or delete a plan.
- Always derive `UserId` from the authenticated principal. Never trust a client-supplied owner ID.
- Public stage-plan listings must never include private plans.
- Users may fork public plans. Forking one's own private plan may be supported, but document and test the policy.
- A fork receives a new ID and the current user as owner.
- A fork retains the source stage and copies the plan content as an independent snapshot.
- Editing a fork must not change its parent.
- Deleting a parent must not delete its forks.
- Do not recursively copy the parent’s fork tree.

### 8.3 Plan create/update behavior

- Validate that the stage exists before creating a plan.
- Validate the plan document and supported version.
- Server-assign plan ID, owner, timestamps, initial visibility, and content version.
- On update, preserve immutable fields such as `Id`, `UserId`, `CreatedAt`, `StageId` (unless stage reassignment is deliberately supported), and `ParentPlanId`.
- Update `UpdatedAt` only after a successful modification.
- Default new plans to `Private`.
- Define publication timestamp semantics consistently. Prefer recording the first publication time and preserving it after unpublishing; document and test the chosen behavior.
- Return request/response DTOs, never EF Core entities.

### 8.4 HTTP behavior

Use appropriate status codes:

- `200 OK` for successful reads and updates.
- `201 Created` for creation and forking.
- `204 No Content` for successful deletion.
- `400 Bad Request` for malformed input and validation errors.
- `401 Unauthorized` for unauthenticated access.
- `403 Forbidden` or `404 Not Found` for unauthorized-resource access; choose one information-disclosure policy and apply it consistently.
- `404 Not Found` for missing resources.
- `409 Conflict` for relevant concurrency or conflicting operations.

Use consistent Problem Details responses. Do not return stack traces, SQL, secrets, or internal filesystem paths to clients.

## 9. Validation boundary

Implement structural and data-integrity validation, not battle simulation.

Minimum checks:

- Supported plan document version.
- Required document and placement fields.
- Unique placement IDs.
- Non-empty operator IDs.
- Non-negative coordinates.
- Valid cardinal direction.
- Positive and, initially, unique deployment order.
- Valid basic recommendation ranges.
- `skillIndex` and `skillLevel` supplied together.
- Valid stage reference.
- Coordinates within map bounds/existing cells when reliable map information exists.

Do not reject a plan merely because a stage contains unsupported mechanics. Do not infer deployment legality from tile types. Clearly distinguish structural validation from game-rule validation in documentation and API errors.

## 10. Security and operational requirements

- Use ASP.NET Core Identity for credential management.
- Use HTTPS outside local development.
- Keep secrets in environment variables or a suitable secret store; never commit credentials.
- Configure CORS for actual client origins. Do not combine unrestricted wildcard origins with credentials.
- Enforce authorization server-side, not only in the client.
- Do not expose importer operations publicly without suitable authentication/authorization.
- Normal users must not modify stage catalog records.
- Use EF Core parameterized queries; never concatenate user input into SQL.
- Set sensible request-body, JSON-document, and placement-count limits.
- Use structured server-side logging for failures, without logging passwords, tokens, or sensitive authentication material.
- Configure database connection pooling and environment-specific settings using framework/provider defaults unless measurements require tuning.

## 11. Testing expectations

Tests are required. Never state that tests pass unless they were actually executed and passed.

### Unit tests

At minimum cover:

- Valid plan document.
- Unsupported plan document version.
- Empty placements array.
- Duplicate placement IDs.
- Duplicate operator placement policy.
- Invalid direction.
- Negative coordinates.
- Invalid or duplicate deployment order.
- Invalid recommendation values.
- `skillIndex` / `skillLevel` pairing.
- Invalid or missing stage reference behavior.
- Coordinate bounds behavior for stages with known map dimensions.

### Integration tests

At minimum cover:

- Identity registration and authentication flow.
- Stage list and stage detail.
- Stage import idempotency.
- Create plan while authenticated.
- Plan is private by default.
- Private plan is inaccessible to another user and anonymous clients.
- Public plan is accessible anonymously.
- Non-owner cannot update or delete a plan.
- Owner can update and delete their plan.
- Fork creates a plan owned by the second user.
- Fork content is independent from its parent.
- Fork preserves the stage association and parent reference.
- Public stage-plan listing excludes private plans.
- Deleting a parent does not delete its forks.
- PostgreSQL JSONB serialization/deserialization works as expected.

Prefer a real PostgreSQL test instance/container for EF Core integration tests. Do not rely exclusively on EF Core's in-memory provider for relational behavior, migrations, constraints, JSONB, or PostgreSQL-specific queries.

## 12. Documentation and developer experience

The repository README must explain:

- Prerequisites and target .NET version.
- Required configuration/environment variables.
- How to run PostgreSQL locally.
- How to apply EF Core migrations to a fresh database.
- How to run the API.
- How to import compiler output.
- The expected compiler schema version and input folder layout.
- How to run unit and integration tests.
- Authentication approach and local testing flow.
- Main API endpoints and plan JSON contract.
- Known MVP limitations, especially the absence of simulation and pathfinding.

Provide safe example configuration without real secrets. Include an example compiler import command using a configurable input path; do not hardcode a developer-specific absolute path.

## 13. Expected final outcome / definition of done

Do not declare the backend complete merely because the solution compiles. The MVP is complete when the following are demonstrated end to end.

### Database and setup

- PostgreSQL schema is created using EF Core migrations.
- Identity uses GUID keys.
- Stages and Plans have the expected relationships, constraints, delete behavior, and indexes.
- Stage and plan JSON documents persist and round-trip correctly as JSONB.
- A fresh development database can be created using documented instructions.

### Stage catalog

- A developer can import representative output from the existing Python compiler.
- The importer checks the manifest and supported schema version.
- At least a representative set of real compiler-generated stages can be imported.
- Re-importing the same output is safe and idempotent.
- The API returns lightweight stage listings and complete normalized stage detail documents.
- Partial/unsupported compiler data is not falsely represented as fully interpreted data.

### Deployment plans and community workflow

- A user can register and authenticate.
- The user can create a plan for an imported stage.
- The plan stores at least two operator placements with different positions and directions.
- The plan stores deployment order and optional promotion/skill recommendations.
- The user can retrieve and update the plan without losing JSON content.
- New plans are private by default.
- The owner can publish and unpublish a plan.
- An anonymous client can retrieve a public plan.
- A second user can fork the public plan.
- The fork belongs to the second user and references its parent.
- Editing the fork does not alter the original.
- The second user cannot retrieve or modify the first user's private plans.

### Quality

- Unit and integration tests cover the critical behavior above.
- Build and test commands have been run and their actual results reported.
- README and API contract documentation are current.
- No simulation, pathfinding, or other explicitly deferred feature is required for completion.

## 14. Required completion report from the agent

At the end of the task, report:

1. Implemented features and any incomplete requirements.
2. Important architecture and schema decisions.
3. Projects and significant files added or changed.
4. EF Core migration commands and setup instructions.
5. Stage import command and an example invocation.
6. Build and test commands actually executed, with pass/fail results.
7. Any test or import cases not run and why.
8. Known limitations and deferred features.

Do not claim success based solely on generated code or an unexecuted test suite. If a requirement could not be completed, state it plainly and explain the remaining work.
