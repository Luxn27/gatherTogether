# GatherTogether Agent Notes

## Project approach

- Follow the step order in `ROADMAP.md`; work only on the current requested step.
- Keep changes surgical and preserve the existing Flutter/Dart patterns.
- Do not add hard-coded city data. The app is intended to work wherever its
  configured transport data provider has coverage.
- Keep code identifiers, comments, logs, and user-facing UI text in English.
  Add or update UI copy in `lib/strings.dart`.
- Use null-safe Dart and the existing dependencies. Avoid code generation and
  unnecessary abstractions.
- Add focused tests for new pure logic and behavior. Run `flutter analyze` and
  relevant tests after code changes.

## Stack and existing decisions

- Flutter and Dart, Riverpod, `flutter_map` with OpenStreetMap tiles,
  `geolocator`, Supabase, and `dio`.
- The app is named GatherTogether. Its logo is
  `assets/images/gathertogether_logo.png`.
- Address search currently uses the public Nominatim service. Searches are
  user-triggered, rate-limited, cached in memory, and accompanied by a privacy
  notice. Keep public OSM services at low volume and preserve attribution.
- Supabase configuration uses `SUPABASE_URL` and
  `SUPABASE_PUBLISHABLE_KEY` through `--dart-define`. Never put a
  `service_role` key or another secret in the client or repository.
- Supabase anonymous sign-in must be enabled. Apply the migration in
  `supabase/migrations/20261126220000_groups_meetings.sql`; it defines the
  groups/meetings schema, RLS, invitation RPCs, participant Realtime, and
  24-hour participant cleanup.

## Current implementation state

- Steps 1 and 2 are implemented: app setup/configuration and global OSM map,
  device location, map-based location selection, and address search.
- Step 3 is implemented in code: groups and meetings, invite links/QR codes,
  meeting join flow, starting-point selection, and a Realtime participant
  list. The participant locations are not yet displayed on a live map.
- Supabase migration execution and live backend behavior have not been verified
  against a configured project. Do not claim that backend setup or live
  Realtime has been tested until it has.
- Routing, candidate selection, scoring, results, history, photo upload, and
  demo mode are not implemented yet.

## Routing handoff

- The user selected **TRIAS-only**; do not silently add Transitous or another
  fallback provider.
- As of 2026-11-27, the user has requested VAO Start access and is waiting for
  a response. Do not guess its endpoint, authentication, request format, usage
  limits, or whether the granted service exposes the required TRIAS/OJP route
  operations.
- Resume routing work when the user provides the access response or current
  non-secret technical details. Verify the granted interface and its terms
  first, then implement the route client and a test using points in two
  different cities. Never ask the user to paste an API secret into chat or
  commit one.
- If VAO Start access does not provide the required TRIAS operations, explain
  the mismatch and ask before changing providers.

## Local setup and verification

See `README.md` for Supabase setup and the `flutter run --dart-define=...`
command. Standard checks are:

```powershell
flutter pub get
flutter analyze
flutter test
```

The last recorded validation (2026-11-27) passed `flutter analyze`,
`flutter test`, and `flutter build web`. These checks did not include a live
Supabase or transit-provider integration test.