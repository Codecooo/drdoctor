# AGENTS.md — DrDoctor ASP.NET Core Backend

> **Purpose:** Repository-level implementation guidance for the DrDoctor backend. This document defines the product scope, current architecture, data contracts, importer responsibilities, and engineering constraints. Follow it unless the project owner explicitly changes a decision.

## 1. Product goal

DrDoctor is a community application for creating, discovering, publishing, forking, and discussing visual Arknights deployment strategies.

The MVP is a **visual deployment planner**, not a battle simulator. A user selects a stage, places operators on its map, sets facing direction and deployment order, and optionally records promotion, level, skill, skill-level, mastery, and notes recommendations. Public plans form a browsable community library.

### Confirmed MVP capabilities

1. Browse and retrieve the imported stage catalog.
2. Register and authenticate users with ASP.NET Core Identity.
3. Browse and retrieve an imported operator catalog.
4. Create, retrieve, update, and delete deployment plans.
5. Store placements and recommendations in the versioned plan JSONB document.
6. Save plans as private by default; publish and unpublish them.
7. Browse/filter public plans.
8. Fork a public plan into a separate plan owned by the current user.
9. Associate each plan with the operators used by its placements.
10. Allow authenticated users to star public plans (one star per user per plan; GitHub-style).
11. Allow authenticated users to post flat comments on public plans.
12. Categorize plans using administrator-curated tags.
13. Allow owners to upload and remove a plan thumbnail.
14. Import stage and operator datasets from the existing Python compiler output.
15. Enforce ownership, visibility, and interaction rules server-side.

### Explicit non-goals

Do not implement unless the project owner separately requests it:

- Battle simulation, damage calculation, combat resolution, enemy movement, or pathfinding.
- Automated strategy solving, deployment optimization, or legality simulation.
- Timed skill activation or deployment timeline playback.
- Terrain-specific placement rules beyond structural/map-bound checks already supported.
- Nested/threaded comments or comment reactions.
- Likes, ratings, bookmarks, following, notifications, direct messages, or collaborative editing.
- Plan revision history/version-control beyond the existing fork relationship and JSON document version.
- User-owned operator inventory, recruitment simulation, or account synchronization.
- Microservices, message brokers, or distributed caching.
- A second operator data producer. The Python compiler remains the authoritative source for the normalized operator catalog.

A plan is a human-authored arrangement and set of recommendations. It is not a simulation result or a guarantee that the strategy is legal or successful in-game.

## 2. Current repository architecture — preserve it

The current backend repository is `Codecooo/drdoctor`. The API project is `DrDoctorApi`, with sibling projects `DrDoctorApi.Tests` and `DrDoctorApi.PostgresTests`.

The current implementation uses:

- .NET 11 / ASP.NET Core Web API.
- Minimal API endpoint groups under `DrDoctorApi/Endpoints`.
- PostgreSQL, EF Core, and Npgsql.
- `ApplicationDbContext` derived from `IdentityDbContext<ApplicationUser, IdentityRole<Guid>, Guid>`.
- ASP.NET Core Identity bearer-token endpoints.
- Plan and stage request/response contracts under `DrDoctorApi/Contracts`.
- EF configurations under `DrDoctorApi/Persistence/Configurations`.
- EF migrations under `DrDoctorApi/Migrations`.
- `StageDataImporter` under `DrDoctorApi/GameData/Import`.

Do not replace minimal APIs with controllers, split the application into new projects, or upgrade frameworks/packages without a concrete need. Preserve existing route behavior and useful tests.

The existing `Program.cs` supports the explicit CLI mode `--import-stages <compiler-output-directory>`. Keep it working for compatibility when implementing the expanded importer workflow.

## 3. Agent workflow

Before editing:

