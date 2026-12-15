# AGENTS.md — DrDoctor Flutter Client

> **Purpose:** This file is the implementation contract for the DrDoctor Flutter application. Follow it when designing, implementing, reviewing, or modifying the client. The Figma design and the user's OpenAPI document are the primary product/design and API references. Do not invent UI details or backend capabilities.

## 1. Product overview

**DrDoctor** is an Arknights community application for discovering, publishing, and discussing stage strategy showcases. The current MVP is deliberately a **video-based strategy showcase**, not a visual deployment editor.

A user should be able to discover an Arknights stage, find strategies for that stage, watch or open a creator's strategy video, read the description, see its tags and thumbnail, star it, and discuss it through comments. An authenticated user should be able to publish their own showcase using a video URL, title, description, selected stage, curated tags, and an uploaded thumbnail.

The visual drag-and-drop operator-on-stage editor is deferred. Do not implement it as part of this MVP, even if the backend retains its plan-placement JSONB model for future use.

### 1.1 Brief Arknights context

Arknights is a tactical tower-defense game. The player is addressed as the **Doctor** and commands units called **Operators**. A stage contains a battlefield/map, enemy routes, and an objective enemies attempt to reach. Operators have different combat roles and placement characteristics; some are intended for melee tiles and others for ranged tiles. Operators belong to a broad profession/class (for example Guard, Defender, Sniper, Caster, Medic, Supporter, Specialist, or Vanguard) and a more specific sub-profession/archetype. Operators also have rarity, promotion phases, levels, and skills.

For this MVP, that game context is used to organize stage strategy content. The Flutter client is **not** a game simulator and does not need to reproduce combat, enemy movement, deployment legality, pathfinding, skill timing, damage calculations, or the in-game battlefield editor.

### 1.2 Terminology mapping — mandatory

The backend and compiler use data-oriented names. The Flutter UI and client code must use player-facing terminology:

| Backend/compiler terminology | Flutter/client terminology |
|---|---|
| `profession` | **class** |
| `sub_profession_id` / `subProfessionId` | **archetype** |
| `operator` | **Operator** |
| `stage` | **Stage** |
| `plan` | **Strategy** or **Strategy Showcase** in user-facing text |

Do not display “Profession” or “Sub-profession” in the Flutter UI. Do not rename the backend JSON keys when sending or receiving requests. Map the wire fields to client model properties such as `operatorClass` and `archetypeId`/`archetype` in the data layer. Keep serialization/deserialization mappings explicit and tested. When displaying existing backend types, retain exact enum/string values in the API layer and translate labels only in presentation code.

## 2. Sources of truth and precedence

Follow these rules in order:

1. **Figma:** source of truth for visual appearance, layout, spacing, typography, colors, assets, icons, component dimensions, states, and navigation appearance. Reproduce the supplied design faithfully. Do not redesign, approximate, or “improve” it without permission.
2. **User-provided OpenAPI document:** source of truth for endpoint paths, HTTP methods, query parameters, request schemas, response schemas, authentication requirements, and status/error responses.
3. **Current backend implementation and `DrDoctorApi/README.md`:** use to cross-check the OpenAPI document and to investigate discrepancies or undocumented behavior. Relevant backend project: `../DrDoctorApi/` when working from the Flutter project folder; repository: `Codecooo/drdoctor`.
4. **Static fixtures:** allowed only for product UI that has no corresponding backend endpoint/data source. Never use static fixtures to hide a broken request to an endpoint that does exist.

### 2.1 Required discovery before implementation

Before writing feature code:

- Inspect the complete Flutter project and preserve any existing conventions or working code.
- Locate and read the Figma link/file shared by the user. Inspect all relevant frames, components, variants, typography, colors, spacing, icon assets, image assets, and screen flows. Use the Figma integration/MCP available to the agent if available. Export/use the actual supplied assets rather than drawing approximations.
- Locate and read the OpenAPI file supplied by the user (`openapi.json`, `openapi.yaml`, `swagger.json`, or the exact named attachment). Also inspect the API's `/openapi/v1.json` document if the backend can be run and the user's document is unavailable.
- Build a concise screen-to-endpoint mapping before implementing the screens.
- Cross-check actual backend implementation when the OpenAPI document appears stale or omits important behavior.

