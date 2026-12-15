# AGENTS.md — DrDoctor Flutter Client

> **Purpose:** This is the implementation contract for the DrDoctor Flutter application. The Flutter code exported from the user's design work and its bundled assets are the visual reference. Treat that export as a design specification to audit and refactor — not as production architecture or code that must be copied verbatim. The OpenAPI contract and backend implementation define application behavior and data. Do not require or depend on Figma MCP.

## 1. Product overview

**DrDoctor** is an Arknights community application for discovering, publishing, and discussing stage strategy showcases. The current MVP is a **video-based strategy showcase**, not a visual deployment editor.

Users should be able to browse stages, discover public strategies, open a strategy's video, read its description and tags, star it, and discuss it through comments. Authenticated users should be able to publish a showcase with a selected stage, title, description, video URL, curated tags, and an optional uploaded thumbnail. Users should also be able to view their own strategies and profile information that the API actually provides.

The old visual drag-and-drop operator-on-stage editor is deferred. Do not implement it in this MVP, even if an exported screen, an old label, or the backend's JSONB plan model suggests it existed in an earlier concept.

### 1.1 Arknights context

Arknights is a tactical tower-defense game. The player is addressed as the **Doctor** and commands units called **Operators**. Stages contain battlefields and enemy routes. Operators have broad combat roles and more specific archetypes, as well as rarity, promotion, levels, and skills.

For this MVP, game terminology is used to organize strategy content. The Flutter client is **not** a battle simulator. Do not implement enemy movement, placement legality, pathfinding, deployment timing, damage calculations, skill simulation, or an interactive battlefield editor.

### 1.2 Mandatory player-facing terminology

| Backend/compiler terminology | Flutter/client terminology |
|---|---|
| `profession` | **Class** |
| `sub_profession_id` / `subProfessionId` | **Archetype** |
| `operator` | **Operator** |
| `stage` | **Stage** |
| `plan` | **Strategy** or **Strategy Showcase** in user-facing text |

Never display “Profession” or “Sub-profession” in the client UI. Do not rename the backend JSON keys. Map wire fields explicitly in the data layer to client-facing properties such as `operatorClass` and `archetypeId`/`archetype`, and test the mapping.

## 2. Sources of truth

These references have different responsibilities; do not let one replace another:

1. **Product scope and current user decisions:** this document and the latest explicit user instructions define what the MVP does. They override stale or superseded ideas found in exported screens.
2. **Visual design:** the exported Flutter files under `lib/features/**/presentation/` and the bundled assets under `assets/` are the primary visual reference. Derive colors, typography, spacing, dimensions, component styling, icons, and screen composition from them.
3. **API contract:** use the checked-in `v1.json` at the Flutter project root as the current OpenAPI snapshot unless the user supplies a newer explicitly identified document. Confirm the paths, methods, query parameters, request bodies, response schemas, authentication, and errors against it.
4. **Backend behavior:** cross-check `../DrDoctorApi/` and `../DrDoctorApi/README.md` when working from the Flutter project directory. Use the actual backend implementation to investigate OpenAPI mismatches or undocumented behavior.
5. **Static fixtures:** use only for a capability that has no backend endpoint. Keep fixtures isolated and identify them as static. Never use fixtures to conceal a failure from an existing endpoint.

**Figma is not a required reference for this task.** Do not call Figma MCP, spend tokens inspecting the Figma file, or block implementation because Figma access is unavailable. The exported Dart code and assets are the reference. Only consult Figma if the user explicitly changes this instruction later.

When a visual detail is absent or ambiguous in the exported code, first inspect sibling screens and shared patterns for a consistent value. Do not invent a new visual language. Record unresolved design gaps in the final report rather than silently pretending they were specified.

## 3. Current exported UI reference inventory

The following files were visible in the repository's `main` branch when this document was prepared. **Re-inspect the current working tree before changing anything**; local changes or later commits may differ.

### 3.1 Exported screens and widgets