1. Inspect the complete solution/repository tree, project files, package versions, current migrations/model snapshot, README, endpoint contracts, and tests.
2. Read this file and preserve the existing architecture.
3. Inspect the existing stage importer and its tests before modifying it.
4. Inspect the **current** `Codecooo/arknights-stage-compiler` README, manifest model/output code, normalized operator model, and representative generated `manifest.json`, stage JSON, and operator JSON. Do not invent field names or infer the compiler's output from old examples.
5. Confirm the compiler version, stage schema version, and operator schema version from the actual artifacts provided to the agent. Current published compiler documentation describes compiler `0.1.0`, stage schema `3`, and operator schema `1`; verify them rather than hardcoding assumptions blindly.
6. Summarize existing behavior, potential compatibility risks, and the implementation order before making broad changes.

While implementing:

- Make small, buildable, testable changes.
- Do not rewrite working code just to match a suggested folder layout.
- Keep the Python compiler separate; do not port it into C# or modify its output contract as a shortcut.
- Do not invent game mechanics, operator metadata, or image URLs.
- Keep EF entities separate from API DTOs.
- Use async I/O and propagate cancellation tokens.
- Use `DateTimeOffset` and UTC timestamps.
- Derive user identity from the authenticated principal; never trust a client-supplied owner ID.
- Do not add packages without a clear technical reason.
- Do not add generic repository wrappers or abstractions for every service.
- Never claim build, migration, importer, or tests passed unless actually executed.

If actual compiler output conflicts with this document, stop and explain the discrepancy. Prefer the verified artifact contract and the smallest safe compatibility change; do not silently reshape compiler output.

## 4. Data ownership and source-of-truth rules

Keep these data boundaries explicit:

| Data | Source of truth |
|---|---|
| Stage metadata and normalized stage mechanics | Compiler stage JSON; stored intact in `Stages.Data` JSONB |
| Operator metadata, promotion phases, skills, asset URLs | Compiler operator JSON; stored intact in `Operators.Data` JSONB |
| Deployment placements and recommendations | `Plans.Content` JSONB |
| Operator IDs used by a plan | Derived from `Plans.Content.placements[*].operatorId`; materialized in `PlanOperators` for querying |
| User stars | `PlanStars` rows |
| User comments | `PlanComments` rows |
| Curated tag catalog | `Tags` rows, seeded/managed by trusted admin tooling |
| Plan-tag assignments | `PlanTags` rows |
| Thumbnail image bytes | Storage provider, outside PostgreSQL |
| Thumbnail metadata/storage key | `Plans` columns |

Do not duplicate comments, stars, tags, operator names/portraits, or image binaries inside the plan JSONB document.

## 5. PostgreSQL model

### 5.1 Identity users

Continue using `ApplicationUser : IdentityUser<Guid>`. Do not create a custom password/authentication implementation. The existing user model does not currently define a profile avatar; do not invent one as part of this task. DTOs may return `avatarUrl: null` only if the client contract needs a consistent optional field, but do not claim that a profile-image feature exists.

### 5.2 Stages

Preserve the existing `Stages` table and its JSONB model. Existing columns include the upstream `StageId` primary key, lightweight metadata, `Status`, `Data`, `ContentHash`, `SchemaVersion`, `SourceRevision`, and `UpdatedAt`.

- Store the complete normalized compiler stage document in `Data`.
- Keep stage records read-only through ordinary user APIs.
- Keep stage import explicit; never run the importer on API startup or on normal requests.
- Preserve idempotent import behavior, status handling, hash verification, path traversal protection, and per-stage failure reporting.

### 5.3 Plans

Preserve the current `Plan` fields and behavior, including `Id`, `UserId`, `StageId`, `ParentPlanId`, `Title`, `Description`, `VideoUrl`, `Visibility`, `Content`, `ContentVersion`, `CreatedAt`, `UpdatedAt`, and `PublishedAt`.

Add nullable thumbnail metadata:

| Column | PostgreSQL type | Purpose |
|---|---|---|
| `ThumbnailKey` | `varchar(500)` nullable | Opaque object/storage key; never a client-supplied filesystem path |
| `ThumbnailContentType` | `varchar(50)` nullable | Server-verified MIME type |
| `ThumbnailUpdatedAt` | `timestamptz` nullable | Last successful replacement time |

Do not store image bytes or assume a public filesystem path in PostgreSQL.

Existing plan behavior remains:

- Private by default.
- Public plans readable anonymously.
- Private plans readable only by their owner.
- Only the owner may update, publish/unpublish, or delete.
- Fork only a public plan.
- A fork receives a new ID/owner/timestamps and independent JSONB content.
- Parent deletion sets `ParentPlanId` to null; it must not delete forks.
- Keep `PublishedAt` as the first-publication timestamp, preserving it across unpublish/republish.
- Preserve plan document version 1 and its existing validation rules unless a separate versioned contract change is approved.

### 5.4 Operators

Create an `Operators` catalog table whose primary key is the canonical compiler `operator_id` string. Use a bounded string key (currently expected to fit `varchar(100)`), not a generated GUID.

Recommended relational columns:

| Column | Type | Notes |
|---|---|---|
| `Id` | `varchar(100)` | Primary key; exact canonical compiler ID |
| `Name` | `varchar(150)` | Required |
| `Appellation` | `varchar(150)` | Required if present in the verified document contract |
| `Rarity` | `smallint` | Required |
| `Profession` | `varchar(50)` | Required |
| `SubProfessionId` | `varchar(100)` | Required |
| `Position` | `varchar(30)` | Required |
| `Tags` | `text[]` | Required; empty array is valid |
| `AvatarUrl` | `text` nullable | Extract from `assets.avatar_url`; null is valid |
| `Data` | `jsonb` | Complete normalized operator JSON document |
| `Status` | `varchar(20)` | Imported compiler result status (`complete` or `partial`) |
| `ContentHash` | `varchar(64)` | SHA-256 of exact compiler output bytes |
| `SchemaVersion` | `integer` | Operator schema version |
| `SourceRevision` | `varchar(40)` nullable | Compiler source revision if supplied |
| `UpdatedAt` | `timestamptz` | Last successful import/update time |

Verify the actual compiler output before finalizing relational requiredness/lengths. Keep all operator skills, phases, unlock conditions, ranks/masteries, skill icon URLs, and other catalog metadata in `Data` JSONB so information is not lost. The relational columns are a query projection, not a replacement for the full normalized document.

The compiler currently documents operator schema version 1 with these fields:

- `schema_version`, `operator_id`, `name`, `appellation`, `rarity`, `profession`, `sub_profession_id`, `position`, `tags`, `phases`, `skills`, and `assets.avatar_url`.
- Each skill includes one-based `skill_index`, exact `skill_id`, unlock metadata, `normal_ranks`, `mastery_ranks`, and nullable `icon_url`.
- `assets.avatar_url` and skill `icon_url` may legitimately be JSON null.

Do not reject an otherwise valid operator or skill because artwork is missing. Do not download, proxy, or store HellaAssets image binaries as part of importing the catalog. Preserve exact immutable image URLs from the compiler as metadata only.

Import compiler results with status `complete` or `partial`. Count/report `skipped` records without importing them. Report `failed` records without creating invalid rows. Do not delete catalog rows merely because they are absent from a later import; that could break existing plan associations. If catalog-retirement behavior is needed, implement it explicitly and safely rather than cascading deletion.

### 5.5 PlanOperators

Create `PlanOperators` as a relational projection of the distinct operator IDs in `Plans.Content.placements`.

- Composite primary key: `(PlanId, OperatorId)`.
- `PlanId` FK to `Plans.Id`, cascade on plan deletion.
- `OperatorId` FK to `Operators.Id`, restrict operator deletion.
- Index `OperatorId` for reverse plan lookup.
- Never accept `PlanOperators` as independently editable client data.
- Synchronize it in the same database transaction as plan create/update/fork operations.
- The existing validator rejects duplicate operator placements; preserve that policy unless the owner explicitly changes it.
- Validate every placement's operator ID against the imported catalog before persisting a plan. An unknown operator is a validation error, not a silently omitted association.

