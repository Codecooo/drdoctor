# Coding Agent Task — Refactor the DrDoctor Flutter Export into the MVP Client

You are implementing the Flutter client for **DrDoctor** in the existing `drdoctor/` Flutter project inside the `Codecooo/drdoctor` repository.

Read `AGENTS.md` in the Flutter project root before changing code. It is the implementation contract for product scope, exported-code design reference, API integration, architecture, testing, and the final report.

## 1. Important change of plan

The previous approach treated Figma and Figma MCP as the required design source. **That approach is replaced. Do not use Figma MCP and do not make Figma access a prerequisite.**

The user has exported the screens from the design into Flutter/Dart files and committed those files and assets to the repository. Use the exported Dart code and bundled assets as the **visual design reference**. The export tells you what the UI should look like; it does not dictate how the production application must be structured or how it must work.

Your job is to:

1. inspect the exported screens and assets;
2. extract and preserve the actual design language;
3. identify and repair incomplete or malformed generated code;
4. refactor the design into maintainable, responsive Flutter widgets;
5. connect the real backend using the current OpenAPI contract;
6. complete the current video-based strategy showcase MVP without reintroducing deferred visual-planner functionality.

Do not blindly copy the generated widget trees. Do not redesign the screens into a generic template. **Preserve the exported appearance while replacing the generated implementation with sound application code.**

## 2. Current product goal

DrDoctor is an Arknights community app for discovering, publishing, and discussing stage strategy showcases. The current MVP is a **video-based strategy showcase**.

The core user journey is:

- register or log in;
- browse Arknights stages;
- discover public strategies and open their details;
- open/watch a strategy video from its URL;
- read its title, description, stage, tags, creator, and engagement information;
- star/unstar a public strategy;
- read and post comments;
- publish a showcase with a selected stage, title, description, HTTP/HTTPS video URL, curated tags, and optional thumbnail;
- view one's profile and own strategies where supported by the API.

**Do not build the old visual deployment editor.** No drag-and-drop operator placements, battlefield grid editing, deployment order/facing editor, battle simulator, pathfinding, skill timing, or damage simulation. The backend may retain a JSONB plan document for future use; the frontend should send a valid empty v1 content document only if the current API contract requires it and backend validation accepts it.

## 3. Mandatory references to inspect

### 3.1 Flutter export — visual reference

Inspect the full current working tree, especially these files:

```text
lib/features/auth/presentation/login_screen.dart
lib/features/auth/presentation/register_screen.dart
lib/features/dashboard/presentation/dashboard_screen.dart
lib/features/profile/presentation/profile_screen.dart
lib/features/profile/presentation/my_strategies_screen.dart
lib/features/profile/presentation/starred_strategies_screen.dart
lib/features/randomizer/presentation/randomizer_popup.dart
lib/features/randomizer/presentation/generated_randomizer_popup.dart
lib/features/search/presentation/search_screen.dart
lib/features/strategy/presentation/all_strategies_screen.dart
lib/features/strategy/presentation/choose_stage_screen.dart
lib/features/strategy/presentation/create_strategy_screen.dart
lib/features/strategy/presentation/fork_strategy_screen.dart
lib/features/strategy/presentation/strategy_detail_screen.dart
lib/features/strategy/presentation/strategy_fork_detail.dart
lib/main.dart
```

Inspect all of each relevant file. The file names and existence are only a guide: current local code may differ from the repository snapshot, and not every exported screen necessarily belongs in the MVP.

### 3.2 Exported assets

Inspect `assets/` completely. The current public snapshot includes Outfit and Inter font files under `assets/fonts/` and SVG icon files under `assets/icons/`. Reuse the assets rather than redrawing or replacing them. Verify exact paths. Register custom fonts in `pubspec.yaml`; use an SVG-capable solution such as `flutter_svg` only if required by the implementation.

### 3.3 OpenAPI and backend

- Start with `v1.json` at the Flutter project root. The checked-in snapshot identifies itself as `DrDoctorApi | v1` and currently declares `http://localhost:5147` as its development server.
- If the user supplies a newer OpenAPI file in the working context, use that and report which file was selected.
- Cross-check contracts and behavior against `../DrDoctorApi/` and `../DrDoctorApi/README.md`.
- Do not invent endpoints or fields. If a route appears in OpenAPI but is not implemented, report the mismatch. If a backend route is not documented, cross-check implementation before deciding whether it can be used.

## 4. First task: audit the export before rewriting it

Before substantial implementation:

1. Run `git status` and inspect the actual Flutter project so you do not overwrite user changes.
2. Read all exported screens and list their intended visual components, interactions, labels, assets, and screen relationships.
3. Inspect `pubspec.yaml`, current dependencies, `main.dart`, tests, and the full asset tree.
4. Identify generated-code issues. In the public repository snapshot, some files looked like widget fragments or incomplete declarations, and the dashboard/auth files were not obviously ready to compile as an integrated app. Treat this as a warning to inspect, not as a claim about the current local checkout.
5. Search the source for repeated color literals, font families/weights, text sizes, spacing, dimensions, borders, radii, shadows, and asset paths. Build a concise design-token inventory.
6. Build a screen-to-feature-to-endpoint matrix. Mark each exported screen as core MVP, optional, or deferred.
7. Run `flutter analyze` early and record the baseline issues before making changes.