If the Figma source cannot be accessed, **do not invent the design**. Tell the user exactly what access or export is missing and proceed only with tasks that do not require guessing the UI, unless the user explicitly authorizes a temporary approximation.

If the OpenAPI file cannot be found/read, do not claim it was used. Check the backend OpenAPI endpoint and backend source/README as secondary evidence. Mark API contracts that were not confirmed by the supplied OpenAPI document in the final report. Do not invent endpoints, fields, token shapes, or request payloads.

## 3. Exact Figma implementation requirements

- Recreate the supplied Figma frames as closely as Flutter allows: dimensions, hierarchy, spacing, alignment, color, text style, iconography, borders, radii, shadows, image crop, and navigation.
- Use Figma's design tokens consistently. Create centralized `AppColors`, `AppTypography`, spacing/radius constants, and reusable widgets from actual inspected values; do not guess arbitrary values when Figma values exist.
- Use the supplied fonts and assets where licensing and project availability permit. Register font families and assets in `pubspec.yaml` correctly.
- Match the Figma component variants and states (selected/unselected, enabled/disabled, loading, empty, error, hover/focus where relevant).
- Preserve actual image assets. Do not substitute unrelated stock imagery or generated artwork for supplied Figma assets.
- Do not use a default Material 3 look if it visibly conflicts with Figma. Theme Flutter's Material/Cupertino widgets or build custom widgets to match the design.
- Keep the app responsive across the target device sizes represented by the Figma frames. Avoid overflow, clipped labels, and fixed dimensions that break on smaller phones. Preserve the composition at the intended mobile size first.
- Do not add extra navigation items, cards, sections, or new design language that is not in Figma or explicitly requested.
- Use meaningful semantic labels and accessible tap targets without changing the intended visual design.

## 4. MVP scope and feature priorities

Implement features in this order. Complete and verify the highest-priority tier before spending time on lower-priority work. Do not start deferred features while a higher-priority user journey is incomplete.

### P0 — Essential foundation and design fidelity

1. Inspect Figma, OpenAPI, backend contracts, and current Flutter project.
2. Establish the Flutter app structure, design tokens, shared components, routing, and navigation exactly as represented in Figma.
3. Set up backend configuration and typed API integration immediately. Do not build the app as a static prototype and “connect it later.”
4. Implement common loading, empty, error, retry, and unauthorized states consistent with Figma.
5. Support the target mobile layout shown in Figma without overflow.

### P1 — Authentication and session

1. Register and log in using the actual Identity endpoints and request/response schemas in OpenAPI.
2. Persist credentials securely using platform secure storage; never store access/refresh tokens in plain shared preferences or source code.
3. Add authenticated API requests and handle token expiry/refresh only according to the documented Identity contract. The current backend README describes ASP.NET Core Identity bearer tokens as protected/opaque tokens, not JWTs; do not assume they are JWTs or decode them to obtain user data.
4. Implement logout/session clearing and authenticated/anonymous navigation states.
5. Never fabricate a user identity or silently switch to demo authentication.

### P2 — Stage discovery

1. Load stage catalog from the backend (`GET /api/stages` according to the current API README; verify exact path/query/response in OpenAPI).
2. Implement stage listing, pagination, category/type filters where supported, and stage detail.
3. Show the stage name/code/type and any stage image/map information that the Figma design actually displays and the API response supplies.
4. Handle stages without image assets gracefully using a design-consistent placeholder.
5. If Figma includes event/stage groupings not provided by the backend, use clearly isolated static fixture data only for those missing groupings and report the gap.

### P3 — Strategy discovery and dashboard

1. Load public strategies from the backend (`GET /api/plans/public` according to the current API README; verify in OpenAPI).
2. Build the dashboard using backend data wherever endpoints exist. At minimum, connect featured/trending/latest/public strategy sections to the public plans endpoint and documented sort options.
3. Build strategy listing cards with the API's available metadata: title, author, stage, thumbnail URL, tags, star count, and comment count. Do not invent author avatars, operator lists, dates, or engagement metrics.
4. Implement public strategy detail from `GET /api/plans/{planId}`.
5. Display the strategy thumbnail, video link/player behavior, description, associated stage, tags, author, star state/count, and comments entry point according to Figma.
6. Launch external video URLs safely. If the URL belongs to a supported embedded provider and the design requires in-app playback, embed only when the provider and URL can be validated. For unsupported providers, provide a clear external-open action. The backend stores a video URL; it does not host video binaries.

