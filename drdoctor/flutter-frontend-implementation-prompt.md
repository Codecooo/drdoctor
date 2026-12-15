# Coding Agent Task — Implement the DrDoctor Flutter MVP from Figma

You are implementing the Flutter client for **DrDoctor** in the existing `drdoctor/` Flutter project inside the `Codecooo/drdoctor` repository.

Read and follow `drdoctor/AGENTS.md` before changing code. It contains the complete product scope, terminology mapping, architecture guidance, backend rules, testing expectations, and required final report.

## 1. Goal

Implement the DrDoctor Flutter MVP by following the user's supplied **Figma design as exactly as possible** and integrating the app with the existing ASP.NET Core backend from the beginning.

The current MVP is a **video-based Arknights stage strategy showcase**. Users discover stages and public strategy showcases, open/watch their videos, read descriptions, browse tags, star and comment on public strategies, and publish their own strategy using a video URL, title, description, selected stage, curated tags, and an uploaded thumbnail.

**Do not implement the visual drag-and-drop operator-on-stage editor.** It is explicitly deferred. Do not spend time building a battlefield editor, placement grid, deployment order/facing editor, simulator, or operator recommendation editor.

## 2. Mandatory references to inspect first

### Figma

Locate and inspect the exact Figma file/link provided by the user in the task context or connected Figma workspace. Inspect all frames relevant to the dashboard, navigation, authentication, stages, strategy discovery, strategy details, publishing, comments, and profile. Inspect components, variants, typography, color tokens, spacing, iconography, images, fonts, and mobile constraints.

Treat Figma as the visual source of truth. Use the supplied assets. Do not substitute a generic template, invent a visual style, or “improve” the UI. If Figma is inaccessible, state exactly what access/link/export is missing; do not pretend to have followed it.

### OpenAPI

Locate and read the OpenAPI document supplied by the user (for example `openapi.json`, `openapi.yaml`, or the named attachment). Use it as the source of truth for endpoint paths, HTTP methods, authentication, parameters, request bodies, response fields, pagination, and error responses.

Cross-check it against the backend project at `../DrDoctorApi/` (when your working directory is `drdoctor/`) and its README. The backend's development OpenAPI route is currently shown in `DrDoctorApi/DrDoctorApi.http` as `/openapi/v1.json`.

If the user's OpenAPI document is not accessible, do not claim to have used it. Try the backend OpenAPI route if the API can be started; otherwise use the checked-in backend endpoint implementations/README as secondary evidence and identify that limitation in your completion report. Do not invent routes or response schemas.

### Existing Flutter project

The current repository appears to contain a fresh Flutter starter app under `drdoctor/` (`pubspec.yaml`, `lib/main.dart`, etc.). Inspect it and preserve any work that may have been added since the initial repository snapshot. Do not assume it is still the untouched counter app.

## 3. Arknights domain knowledge and client terminology

Arknights is a tactical tower-defense game. The player is the Doctor and commands Operators to defend stages. Stages contain a battlefield/map and enemy routes. Operators have combat classes (broad professions such as Guard, Defender, Sniper, Caster, Medic, Supporter, Specialist, and Vanguard) and more specific archetypes (sub-professions). Operators also have rarity, promotion phases, levels, and skills.

The MVP only uses this domain information to categorize and display stage strategy showcases. The app does not simulate a battle.

**Critical naming rule in Flutter:** always call backend `profession` **class**, and backend `sub_profession_id` / `subProfessionId` **archetype**. These are not optional wording preferences. Keep the original backend JSON field names in serialization; map them to UI/client properties and labels in the Dart data layer. Never show “Profession” or “Sub-profession” to app users.

## 4. Feature priorities — work from top to bottom

Do not jump to low-priority features while a higher-priority user journey is broken. Keep the app runnable at each stage.

### Priority 0 — Discovery, app foundation, exact visual system

1. Read `AGENTS.md`, Figma, OpenAPI, backend README, and relevant endpoint/controller code.
2. Create a screen/design/API matrix. Record which Figma screen uses which endpoint and whether any content must be static.
3. Implement the Figma-aligned app theme, assets, reusable components, route structure, and navigation shell.
4. Set up API base URL configuration and the shared HTTP client, typed DTOs, repository layer, auth-aware requests, and normalized error handling now—not after screens are completed.
5. Implement loading, empty, error/retry, and disabled states to match Figma.

**Acceptance:** app shell visually matches Figma and can make a test API request using environment-configured base URL.

### Priority 1 — Authentication