```text
lib/
  features/
    auth/presentation/
      login_screen.dart
      register_screen.dart
    dashboard/presentation/
      dashboard_screen.dart
    profile/presentation/
      profile_screen.dart
      my_strategies_screen.dart
      starred_strategies_screen.dart
    randomizer/presentation/
      generated_randomizer_popup.dart
      randomizer_popup.dart
    search/presentation/
      search_screen.dart
    strategy/presentation/
      all_strategies_screen.dart
      choose_stage_screen.dart
      create_strategy_screen.dart
      fork_strategy_screen.dart
      strategy_detail_screen.dart
      strategy_fork_detail.dart
  main.dart
```

Treat every listed file as a potential screen/component reference, not proof that every feature belongs in the current MVP. In particular, `fork_strategy_screen.dart` and `strategy_fork_detail.dart` are lower priority, and any old placement-editor elements in `create_strategy_screen.dart` must not reintroduce the deferred visual editor.

There are two randomizer popup variants. Compare them and identify which one best represents the intended UI before reusing anything. Do not duplicate both into the final app without a reason.

### 3.2 Exported assets

The visible asset tree contains:

```text
assets/
  fonts/
    Inter-Bold.ttf
    Inter-Regular.ttf
    Outfit-Bold.ttf
    Outfit-Regular.ttf
  icons/
    close.svg
    decrease.svg
    dropdown.svg
    fork.svg
    nav_home.svg
    nav_planner.svg
    nav_planner_selected.svg
    nav_profile.svg
    nav_search.svg
    nav_strategies.svg
    new_strategy.svg
    paper_grid.svg
    randomizer.svg
    remove.svg
    selected.svg
    star.svg
    view_stages.svg
```

Re-check the actual asset directory; do not assume this list is exhaustive or unchanged. Preserve supplied icons and fonts. Flutter does not render SVG files through `Image.asset`; choose a compatible SVG solution (for example, `flutter_svg`) if the icons are used, and add only the required dependency. Register font families explicitly in `pubspec.yaml`; an `assets/` declaration alone does not register font families.

### 3.3 Important repository observations to verify

In the public `main` snapshot inspected for this document:

- `main.dart` was still the default Flutter counter starter and did not yet compose the exported feature screens.
- Some exported Dart files appeared to be incomplete widget fragments or malformed generated widget declarations rather than finished, integrated Flutter screens.
- Several screens used a fixed design canvas of approximately `824 × 1834` and extensive absolute positioning.
- `pubspec.yaml` declared the `assets/` directory but did not yet register the supplied font families or add the application architecture/network dependencies.
- `v1.json` existed at the Flutter project root and identified itself as the `DrDoctorApi | v1` OpenAPI document, with a development server URL of `http://localhost:5147`.

These are observations of a repository snapshot, not assumptions about the agent's current checkout. Inspect the real working tree and preserve any newer work.

## 4. Mandatory export audit before implementation

Before large code changes:

1. Inspect the complete Flutter project, `git status`, all exported feature files, `pubspec.yaml`, and the full asset tree. Do not overwrite user changes.
2. Read every exported screen file, not just the first few lines. Identify its intended screen, visual hierarchy, labels, controls, icons, image assets, and apparent interactions.
3. Identify generated-code defects: missing imports or widget classes, malformed constructors, placeholder/empty `Stack`s, unsupported properties, repeated code, unused variables, hard-coded sample text/data, broken asset references, and compile/analyzer errors.
4. Inventory the visual system from the source: every distinct color, font family/weight, text size, spacing value, border, radius, shadow, and icon. Search the complete source rather than taking values from one screen only.
5. Map each exported screen to (a) its intended MVP purpose, (b) reusable visual components, (c) API endpoints/data, and (d) interactions that are functional versus decorative in the export.
6. Identify screens/components that conflict with the current product scope. Preserve their useful visual language but do not implement deferred functionality.
7. Run Flutter analysis early enough to understand whether the export is currently buildable. Report the baseline; do not claim the generated reference already works if it does not.

Create or maintain a concise screen/design/API mapping during the work. The audit is a way to avoid losing design details; it is not a reason to spend the entire task documenting instead of implementing.

## 5. Visual implementation rules

### 5.1 Treat exported code as a design specification, not production code