When the operator catalog is imported, reconcile existing plans' `PlanOperators` from their JSONB content. If a plan references an operator missing from the catalog, report that plan-level reconciliation failure and do not silently discard its existing association rows.

### 5.6 PlanStars

Create `PlanStars` with:

- `PlanId uuid` FK to `Plans.Id`.
- `UserId uuid` FK to `AspNetUsers.Id`.
- `CreatedAt timestamptz`.
- Composite primary key or unique constraint `(PlanId, UserId)`.
- Index by `UserId` for a user's starred plans.

One user can star a plan once. Star/unstar operations must be idempotent and safe under concurrent requests. Only authenticated users can star public plans. The server derives `UserId` from the authenticated principal. Do not accept a client-provided star count or create/update a numeric counter from the request.

Do not add a denormalized `StarCount` column initially. Derive it from `PlanStars` in list/detail queries. A cached counter can be considered only after measured performance need and a tested consistency strategy.

### 5.7 PlanComments

Create `PlanComments` with:

- `Id uuid` primary key.
- `PlanId uuid` FK to `Plans.Id`.
- `UserId uuid` FK to `AspNetUsers.Id`.
- `Content varchar(2000)` required, trimmed and non-whitespace.
- `CreatedAt timestamptz` required.
- `UpdatedAt timestamptz` nullable.
- `DeletedAt timestamptz` nullable for soft deletion.
- Index `(PlanId, CreatedAt DESC)`; use a filtered/partial index for non-deleted comments if supported by the provider/migration.

Comments are flat. Do not add parent/reply columns. Only authenticated users can comment on public plans. Only the comment author may edit/delete their own comment. Exclude soft-deleted comments from normal content responses and counts. Preserve comment rows when a plan becomes private; hide them through the plan's visibility rules. Republishing can make existing comments visible again.

### 5.8 Tags and PlanTags

Use a curated tag catalog. Ordinary users can assign existing active tags but cannot create, rename, deactivate, or delete tags.

`Tags`:

- `Id uuid` primary key.
- `Name varchar(50)` required.
- `Slug varchar(60)` required and unique.
- `Description varchar(250)` nullable.
- `IsActive boolean` required, default true.
- `DisplayOrder integer` required.

`PlanTags`:

- Composite key `(PlanId, TagId)`.
- Plan FK cascades on plan deletion.
- Tag FK restricts deletion; deactivate tags instead of deleting them.
- Index `TagId`.

Seed curated tags idempotently with stable IDs or deterministic slug-based upsert behavior. Initial product suggestions: `1p-relay`, `low-rarity`, `afk`, `boss-kill`, `trust-farming`, `challenge-mode`, `event-stage`, `risk-18-plus`, `fast-clear`, and `no-6-star`. These are initial seed data, not a permanently closed enum.

On plan create/update, treat `TagIds` as the complete desired assignment set. Reject unknown or inactive tag IDs. A missing/empty list on an update clears assignments; document this full-replacement behavior.

For a fork, copy the source plan's current tag assignments (subject to those tags still being active), but do not copy comments or stars. Do not reuse the source plan's thumbnail storage key; the fork starts without a thumbnail and can upload its own.

### 5.9 Delete behavior

Configure EF relationships explicitly and test them against PostgreSQL:

- Deleting a plan cascades its `PlanStars`, `PlanComments`, `PlanOperators`, and `PlanTags`.
- Deleting an operator is restricted while referenced by `PlanOperators`.
- Deleting a tag is restricted while referenced by `PlanTags`; deactivation is preferred.
- Deleting a parent plan sets child `ParentPlanId` to null; do not cascade-delete forks.
- User deletion behavior must be explicit and consistent with Identity/account-deletion policy. Do not create accidental cascade paths.
- Stage deletion remains restricted while plans reference it.