1. Implement registration and login using the exact Identity contracts in OpenAPI.
2. Persist tokens securely. Treat tokens as opaque unless OpenAPI explicitly specifies otherwise; the backend README currently describes ASP.NET Identity protected bearer tokens, not JWTs.
3. Implement the documented refresh/logout/session behavior; do not invent endpoints.
4. Add authenticated/anonymous routing behavior.

**Acceptance:** user can register/log in, retain a session securely, access protected routes, and log out. If the auth endpoint is unavailable or its contract is unclear, report the blocker rather than fabricate a response.

### Priority 2 — Stages

1. Fetch the paginated stage catalog from the documented `/api/stages` endpoint.
2. Implement the Figma stage list, filters/categories supported by OpenAPI, and stage details.
3. Support loading/empty/error/pagination states.
4. Reuse stage metadata/images only when supplied by backend/compiler assets or Figma. Use proper placeholders for missing images.

**Acceptance:** stage browse/detail displays real backend records and a selected stage can be passed to the strategy submission form.

### Priority 3 — Public strategies and dashboard

1. Fetch public strategy data from the documented `/api/plans/public` endpoint.
2. Implement dashboard blocks in the order and visual treatment shown in Figma. Use backend-backed data for trending/latest strategy sections. Use documented `popular` and `newest` sorting where available.
3. Implement public strategy list cards with actual title, stage, author, thumbnail, tags, star count, and comment count fields when returned by the API.
4. Implement strategy detail using the documented `/api/plans/{planId}` endpoint.
5. Display the video URL through a safe supported embed or external-open action. The backend stores URLs; it does not host video files.
6. Implement tag/stage filters that are actually supported by the API.

**Acceptance:** dashboard/discovery and detail screens show actual API data. A network failure to an existing endpoint must produce an error state, not fake fallback data.

### Priority 4 — Create and publish a video strategy showcase

This is the key user-generated-content flow for the MVP.

1. Require an authenticated session.
2. Select a stage from the live stage catalog.
3. Enter title, description, video URL, and curated tags loaded from `GET /api/tags` (confirm exact contract).
4. Allow thumbnail selection from the device and upload using the documented multipart endpoint. Current backend README documents `PUT /api/plans/{planId}/thumbnail` and multipart field `file`; confirm with OpenAPI.
5. Submit the create request using the exact OpenAPI schema. The current backend plan model still requires `content`. If confirmed by OpenAPI/backend validation, send an empty v1 deployment document:

   ```json
   {
     "version": 1,
     "placements": [],
     "notes": ""
   }
   ```

   Do not create an editor to populate this content. Do not omit required content or add undocumented request properties.
6. Follow the backend lifecycle: create as private, upload thumbnail if selected, then call publish. Use the exact endpoint and response in OpenAPI.
7. Preserve a created private draft if thumbnail upload or publishing fails; show a truthful partial-success message and allow retry. Never imply publication succeeded unless the publish request succeeded.
8. Validate video URL as an absolute HTTP/HTTPS URL and show server validation errors in the form.

**Acceptance:** a logged-in user can create and publish a video strategy with a real selected stage, tags, and optional uploaded thumbnail, with accurate success/error handling.

### Priority 5 — Stars and comments

1. Implement star/unstar using the documented endpoints. Respect `isStarred` and `starCount` from the API.
2. Implement paginated comment listing, comment creation, and comment edit/delete where allowed by the backend contract.
3. Prompt anonymous users to log in before mutations.
4. Prevent duplicate in-flight actions and update counts/lists from successful responses.

**Acceptance:** stars and comments persist on the backend and are correctly displayed after refresh.

### Priority 6 — Profile and personal strategy management

1. Show the current user's own strategies using the documented `/api/plans/mine` endpoint.
2. Display public/private status and implement available owner actions (edit metadata, publish/unpublish, delete) only when supported by OpenAPI.
3. Use only identity/profile information supplied by the API. Do not fabricate editable profile fields, avatars, followers, or settings endpoints.

**Acceptance:** authenticated user can see and manage their own strategies using supported API operations.

### Priority 7 — Lower-priority dashboard extras and optional catalog

- Events/news: no corresponding backend endpoint is currently documented. If the Figma dashboard includes this block, use a small isolated static fixture and disclose that it is static.
- Personalized recommendations: no personalized recommendation endpoint is currently documented. Use public popular/newest strategy results as generic recommendations; do not claim they are personalized.
- Free-text strategy search: current backend README documents filters for stage, tag, and operator ID but not text search. Verify OpenAPI. If no text query exists, do not send a made-up `q`; provide client-side filtering only over already-loaded results and report the missing server-side search capability.
- Randomizer: defer unless essential in Figma. If a simple stage randomizer is explicitly required, select from the stages already fetched locally and identify it as client-side logic.
- Operator catalog: lower priority for this MVP. Do not create an operator picker or deployment UI. If a Figma screen genuinely requires operator info, use the existing read endpoints if available and always label `profession` as Class and `subProfessionId` as Archetype.