- Preserve the exported screen's visual hierarchy, composition, proportions, palette, typography, card treatment, borders, radii, icons, and intended states as closely as Flutter allows.
- Refactor generated widgets into readable, reusable Flutter widgets. Do not copy huge nested `Container`/`Stack` trees verbatim just because they came from an export.
- Do not keep a broken widget structure merely to preserve its source shape. The rendered appearance is the target; implementation quality is not.
- Do not blindly redesign, modernize, simplify, or replace the UI with a generic Material 3 template.
- Keep the supplied assets. Do not substitute unrelated stock images, emoji, or generated artwork for existing assets.
- Do not invent new navigation items, sections, cards, colors, or visual patterns. Reuse the exported patterns unless the current MVP scope requires removing an obsolete control.

### 5.2 Extract and centralize the actual design tokens

Create a small shared design system (for example `AppColors`, `AppTypography`, spacing/radius constants, and theme helpers) using values extracted from the complete export. Do not scatter repeated hex literals and text styles throughout production widgets.

Some values already observed in the current export include:

| Token candidate | Observed value |
|---|---|
| Main background | `#F5EDDD` |
| Main text | `#181818` |
| Panel/surface | `#EBE1CE` |
| Green | `#5C7F70` |
| Burgundy | `#802521` |
| Gold | `#BA8530` |
| Accent/border | `#B3643B` |
| Heading font | `Outfit` |
| Body font | `Inter` |

These are initial observations, not a complete token list. Confirm each across all screens and extract the rest. The exported files contain different font sizes and layout values; centralize repeated patterns while preserving meaningful differences between headings, labels, body text, and controls.

### 5.3 Responsive Flutter layout

- Treat exported canvas dimensions such as `824 × 1834` as design-reference coordinates, **not** as device logical-pixel dimensions.
- Do not reproduce a whole mobile screen as a fixed-size canvas with absolute `Positioned` children if it causes clipping or overflow on actual devices.
- Rebuild with responsive constraints, `SafeArea`, scrollable content, `LayoutBuilder`/`MediaQuery` where useful, and reusable layout components.
- Preserve the intended mobile composition first. Make sensible adaptations for smaller/larger phones without changing the design language.
- Avoid arbitrary fixed widths/heights where flexible constraints work. Keep image aspect ratios and intended crops.
- Verify that long titles, descriptions, tags, localized text, and keyboard-open forms do not overflow.

### 5.4 Fonts and SVGs

- Register Outfit Regular/Bold and Inter Regular/Bold explicitly in `pubspec.yaml` using the exact checked-in paths and font weights.
- Apply Outfit and Inter according to the roles found in the exported screens; do not substitute a default font without cause.
- Use the supplied SVG icons. Ensure SVG loading, asset declarations, and paths work on all supported target platforms.
- Do not silently replace a missing asset with a different icon. Use a design-consistent placeholder and report the missing asset.

## 6. MVP scope and implementation priorities

Complete higher-priority user journeys before optional screens. The presence of an exported screen does not automatically promote its feature to MVP scope.

### P0 — Reference audit, app foundation, and visual shell

1. Audit the exported code/assets and the current Flutter project.
2. Read `v1.json` and cross-check the backend README and relevant controllers/DTOs.
3. Create shared design tokens and reusable widgets from the export.
4. Replace the starter `main.dart` with a working app entry point, routing, theme, and navigation shell consistent with the exported screens.
5. Set up the configured API client and typed data/repository foundation before building data-heavy screens.
6. Establish reusable loading, empty, error, retry, and unauthorized states that fit the visual system.

### P1 — Authentication

1. Implement login and registration using the exact Identity request/response contracts in `v1.json`.
2. Store tokens securely using platform secure storage. Never put tokens in plain shared preferences or source code.
3. Implement refresh/logout only according to the documented backend contract.
4. Support anonymous and authenticated navigation states.
5. Do not fabricate a user identity or create demo authentication.

### P2 — Stage discovery