## 6. Plan document v1 and operator validation

The existing plan document v1 remains the authoritative deployment content. Its shape is:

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

Maintain current rules: supported version 1 only; empty placement array valid; unique placement IDs; unique operator IDs unless product policy changes; non-empty operator IDs; non-negative integer coordinates; cardinal direction `Up`, `Right`, `Down`, `Left`; positive unique deployment orders; recommendation range/pairing rules; JSON size and placement limits; coordinate validation only when stage data supports it.

New/updated/forked plans must also validate that each placement `operatorId` exists in `Operators`. Validate distinct IDs with one efficient database query. The JSONB document remains the source of truth; names, rarity, portraits, and skills must not be copied into each placement.

## 7. Compiler importers — critical requirement

The backend must import **both stages and operators** from one Python compiler output directory. Do not forget the importer when changing the database model.

Current compiler repository: `https://github.com/Codecooo/arknights-stage-compiler`.
Current documented output layout:

```text
<compiler-output>/
├── manifest.json
├── stages/
│   └── <stage-id>.json
└── operators/
    └── <operator-id>.json
```

Current documented versions: compiler `0.1.0`, stage schema version `3`, operator schema version `1`. Always verify the actual manifest and document files supplied to the implementation environment.

### 7.1 Preserve and extend StageDataImporter

The existing `StageDataImporter` already validates compiler/stage schema versions, manifest entries, SHA-256, stage metadata, relative output paths, and per-stage failures, and supports idempotent upserts. Preserve these behaviors and its tests. Do not regress `--import-stages <directory>`.

### 7.2 Add OperatorDataImporter

Add a separate importer for manifest `operators` and `operators/<operator-id>.json`. It must:

1. Parse and validate the same compiler manifest; require the declared operator schema version supported by the backend.
2. Handle manifest result statuses explicitly: import `complete` and `partial`; count `skipped`; report `failed`; reject unknown statuses.
3. Require `output` and SHA-256 for importable entries; skipped entries must not require output files.
4. Apply the same relative-path/path-traversal protections as `StageDataImporter`.
5. Verify SHA-256 against the exact operator JSON bytes before parsing.
6. Parse and validate operator JSON schema version and ensure document `operator_id` exactly matches manifest `operator_id` and filename identity.
7. Map query/display fields (`name`, `appellation`, `rarity`, `profession`, `sub_profession_id`, `position`, `tags`, `assets.avatar_url`) to relational columns.
8. Store the full operator document unchanged/faithfully in JSONB, including phases, skill slots, unlocks, normal ranks, mastery ranks, and nullable skill icon URLs.
9. Accept null `assets.avatar_url` and null skill `icon_url`; missing artwork must never invalidate an otherwise valid operator/skill.
10. Upsert idempotently using content hash/schema/source revision; distinguish imported, updated, unchanged, skipped, and failed counts.
11. Continue independent records after an individual file failure, and return a non-zero CLI exit code if failures occur.
12. Avoid making network calls or downloading image binaries. The compiler has already resolved remote asset metadata.
13. Do not delete operators absent from a later manifest; protect existing plan references.
14. Log useful diagnostics without logging large JSON documents or secrets.

Use a nullable `AvatarUrl`. Do not create fake avatar or skill icon URLs or local placeholder files. The client renders its generic placeholders when URLs are null.

### 7.3 Synchronize existing plans after operator import

After successfully importing operator records, reconcile `PlanOperators` for existing plans from `Plans.Content`:

- Parse each plan document with the existing plan JSON options/contract.
- Extract distinct placement operator IDs.
- Verify all referenced IDs exist in `Operators`.
- Upsert the exact relation set transactionally per plan.
- Empty placements should result in no `PlanOperators` rows.
- If any referenced ID is missing or a legacy document is malformed, report the plan ID and reason; do not silently drop relation rows or falsely report successful reconciliation.
- Make this reconciliation idempotent and test it.