## 5. Backend integration map to verify

The backend README currently documents the following routes. Confirm exact schemas and paths in the OpenAPI document before coding:

| Feature | Expected API route |
|---|---|
| Identity registration/login | `/api/auth/register`, `/api/auth/login?useCookies=false` |
| Stage list/detail | `GET /api/stages`, `GET /api/stages/{stageId}` |
| Public strategy list | `GET /api/plans/public` |
| My strategies | `GET /api/plans/mine` |
| Strategy detail | `GET /api/plans/{planId}` |
| Create/update strategy | `POST /api/plans`, `PUT /api/plans/{planId}` |
| Publish/unpublish | `PUT /api/plans/{planId}/publish`, `PUT /api/plans/{planId}/unpublish` |
| Fork/delete | `POST /api/plans/{planId}/fork`, `DELETE /api/plans/{planId}` |
| Curated tags | `GET /api/tags`, `GET /api/tags/{slug}` |
| Star/unstar | `PUT /api/plans/{planId}/star`, `DELETE /api/plans/{planId}/star` |
| Comments | `GET/POST /api/plans/{planId}/comments`, `PATCH/DELETE /api/plans/{planId}/comments/{commentId}` |
| Thumbnail upload/read/delete | `PUT/GET/DELETE /api/plans/{planId}/thumbnail` |
| Optional operator catalog | `GET /api/operators`, `GET /api/operators/{operatorId}` |

Use no other route unless it appears in the supplied OpenAPI document and is implemented by the backend. If a route is present in OpenAPI but fails against the backend, report the mismatch.

## 6. Data-source policy: live API vs static fixture

Create one clear source-of-truth mapping for the app:

- Use the backend for stages, public strategies, strategy details, current user's strategies, tags, comments, stars, authentication, and thumbnail upload/read whenever the corresponding endpoint exists.
- Use static data only for features for which no endpoint exists (likely event/announcement cards and optionally locally derived random-stage behavior).
- Keep static data in a dedicated fixture/repository, not hardcoded inside widgets.
- Mark static data clearly in code and final report. If Figma includes a static-only section, do not imply that its content is dynamic/live.
- Do not fall back to fixtures simply because a network request times out, returns 401/403/404/500, or the API is not running. Show a proper loading/error/empty state.
- If OpenAPI does not document an endpoint, cross-check backend implementation/README. If absent there too, classify the feature as unsupported and report it.

## 7. Implementation constraints

- Use the Figma layout exactly; avoid unrelated redesign.
- Keep code feature-first and maintainable without over-engineering.
- Use a single configured API client. Prefer typed DTOs and repositories; no raw API calls inside widgets.
- Resolve relative thumbnail URLs correctly using the configured API base URL.
- Store credentials with secure storage. Never commit secrets or a real API token.
- Do not assume backend `profession` or `sub_profession_id` naming is acceptable for the client UI; map it to Class/Archetype.
- Use pagination and query parameters as documented.
- Do not include full plan JSONB in list-card view models unless the API actually returns it and the UI needs it.
- Use proper video URL parsing; open unsupported providers externally.
- Use a clear disabled/loading state during mutations.
- Do not silently swallow exceptions or show success before the backend confirms it.
- Keep the project building after each priority tier.

## 8. Verification

Run and report actual results for:

```bash
flutter pub get
dart format .
flutter analyze
flutter test
```

Add tests for API parsing, auth/session handling, class/archetype terminology mapping, stage and strategy repositories, empty-v1 plan creation payload, thumbnail multipart upload, and star/comment state. If a live backend is unavailable, test with mocked HTTP responses and clearly state live integration was not exercised.

Do not claim complete integration just because the app compiles. Verify at least the core live flows where credentials/backend are available.

## 9. Final report required

At completion, provide:

1. Implemented screens and features by priority tier.
2. Figma frames inspected and any deviations or missing assets.
3. Exact OpenAPI filename/source used.
4. Endpoint-to-screen mapping and which endpoints were actually integrated.
5. Every static-data feature, why it is static, and the backend endpoint/capability that is missing.
6. Any OpenAPI/backend discrepancy.
7. Commands run and actual outcomes (`pub get`, format, analyze, tests, build, and live API smoke tests if performed).
8. Remaining blockers and deferred work.

Do not mark a feature complete if it only has a static-looking screen, has an unimplemented button, or is not wired to the relevant backend endpoint.