1. Load the paginated stage catalog from the real backend endpoint (currently documented as `GET /api/stages`; verify the exact contract).
2. Implement the exported stage selection/browsing UI represented by `choose_stage_screen.dart` and any stage discovery controls in the dashboard.
3. Support only filters/categories/pagination documented by OpenAPI.
4. Use stage names, codes, categories, and images only when supplied by the API or an approved local data source. Show a matching placeholder when an image is missing.

### P3 — Dashboard and strategy discovery

1. Rebuild the dashboard from `dashboard_screen.dart` as the main visual reference.
2. Connect strategy sections to the public strategy endpoint using real returned data and documented sorting/filtering.
3. Implement the strategy listing represented by `all_strategies_screen.dart`.
4. Implement public strategy detail represented by `strategy_detail_screen.dart`, including stage, author, description, tags, thumbnail, video URL, star state/count, and comments entry point when those fields are actually returned by the API.
5. Implement `search_screen.dart` only with filters/query capabilities confirmed by OpenAPI. The current backend README does not document a free-text title `q` parameter. If OpenAPI confirms none, use bounded client-side filtering over already-loaded items or clearly defer free-text server search; never send an invented query parameter.
6. Open video URLs safely. Embed only providers that can be positively identified and supported by the chosen package/design; otherwise provide a clear external-open action. The API stores a URL, not video binaries.

### P4 — Create and publish a video strategy showcase

This is the main creation journey for the current MVP.

1. Require an authenticated user.
2. Reuse the exported creation screen's visual language, but remove any old operator placement/editor functionality that conflicts with the video-showcase MVP.
3. Select a real stage from the backend catalog.
4. Collect title, description, valid absolute HTTP/HTTPS video URL, curated tags, and an optional thumbnail image.
5. Load curated tags from the documented tags endpoint.
6. Submit the exact create request from OpenAPI. The current plan model may still require a versioned `content` document. If OpenAPI/backend validation confirms the empty document is valid, send the empty v1 structure such as:

   ```json
   {
     "version": 1,
     "placements": [],
     "notes": ""
   }
   ```

   Do not omit a required `content` field, invent a separate showcase endpoint, or create an editor merely to populate it.
7. Follow the backend lifecycle if confirmed: create as private, upload the optional thumbnail using the documented multipart field, then publish using the documented endpoint.
8. If thumbnail upload or publish fails after creation, retain the private draft and present a truthful retry path. Never claim publication succeeded before the publish request succeeds.
9. Preserve form input on failure and display backend validation errors.

### P5 — Stars and comments

1. Implement star/unstar using the documented endpoints and actual server response/state.
2. Load comments with the documented pagination contract.
3. Authenticated users may create comments; edit/delete only when the backend allows it for that user.
4. Prevent duplicate in-flight mutations and update visible counts/lists only after confirmed API success.
5. Prompt anonymous users to sign in before protected interactions.

### P6 — Profile and personal strategies

1. Implement `profile_screen.dart` using only user information available from the Identity/session/API contract.
2. Implement `my_strategies_screen.dart` using the documented current-user strategy endpoint.
3. Implement publish/unpublish/edit/delete actions only when the API explicitly supports them.
4. Inspect OpenAPI for a starred-strategies listing endpoint before implementing `starred_strategies_screen.dart`. The existence of the exported screen is not permission to invent a route. If there is no supported endpoint, defer the data-backed screen or clearly explain the limitation; do not fetch arbitrary public records and pretend they are the user's starred list.
5. Do not invent editable profile fields, avatar upload, follower counts, or account settings endpoints.

### P7 — Optional screens and supporting functionality

- **Randomizer:** the export contains `randomizer_popup.dart` and `generated_randomizer_popup.dart`, and the dashboard may expose a shortcut. Compare both variants and reuse the appropriate visual design. If it only chooses a random stage, implement it locally from stages already loaded; no new backend endpoint is needed. Defer it until the core journeys work.
- **Forking:** `fork_strategy_screen.dart` and `strategy_fork_detail.dart` are visual references for a lower-priority feature. Implement only after P0–P6 and only if the OpenAPI contract supports it. Do not accidentally turn forking into a deployment editor.
- **Events/announcements:** no event endpoint is currently documented. If a dashboard event block is present in the export, use a small isolated static fixture only if needed to preserve the layout; disclose it as static. Do not invent live event data.
- **Recommendations:** no personalized recommendation endpoint is currently documented. Use generic `popular`/`newest` public strategy results if needed. Do not call these personalized recommendations.
- **Operator catalog:** not a core requirement for the video showcase. Do not implement operator browsing or recommendations just because old screens or backend models mention Operators.