For newly created, updated, and forked plans, synchronize their `PlanOperators` as part of the same transaction as the plan changes. Do not rely on a future catalog import to update ordinary plan writes.

### 7.4 Combined import command

Keep the existing `--import-stages <directory>` command working. Add `--import-operators <directory>` and a recommended `--import-game-data <directory>` command that runs both importers against the same compiler output and prints a combined report.

The combined command must:

- Import stages and operators without silently skipping either dataset.
- Report stage and operator imported/updated/unchanged/skipped/failed counts separately.
- Report plan-operator reconciliation results.
- Exit non-zero if either importer has failures or reconciliation failures.
- Not be invoked automatically during API startup or ordinary requests.
- Use the existing connection-string configuration and cancellation/exit-code conventions.

If the compiler manifest lacks operator data, `--import-game-data` must fail clearly rather than pretending the catalog is populated. The stage-only compatibility command may continue to import stage-only data.

## 8. API contract

Keep minimal APIs and the current `/api` route style. Return DTOs, never EF entities.

### 8.1 Plans

Preserve existing routes and add/extend:

| Method | Route | Access | Behavior |
|---|---|---|---|
| `GET` | `/api/plans/mine` | Authenticated | Owner's paginated plan list, including community metadata |
| `GET` | `/api/plans/public` | Anonymous | Public discovery list with filters and sorting |
| `GET` | `/api/plans/{planId}` | Public plan or owner | Full plan content and metadata |
| `POST` | `/api/plans` | Authenticated | Create private plan; accepts `TagIds` |
| `PUT` | `/api/plans/{planId}` | Owner | Update editable fields/content/tag set and synchronize operators |
| `PUT` | `/api/plans/{planId}/publish` | Owner | Publish |
| `PUT` | `/api/plans/{planId}/unpublish` | Owner | Unpublish |
| `POST` | `/api/plans/{planId}/fork` | Authenticated; source must be public | Create independent private copy |
| `DELETE` | `/api/plans/{planId}` | Owner | Delete owned plan and dependent relational data |

Public list filters: `stageId`, repeated `tag` slug values, and repeated `operatorId` values. Initial multiple-filter semantics are OR within each repeated filter collection (match any requested tag and any requested operator); stage filter is AND with those groups. Document this behavior. Sorting: `newest` (default), `popular` (star count descending), and `updated`. Use stable secondary ordering by ID/publication time. Never include private plans.

### 8.2 List/detail response metadata

Plan list/detail DTOs should expose:

- Existing plan identity/title/stage/description/video/visibility/version/timestamps.
- Author summary containing user ID and username. Do not fabricate profile fields absent from `ApplicationUser`.
- `thumbnailUrl` using the authorized API thumbnail route, not a raw local filesystem path.
- Operators used (operator ID, name, rarity, avatar URL), ordered by first placement/deployment order where practical. Do not include full operator JSON for every card.
- Assigned tags (ID, name, slug).
- `starCount`, `commentCount` (excluding deleted comments), and `isStarred` for the current user.
- For anonymous requests, `isStarred` is false.

Calculate counts and `isStarred` in database projections/subqueries. Do not load complete JSONB content for card listings. Do not add denormalized counters without a measured need.

The full plan detail response additionally includes the complete versioned `Content` JSONB DTO.

### 8.3 Stars

| Method | Route | Access |
|---|---|---|
| `PUT` | `/api/plans/{planId}/star` | Authenticated, public plan only |
| `DELETE` | `/api/plans/{planId}/star` | Authenticated, public plan only |

No request body. Derive current user ID from claims. PUT is idempotent; DELETE is idempotent. The unique composite key prevents duplicates, including races. Return `{ isStarred, starCount }` after the operation. Private plans should not be starable; inaccessible plans follow the API's consistent 404 information-disclosure policy.