Do not spend the whole task writing an audit. Use the audit to preserve the design and then proceed with implementation.

## 5. Visual design implementation

### Core rule

The generated Dart screens are a visual specification, not production architecture. Preserve their visual appearance and refactor their internals.

- Match the exported palette, typography, proportions, screen hierarchy, card styles, borders, radii, iconography, and intended layout.
- Do not copy a huge nested `Container`/`Stack` tree just because it was generated from the design.
- Do not replace the interface with a generic Material 3 template or an unrelated redesign.
- Use the checked-in font and SVG assets.
- Create reusable design tokens/widgets instead of scattering repeated literals.

Some values already observed in the export are:

| Element | Observed value |
|---|---|
| Background | `#F5EDDD` |
| Main text | `#181818` |
| Panel/surface | `#EBE1CE` |
| Green | `#5C7F70` |
| Burgundy | `#802521` |
| Gold | `#BA8530` |
| Accent/border | `#B3643B` |
| Heading family | `Outfit` |
| Body family | `Inter` |

Verify the entire source and extract all additional tokens. Treat these as observed starting values, not the complete design system.

Some exported screens use a fixed `824 × 1834` canvas and absolute positioning. These are reference coordinates, **not target Flutter logical-pixel dimensions**. Rebuild the screens with responsive constraints, safe areas, scrollable content, and reusable layout widgets. Do not preserve fixed canvas dimensions when they cause overflow on real phones. The intended mobile composition should remain recognizable.

For each core screen, check long text, empty/loading/error states, keyboard-open forms, and smaller phone widths. Use design-consistent states rather than inventing new styling.

## 6. Implementation order

Keep the app runnable at each priority. Do not start optional screens while core flows remain broken.

### Priority 0 — app foundation and design fidelity

- Create the screen/design/API matrix from the exported files.
- Refactor the current entry point and connect the relevant exported screens through proper routing/navigation.
- Extract theme tokens, register Outfit/Inter fonts, configure SVG assets, and build reusable screen sections/cards/buttons/fields/navigation components.
- Establish a maintainable feature-first architecture without unnecessary abstraction.
- Configure the API base URL, shared HTTP client, typed DTOs, repositories, auth handling, and normalized errors.
- Implement consistent loading, empty, retry, and unauthorized states.

**Acceptance:** app starts, core navigation works, the visual shell follows the export, and at least one real API request can be made using an environment-configured base URL.

### Priority 1 — authentication

- Implement the login and registration screens using the exported UI as reference.
- Use exact request/response contracts from `v1.json`.
- Persist tokens in secure storage.
- Treat backend bearer tokens as opaque unless the current contract explicitly specifies otherwise. The backend README describes them as protected/opaque tokens, not JWTs.
- Implement only the documented refresh/logout behavior.
- Support authenticated and anonymous navigation states.

**Acceptance:** real backend login/registration works where the API is reachable; sessions survive app restart securely; logout clears credentials. Do not use fabricated demo auth.

### Priority 2 — stage discovery

- Implement stage listing/selection using the real stage endpoint and its documented pagination/filters.
- Rebuild the UI represented by `choose_stage_screen.dart` and relevant dashboard stage shortcuts.
- Use real stage records and only the stage image fields/assets actually supplied.
- Display a matching placeholder for missing stage art.

**Acceptance:** stage browsing uses backend records and a selected stage can be carried into the strategy creation form.

### Priority 3 — dashboard, strategies, and search

- Rebuild the dashboard from `dashboard_screen.dart` and preserve its actual hierarchy and visual treatment.
- Load public strategy data from the documented endpoint.
- Implement the strategy list using `all_strategies_screen.dart` as the design reference.
- Implement strategy detail using `strategy_detail_screen.dart` as the reference.
- Display real title, stage, author, description, video URL, thumbnail, tags, star count/state, and comment count when the API returns them.
- Implement search only with query parameters supported by the OpenAPI document. The backend README currently does not document a free-text title query parameter. If none exists, do not send `q`; use bounded local filtering only over already-loaded data or defer that part of search and report the limitation.
- Open supported video URLs safely. Embed only providers that are identified and supported; otherwise offer external opening.

**Acceptance:** dashboard, lists, and detail views render backend data. A failed live endpoint must show an error/retry state and must not silently switch to fixtures.

### Priority 4 — create and publish a showcase