## 7. Backend integration rules

### 7.1 API-first implementation

- `v1.json` in the Flutter project root is the checked-in OpenAPI snapshot to inspect first, unless the user provides a newer contract.
- Cross-check relevant endpoint behavior against `../DrDoctorApi/` and `../DrDoctorApi/README.md`.
- Build one configured HTTP client, authentication handling, typed DTOs, repositories/data sources, and normalized error mapping. Keep network calls out of widgets.
- Match JSON property names, nullability, enum values, date formats, pagination, multipart names, and error responses exactly.
- Use explicit serialization mappings where backend field names differ from client terminology.
- Resolve relative media paths such as `/api/plans/{planId}/thumbnail` against the configured API base URL.
- Configure the base URL through a build-time environment value (for example `--dart-define`). Do not assume `localhost` works on a physical device. Document emulator/device/production configuration.
- Do not commit credentials, tokens, or machine-specific API hosts.

### 7.2 No invented API behavior

If an exported UI control has no corresponding backend capability:

1. Confirm the route is absent from `v1.json`.
2. Cross-check the backend implementation/README.
3. Determine whether a safe client-only behavior is possible (for example, random selection from already-loaded stages).
4. Otherwise defer or disable it with a truthful explanation.
5. Record the missing endpoint/capability in the final report.

Never invent a route, request/response field, token format, or authorization rule. Never silently show fixture content when an existing endpoint fails. For an existing endpoint that times out or returns an error, show the designed error/retry state.

### 7.3 Backend routes to verify, not assume

The current backend README has documented the following capabilities. Confirm the exact route and schema in `v1.json` before using any of them:

| Capability | Current documented route/behavior |
|---|---|
| Register/login | `POST /api/auth/register`, `POST /api/auth/login?useCookies=false`; other Identity routes per OpenAPI |
| Stages | `GET /api/stages`, `GET /api/stages/{stageId}` |
| Public strategies | `GET /api/plans/public`, with documented stage/tag/operator filters and sort options |
| My strategies | `GET /api/plans/mine` |
| Strategy detail | `GET /api/plans/{planId}` |
| Create/update | `POST /api/plans`, `PUT /api/plans/{planId}` |
| Publish/unpublish/delete/fork | `PUT /api/plans/{planId}/publish`, `PUT /api/plans/{planId}/unpublish`, `DELETE /api/plans/{planId}`, `POST /api/plans/{planId}/fork` |
| Stars | `PUT /api/plans/{planId}/star`, `DELETE /api/plans/{planId}/star` |
| Comments | `GET/POST /api/plans/{planId}/comments`, `PATCH/DELETE /api/plans/{planId}/comments/{commentId}` |
| Tags | `GET /api/tags`, `GET /api/tags/{slug}` |
| Thumbnail | `PUT/GET/DELETE /api/plans/{planId}/thumbnail`; README documents multipart field `file` and a 5 MiB maximum |
| Operators | `GET /api/operators`, `GET /api/operators/{operatorId}`; optional for this MVP |

### 7.4 Authentication and transport

- Use the exact ASP.NET Core Identity contracts in OpenAPI.
- The backend README describes bearer tokens as protected/opaque tokens, not JWTs. Treat them as opaque strings unless the current contract explicitly changes this.
- Store tokens using `flutter_secure_storage` or an equivalent platform secure-storage package.
- Attach `Authorization: Bearer <token>` only when applicable.
- Implement refresh only if documented. If supported, prevent concurrent refresh races and retry the original request at most once.
- Clear credentials on logout and handle `401` consistently.
- Never log passwords, tokens, authorization headers, or sensitive user input.
- Do not disable production TLS validation. Any local HTTP exception must be development-only.

## 8. Architecture and code quality