### P4 — Publish a video strategy showcase

This is the central creation flow for the current MVP.

1. Require authentication.
2. Select a stage using the real stage catalog.
3. Enter title, description, and a valid HTTP/HTTPS video URL. The current product decision is video showcase; do not expose visual placement editing.
4. Load curated tags from the backend (`GET /api/tags`) and allow assigning the tags supported by the create request.
5. Allow the owner to upload a thumbnail using the documented thumbnail endpoint and multipart field name.
6. Create the strategy using the exact OpenAPI request contract. The current backend plan model still requires the versioned plan document; for this video-only MVP use a valid empty deployment document (`version: 1`, `placements: []`, optional notes) if the OpenAPI/backend contract confirms this is accepted. Do not omit `content` or invent a separate showcase endpoint.
7. The current backend creates plans as private by default. Follow the documented sequence: create the plan, upload its thumbnail if supplied, then publish using the documented publish endpoint. Handle partial failure without falsely telling the user the strategy is published. If upload fails after plan creation, keep the private draft and offer retry.
8. Validate required fields and display backend validation problems in the form.
9. Do not implement an image editor or thumbnail generator. Use the uploaded image and the backend storage contract.

### P5 — Community interactions

1. Star/unstar public strategies using the documented idempotent endpoints. Reflect `isStarred` and `starCount` from the response; prevent duplicate taps while a request is in flight.
2. Load paginated comments for public strategies.
3. Authenticated users can create comments; authors can edit/delete their own comments according to API authorization.
4. Reflect comment counts and updated comment lists without requiring a full app restart.
5. Show appropriate sign-in prompts for anonymous users attempting authenticated interactions.

### P6 — Profile and personal strategy management

1. Load the current user's strategies using the documented `/api/plans/mine` endpoint.
2. Show private/public strategy status and available owner actions (view, edit metadata, publish/unpublish, delete) only when those actions are actually supported by the OpenAPI contract.
3. Do not invent user profile editing, avatar upload, follower counts, or account settings endpoints. Use only identity data actually available from the authentication/session contract.
4. Use design-consistent initials/default avatar placeholders if the API has no avatar field.

### P7 — Optional / lower priority dashboard content

- **Events/announcements:** the current backend has no documented event/announcement catalog. If the Figma dashboard includes an events/news area, use a small, clearly isolated static fixture and tell the user it is static because no corresponding backend endpoint exists.
- **Recommended strategies:** no personalized recommendation endpoint is currently documented. Use backend `popular`/`newest` public strategy results for generic recommendations; do not describe this as personalized. Report that personalized recommendations are not present in the backend.
- **Text search:** the current backend README documents public-plan filters for stage, tag, and operator ID, but not a free-text title query. Verify OpenAPI. If no query parameter exists, implement only local filtering over the records already loaded, label/document its limited scope, and report that server-side full-text strategy search is absent. Do not send an invented `q` parameter.
- **Randomizer:** defer unless it is an explicit high-priority Figma requirement. Do not add a fake backend feature. If the Figma design requires a simple random stage shortcut, it may select locally from stages already loaded; mark this as client-only behavior.
- **Operator catalog:** backend endpoints exist, but operator browsing is not a core requirement of the video-showcase MVP. Implement only if P0–P6 are complete and Figma clearly requires it. In that UI, use “Class” and “Archetype,” never “Profession” and “Sub-profession.”

## 5. Backend integration rules

### 5.1 API-first from the beginning

- Establish the base URL, HTTP client, auth interceptor, DTOs, repositories, and error mapping before implementing data-heavy screens.
- Every screen backed by an existing endpoint must consume that endpoint from the beginning. Do not initially hardcode content and leave integration as a later phase.
- Keep API calls out of widgets. Use repositories/data sources and application state/controllers.
- Use typed request/response models. Match JSON names, nullability, enum serialization, date formats, pagination, and error shapes exactly to OpenAPI.
- If OpenAPI code generation is practical and compatible with the project, use it. Otherwise define typed Dart DTOs and explicit JSON serialization. Do not handwave dynamic `Map<String, dynamic>` throughout the UI.
- Resolve relative URLs such as `/api/plans/{id}/thumbnail` against the configured API base URL. Do not concatenate malformed URLs or assume every URL is absolute.
- Do not put credentials, tokens, or environment-specific API hosts in committed source.