### 8.4 Flat comments

| Method | Route | Access |
|---|---|---|
| `GET` | `/api/plans/{planId}/comments?page=1&pageSize=20` | Public plan only |
| `POST` | `/api/plans/{planId}/comments` | Authenticated, public plan only |
| `PATCH` | `/api/plans/{planId}/comments/{commentId}` | Comment author; plan must remain public |
| `DELETE` | `/api/plans/{planId}/comments/{commentId}` | Comment author; plan must remain public |

- Paginate with bounded page size; use a consistent ordering (document newest-first or oldest-first).
- Comment body is plain text, trimmed, non-empty, maximum 2,000 characters.
- The server assigns comment ID, user ID, and timestamps.
- Author can edit; set `UpdatedAt`.
- Delete is soft-delete using `DeletedAt`; hide deleted content from normal responses and counts.
- No replies, markdown rendering service, mentions, or reactions in this task.
- Authenticated users may comment on any public plan, including their own.

### 8.5 Tags

| Method | Route | Access |
|---|---|---|
| `GET` | `/api/tags` | Public; return active tags ordered by `DisplayOrder`, then name |
| `GET` | `/api/tags/{slug}` | Public; active tag only |

No user-facing create/update/delete endpoints are needed. Use an idempotent seed process/migration for the initial curated tags. Tag assignment is done through `TagIds` on create/update. Validate IDs are known and active.

### 8.6 Operators

| Method | Route | Access |
|---|---|---|
| `GET` | `/api/operators` | Public, paginated/filterable catalog |
| `GET` | `/api/operators/{operatorId}` | Public operator detail |

Expose relational summary fields in list results and the complete normalized operator DTO/document in detail. Filter only on fields actually imported (for example profession, rarity, position). Do not make operator catalog mutations available to ordinary users. Operator updates come from the importer.

### 8.7 Thumbnail upload/serve/delete

| Method | Route | Access | Behavior |
|---|---|---|---|
| `PUT` | `/api/plans/{planId}/thumbnail` | Owner | Upload or replace multipart image |
| `GET` | `/api/plans/{planId}/thumbnail` | Public plan or owner | Stream current thumbnail; return 404 if absent/inaccessible |
| `DELETE` | `/api/plans/{planId}/thumbnail` | Owner | Remove thumbnail reference and stored object |

Use a storage abstraction with a local persistent implementation for development; design it so an object-store provider can replace the filesystem without changing business logic. Store only an opaque key and verified content type in PostgreSQL. Do not expose local paths or serve a private plan's thumbnail anonymously.

Upload rules:

- Max 5 MiB initially.
- Accept JPEG, PNG, and WebP only; reject SVG and arbitrary files.
- Verify file signatures rather than trusting extension or client MIME header.
- Generate storage keys on the server; never use the original filename as a path.
- Keep storage outside PostgreSQL and outside ephemeral container layers in production.
- On replacement, successfully store the new image and update DB metadata before deleting the old blob. Clean up the new blob if DB persistence fails. Log/retry orphan cleanup failures.
- Ensure plan deletion also attempts to remove the associated blob; storage cleanup failure must be observable and must not return a success claim that the blob was removed.

Avoid adding an image-processing dependency unless the task explicitly requires resizing. The initial MVP may store validated originals and let the client display them in a fixed thumbnail container.

## 9. EF Core, transactions, and consistency

- Add explicit `IEntityTypeConfiguration<T>` for new entities.
- Use composite keys/unique constraints for join tables and stars.
- Configure all delete behaviors explicitly.
- Use transactions for plan JSONB + PlanOperators + PlanTags changes.
- Synchronize operator and tag associations from authoritative inputs; do not mutate them in detached non-transactional follow-up requests.
- Avoid N+1 queries in list/detail/comment/operator endpoints.
- Use no-tracking projections for read-only listing endpoints.
- Ensure popular sorting counts stars from `PlanStars` and comment counts exclude soft-deleted comments.
- Avoid duplicate star races by using the database constraint and handling unique-violation/idempotent behavior safely.
- Avoid returning EF entity graphs directly.