Inspect the actual project before choosing architecture. Preserve useful working code and current package conventions. The exported files are presentation references; do not make the generated folder structure a reason to preserve poor code.

If no architecture exists, use a modest feature-first structure, for example:

```text
lib/
  main.dart
  app/
    app.dart
    router.dart
    theme/
  core/
    config/
    network/
    storage/
    errors/
    widgets/
  features/
    auth/
      data/
      domain/
      presentation/
    dashboard/
    stages/
    strategies/
    comments/
    profile/
  shared/
    models/
    widgets/
```

This is a guide, not a requirement to create unnecessary layers. Reuse an existing state-management/router solution. If none exists, choose a small consistent option (for example Riverpod plus `go_router`) and use it throughout. A single configured HTTP client (for example Dio) is preferable to ad-hoc requests. Add dependencies only when needed and compatible with the project's Dart/Flutter SDK.

Keep DTOs separate from presentation models where naming differs. Use immutable models where practical. Keep screen widgets focused and move repeated visual components into reusable widgets. Dispose controllers, focus nodes, video controllers, and streams. Avoid `BuildContext` use after `await` without checking `mounted`. Do not swallow exceptions or leave buttons inert while presenting them as functional.

## 9. UX, state, and error handling

Every data-backed page must account for:

- initial loading;
- success;
- empty results;
- retryable network/server errors;
- unauthorized/forbidden states where relevant;
- pagination/load-more where supported.

For mutations, disable duplicate submissions, show progress, preserve form input after failure, surface backend validation, and update state only after server confirmation.

For video URLs, validate a non-empty absolute HTTP/HTTPS URL. Do not assume every provider is YouTube. Use safe external launching when embedding is unavailable or unsuitable. Never download video binaries through the DrDoctor API.

For thumbnails, resolve relative URLs correctly, use a design-consistent placeholder when absent, enforce the documented file constraints, and handle upload failure separately from strategy creation/publication.

## 10. Testing and verification

Run and report the actual results of:

```bash
flutter pub get
dart format .
flutter analyze
flutter test
```

Add focused tests for:

- API DTO parsing/serialization against `v1.json` and realistic responses;
- backend `profession` → client Class and `subProfessionId` → Archetype mappings;
- auth storage/interceptor behavior without real credentials;
- pagination and documented filter requests;
- creation request including the empty v1 plan document if confirmed valid;
- thumbnail multipart field and relative URL resolution;
- star/comment mutation state;
- critical screens' loading, empty, error, and form validation states.

Do not claim a command passed unless it was executed and its output confirms success. If the backend cannot be reached, use mocked responses for automated tests and state that live integration was not verified.

## 11. Explicitly deferred from this MVP

- Drag-and-drop operator placement on a stage map.
- Interactive deployment grid/editor.
- Placement order or facing-direction editing.
- Operator promotion/level/skill recommendation editor.
- Battle simulation, pathfinding, enemy movement, damage, or skill timing.
- Automated strategy validation/solving.
- Video file hosting.
- User-created tags.
- Event-management backend.
- Personalized recommendation engine.
- Server-side full-text search unless an endpoint exists or is added.
- Operator catalog UI unless the core showcase flow is complete and the user explicitly prioritizes it.

The backend may retain the plan JSONB model for future use. The client may send a valid empty v1 deployment document when the API requires `content`, but only after confirming its exact schema and acceptance in OpenAPI/backend validation.

## 12. Required completion report

At the end of the task, report:

1. Exported screens/assets audited and reused, including any duplicate or incomplete generated files.
2. Screens/features implemented, grouped by priority.
3. Design tokens extracted and any responsive-layout adaptations made from the export.
4. The exact OpenAPI file/source used and endpoints integrated.
5. Which features use live API data and which use static/client-only data, with reasons.
6. API/OpenAPI/backend discrepancies and missing endpoint capabilities.
7. Build/analyze/test commands run and their actual outcomes.
8. Known limitations and the next practical steps.

Do not mention Figma frame inspection as a completion criterion. Do not claim a feature is complete merely because a screen renders: the screen must preserve the exported visual intent and perform its intended behavior with the correct data source.