- Reuse the visual structure of `create_strategy_screen.dart` where relevant, but remove the old placement editor or other controls that contradict the current MVP.
- Require authentication.
- Select a stage from the live stage catalog.
- Collect title, description, valid absolute HTTP/HTTPS video URL, curated tags, and an optional thumbnail.
- Load tags from the real tags endpoint.
- Use the exact create payload from OpenAPI. If `content` is required and the backend accepts an empty v1 document, send the validated empty document with `version: 1` and `placements: []` (plus any required optional fields). Do not invent a new showcase endpoint or payload.
- If the backend lifecycle is create-private → upload thumbnail → publish, implement that exact sequence.
- If upload or publish fails after creation, preserve the private draft and allow a retry. Report partial success truthfully.

**Acceptance:** an authenticated user can create and publish a video showcase with real stage/tags and optional thumbnail, with correct server-confirmed status.

### Priority 5 — stars and comments

- Implement star/unstar using documented endpoints.
- Implement paginated comments and create/edit/delete according to actual authorization rules.
- Require sign-in for protected mutations.
- Prevent duplicate requests and update counts/lists only after server confirmation.

**Acceptance:** changes persist through the backend and remain correct after refresh.

### Priority 6 — profile and personal strategies

- Rebuild `profile_screen.dart` using only identity data the backend provides.
- Load the user's plans using the documented endpoint.
- Implement only supported owner actions such as edit metadata, publish/unpublish, or delete.
- Inspect OpenAPI for a starred-strategy list endpoint before wiring `starred_strategies_screen.dart`. Do not invent one. If absent, defer that list or mark its limitation clearly.

**Acceptance:** the current user can view their own strategies and perform only backend-supported actions.

### Priority 7 — optional features

- **Randomizer:** compare the two exported popup variants. If the intended behavior is simply a random stage, select locally from already-loaded stage data. No new API endpoint is required. Implement only after P0–P6.
- **Forking:** use the exported fork screens only if P0–P6 are complete and the OpenAPI contract supports the flow. Do not let it expand into a placement editor.
- **Events:** no event endpoint is currently documented. Use an isolated static fixture only if needed to retain a visible dashboard section; disclose it as static.
- **Recommendations:** use generic popular/newest results, not claims of personalized recommendations.
- **Operator catalog:** not core to this MVP; defer unless explicitly prioritized later.

## 7. API and data rules

- Use `v1.json` as the current checked-in API contract, then cross-check `../DrDoctorApi/` and its README.
- Current README route inventory includes auth, stages, public plans, own plans, plan details/create/update/publish/unpublish/delete/fork, stars, comments, tags, and thumbnails. Verify every exact path/method/schema in OpenAPI before use.
- Build one configured HTTP client and keep requests out of widgets.
- Use typed request/response models and explicit serialization.
- Map backend `profession` to client **Class** and `subProfessionId`/`sub_profession_id` to **Archetype** without changing wire keys.
- Resolve relative thumbnail URLs against the configured API base URL.
- Use `--dart-define` or an equivalent environment configuration for API hosts; `localhost` in the OpenAPI file is development-only and is not a universal device address.
- Do not log credentials or tokens, disable production TLS, invent a route, or treat a network failure as an empty result.
- Static fixtures are permitted only where no endpoint exists. Isolate them from API data and disclose them in code/final report.

## 8. Architecture and implementation quality

Inspect and reuse existing working choices. If this remains a fresh starter, use a modest feature-first architecture. Reuse an existing router/state solution if one exists; otherwise select one consistent approach (for example, `go_router` plus Riverpod). Use one HTTP client (for example, Dio) with central configuration and interceptors. Add dependencies only when needed and compatible with the project's SDK.

Keep the exported screens' appearance while extracting common widgets. Avoid monolithic widget files, duplicated API calls, or a new abstraction layer for every small component. Handle asynchronous state explicitly, preserve forms on failed requests, dispose controllers, and check `mounted` after asynchronous work before using a `BuildContext`.

## 9. Verification

Run and report actual results for:

```bash
flutter pub get
dart format .
flutter analyze
flutter test
```

Add tests for API serialization, Class/Archetype mapping, auth storage/interceptors, stage and strategy repositories, the empty v1 content payload if accepted, thumbnail multipart upload/URL resolution, and star/comment state. Test critical screens' loading, empty, error, and validation states. Use mocked HTTP responses if the live API is unavailable and clearly state that live integration was not exercised.

Do not claim a test, build, or live API smoke test passed unless it was actually run and the output confirms it.

## 10. Final report

Provide:

1. Which exported files/assets were audited and which were reused/refactored/deferred.
2. Implemented screens/features by priority.
3. Extracted design tokens and any responsive adaptations from the export.
4. Exact OpenAPI file/source and endpoints integrated.
5. Live API versus static/client-only features, with reasons.
6. Export defects or OpenAPI/backend mismatches discovered.
7. Actual commands run and outcomes.
8. Remaining limitations and recommended next steps.

Do not report Figma/MCP inspection. The design reference for this task is the committed Flutter export and its assets.