## 10. Migrations and backwards compatibility

- Add a new EF Core migration; do not rewrite the existing applied migration history casually.
- Update the model snapshot.
- Preserve existing stages and plans, plan JSONB v1, current routes, Identity setup, and `--import-stages` behavior.
- New join tables begin empty on migration. The operator importer must backfill/synchronize `PlanOperators` for existing plans once the catalog is available.
- Do not fabricate an operator catalog from existing plan placements; import canonical operator records from compiler output first.
- Document migration and combined import order.

## 11. Testing expectations

Do not rely exclusively on EF Core InMemory for relational constraints, JSONB, migrations, concurrent stars, or provider-specific queries. Use the existing `DrDoctorApi.PostgresTests` Testcontainers PostgreSQL suite for database behaviors.

### Importer tests

- Existing stage importer tests continue to pass.
- Operator manifest/schema version validation.
- Complete and partial operators import; skipped records are counted; failed/malformed records are reported.
- SHA-256 validation and safe output path checks.
- Operator ID agreement between manifest, filename, and document.
- Nullable avatar URL and null skill icon URLs are accepted.
- Full operator JSONB is preserved through import/round trip.
- Reimport is idempotent; changed hashes update records.
- One invalid operator does not prevent independent valid operators from importing.
- Operators absent from a later manifest are not deleted.
- Existing plans' PlanOperators are synchronized after operator import.
- Missing referenced catalog IDs report reconciliation failures without silently deleting old links.
- Combined import reports both stage and operator results and exits nonzero on failures.

### Plan/community tests

- Create/update/fork synchronizes PlanOperators and PlanTags transactionally.
- Unknown operator IDs are rejected; repeated operator IDs continue to follow existing validator policy.
- Tag assignment accepts active IDs and rejects unknown/inactive IDs; update replaces full tag set.
- Fork copies tags and document; fork gets independent operator associations; it does not copy comments/stars/thumbnail.
- Star is idempotent; unique `(PlanId, UserId)` enforced; concurrent requests do not duplicate rows.
- Anonymous and non-owner users cannot star or comment on private plans.
- Public plan can be starred/commented on by authenticated users.
- Owner can edit/delete own comment; other users cannot.
- Soft-deleted comments are excluded from normal list/count.
- Unpublishing hides comments/stars from public API but retains records.
- Public discovery never returns private plans and filters by stage/tag/operator correctly.
- Popular sort is based on actual star count; `isStarred` is user-specific.
- Thumbnail upload validates content type/signature/size; owner authorization; GET visibility; replacement cleanup; deletion behavior.
- Existing plan CRUD/publish/fork and stage endpoint tests remain green.
- PostgreSQL migration applies to a fresh database and to the existing schema without data loss.

## 12. Documentation and completion report

Update `DrDoctorApi/README.md` to document:

- .NET 11 and PostgreSQL setup.
- migrations.
- authentication.
- stage-only, operator-only, and combined import commands.
- the expected compiler manifest/output layout and supported versions.
- operator catalog import semantics and nullable artwork behavior.
- plan/operator/tag/comment/star/thumbnail data contracts.
- thumbnail storage configuration and persistent production storage requirement.
- new API routes and access rules.
- unit and PostgreSQL test commands.

At completion, report:

1. Features implemented and anything incomplete.
2. Schema/entity relationships and notable decisions.
3. Migration name and commands actually run.
4. Import commands and a real compiler-output import result if available.
5. Files added/changed.
6. Build, test, and PostgreSQL test commands actually executed, with results.
7. Tests/import scenarios not run and why.
8. Remaining limitations and operational notes.

Do not claim that a migration was applied, compiler data imported, storage verified, or tests passed unless it was actually run and the result observed.