### 5.2 No invented endpoints

If there is no suitable API endpoint for a specific UI element:

1. Confirm absence in the supplied OpenAPI document.
2. Cross-check the backend endpoint implementation/README if available.
3. Isolate the missing capability behind a repository/data-source interface.
4. Provide a small static fixture only for that unsupported feature, clearly marked in code and, where appropriate, in the UI as demo/sample content.
5. Record the missing backend capability in the final report, including the UI feature affected and the data currently supplied statically.

Do not:

- invent a route, request field, response field, or auth flow;
- silently use static data after a request to an existing endpoint fails;
- mix static fixtures into production API results without labeling/provenance;
- fabricate successful star/comment/upload/publish interactions.

For an existing endpoint that returns an error or the server is unavailable, show the proper error/retry state. Static data is not an error fallback.

### 5.3 Current backend capabilities to verify against OpenAPI

The following are based on the current `DrDoctorApi/README.md` and must be confirmed against the user's OpenAPI document before use:

| Capability | Current documented route/behavior |
|---|---|
| Register/login | ASP.NET Core Identity under `/api/auth`; `POST /api/auth/register`, `POST /api/auth/login?useCookies=false`, refresh route per OpenAPI |
| Stages | `GET /api/stages` (paginated/filterable), `GET /api/stages/{stageId}` |
| Public strategies | `GET /api/plans/public` with `stageId`, repeated `tag`, repeated `operatorId`, and `sort` (`newest`, `popular`, `updated`) |
| My strategies | `GET /api/plans/mine` |
| Strategy detail | `GET /api/plans/{planId}` |
| Create/update | `POST /api/plans`, `PUT /api/plans/{planId}` |
| Publish/unpublish/delete/fork | `PUT /api/plans/{planId}/publish`, `PUT /api/plans/{planId}/unpublish`, `DELETE /api/plans/{planId}`, `POST /api/plans/{planId}/fork` |
| Stars | `PUT /api/plans/{planId}/star`, `DELETE /api/plans/{planId}/star` |
| Comments | `GET/POST /api/plans/{planId}/comments`, `PATCH/DELETE /api/plans/{planId}/comments/{commentId}` |
| Tags | `GET /api/tags`, `GET /api/tags/{slug}` |
| Thumbnail | `PUT/GET/DELETE /api/plans/{planId}/thumbnail`; upload uses multipart file field `file` and max 5 MiB per README |
| Operators | `GET /api/operators`, `GET /api/operators/{operatorId}` (optional/deferred for this MVP) |

### 5.4 Authentication and transport

- Use the actual OpenAPI-defined Identity request/response models. Do not assume token JSON property names.
- The backend README says its bearer tokens are ASP.NET-protected tokens, not JWTs. Treat them as opaque strings.
- Store tokens using `flutter_secure_storage` or an equivalent platform secure-storage package.
- Attach `Authorization: Bearer <token>` only when a token exists and the endpoint requires/accepts it.
- Handle `401` consistently. If refresh is documented, implement a single-flight refresh flow and retry the original request once. Prevent infinite refresh loops.
- Do not log authorization headers, passwords, tokens, or sensitive form content.
- Configure `API_BASE_URL` using a build-time environment value such as `--dart-define`; do not hardcode `localhost` as a universal device address. Document Android emulator, physical-device, and production base URL configuration as needed.
- Do not weaken production TLS validation. If local development uses HTTP, make the exception explicit and development-only.

## 6. Architecture and code quality

The Flutter repository currently appears to be a newly generated starter project. Inspect before replacing anything. Unless an existing architecture is already established, prefer a simple feature-first structure such as:

```text
lib/
  main.dart
  app/
    app.dart
    router.dart
    theme/
      app_colors.dart
      app_typography.dart
      app_theme.dart
  core/
    config/
    network/
    storage/
    errors/
    widgets/
    utils/
  features/
    auth/
      data/
      domain/
      presentation/
    dashboard/
      data/
      presentation/
    stages/
      data/
      domain/
      presentation/
    strategies/
      data/
      domain/
      presentation/
    comments/
      data/
      presentation/
    profile/
      data/
      presentation/
  shared/
    models/
    widgets/
```

This is a guide, not a reason to over-engineer. Do not create unnecessary abstraction layers or micro-packages.

- Reuse the existing state-management/router solution if one exists. If none exists, choose a small, consistent solution (for example Riverpod plus `go_router`) and use it consistently.
- Use a single configured HTTP client (for example Dio) with interceptors for base URL, authentication, and normalized errors.
- Keep DTOs separate from presentation models where naming differs (`profession` → class, `subProfessionId` → archetype).
- Keep widgets focused and reusable; avoid giant screen files and deeply nested inline business logic.
- Use immutable models where practical.
- Dispose controllers, focus nodes, video controllers, and streams correctly.
- Handle async state explicitly and avoid `BuildContext` use after `await` without checking `mounted`.
- Avoid adding packages unless they solve an actual requirement. Use packages compatible with the Flutter/Dart SDK in `pubspec.yaml`.
- Do not commit generated build outputs, secrets, local database files, or machine-specific configuration.

## 7. UX behavior and error handling

For each data-backed page, implement:

- initial loading state;
- success state;
- empty state;
- retryable network/server error state;
- authorization-required state where relevant;
- pagination/load-more state where applicable.

For mutations:

- prevent accidental duplicate submissions;
- show progress while requests are in flight;
- handle validation errors from the backend;
- update the visible state from the actual API response;
- do not show success before the server confirms success;
- preserve entered form data when a request fails.

For video URLs:

- validate a non-empty absolute HTTP/HTTPS URL before submit;
- do not assume all URLs are YouTube;
- use safe external launching for generic providers;
- never attempt to download or upload video media through the DrDoctor API.

For thumbnails:

- show a design-consistent placeholder when no thumbnail exists;
- use the documented multipart endpoint only for authenticated plan owners;
- handle upload failure separately from plan creation/publishing;
- resolve relative thumbnail URLs against the API base URL.

## 8. Testing and verification

At minimum:

- `flutter pub get`
- `dart format .`
- `flutter analyze`
- `flutter test`

Add targeted tests for:

- API DTO serialization/deserialization against OpenAPI examples/real JSON;
- backend terminology mapping (`profession` → class, `sub_profession_id` → archetype);
- auth token storage/interceptor behavior (without real credentials);
- repository pagination/filter requests;
- strategy creation request containing the valid empty v1 content document;
- thumbnail multipart field/key and relative URL resolution;
- star/comment mutation state;
- core screen loading, empty, and error states.

Do not claim tests passed unless they were actually run and the command output confirms success. If the environment cannot reach the API, use mocked HTTP responses for automated tests but report that live backend integration was not verified.

## 9. Product boundaries — do not expand scope

Explicitly deferred from this MVP:

- drag-and-drop visual operator placement on a stage map;
- an interactive deployment grid/editor;
- deployment order/facing-direction editing UI;
- operator recommendation editor (promotion, level, skill, mastery);
- combat simulation, pathfinding, enemy movement, damage or skill simulation;
- automated strategy validation/solving;
- hosting video binaries;
- user-created tags;
- event management backend;
- personalized recommendation engine;
- server-side full-text search unless an endpoint is added to the backend.

The plan JSONB model and operator catalog are retained for future functionality. The client may send a valid empty deployment document during video-showcase creation because the existing backend plan contract still expects `content`; verify exact behavior against OpenAPI/backend before implementation.

## 10. Required completion report

At the end of the task, report:

1. Screens/features implemented, grouped by priority.
2. Figma frames/screens inspected and any visual deviations or inaccessible assets.
3. OpenAPI document filename/source used and which endpoints were integrated.
4. Features backed by live API endpoints.
5. Features using static data because no corresponding backend endpoint exists, with the exact missing endpoint/capability listed.
6. Any API/OpenAPI mismatch discovered.
7. Build/analyze/test commands run and their actual outcomes.
8. Known limitations and a short list of next steps.

Do not mark a feature complete merely because its screen renders. It must follow Figma and perform the intended behavior with the correct backend/static data source.
