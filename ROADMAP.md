# GatherTogether Roadmap

Work through one step at a time. Status reflects the repository state on
2026-11-27.

## 1. Project setup and Supabase

**Complete.** Flutter/Dart setup, Riverpod, Supabase initialization via
`--dart-define`, project folders, and the GatherTogether app identity are in
place.

## 2. Map, location, and address search

**Complete.** The app has an OpenStreetMap map, device-location support,
map-tap location selection, Nominatim address search, and visible OSM
attribution. Nominatim is user-triggered, rate-limited, and cached in memory.

## 3. Groups, meetings, invitations, and participants

**Implemented; live backend setup pending.** Group and meeting creation,
departure/arrival mode, group/meeting invitation links and QR codes,
starting-point sharing, and a Realtime participant list are implemented.
Apply `supabase/migrations/20261126220000_groups_meetings.sql` and enable
anonymous sign-in in Supabase before testing against a real backend. Participant
locations currently appear in a list, not on a live map.

## 4. Transit routing

**Blocked: waiting for VAO Start access details.** The user selected
**TRIAS-only** and has requested VAO Start access; as of 2026-11-27, they are
waiting for a response. Do not implement guessed endpoints or silently add
Transitous. Once access details arrive:

1. Verify the granted API's current documentation, TRIAS/OJP support,
   authentication, usage limits, and terms.
2. Implement the routing service and error handling using the verified
   interface; keep secrets out of source control and the client unless the
   provider explicitly permits that placement.
3. Test a route between fixed points in two different cities.

If the granted VAO interface does not support the requested TRIAS operations,
report that and ask the user before proposing a provider change.

## 5. Geographic calculations and candidate selection

**Planned.** Add pure Dart Haversine distance, bounding-box, and transit-stop
candidate-selection logic with unit tests. Do not embed city-specific data.

## 6. Fairness scoring

**Planned.** Add pure Dart scoring for minimax travel time, total travel time,
and variance, with focused unit tests.

## 7. Group calculation and results

**Planned.** Calculate candidate travel times for all participants, constrain
parallel requests, cache route results, handle unavailable routes, rank
candidates, and show the top three with per-person route details.

## 8. Departure and arrival time modes

**Partially represented in meeting creation; routing behavior planned.**
Pass the chosen “Depart at” or “Arrive by” mode through the verified routing
service and validate both behaviors.

## 9. Nearby cafes, restaurants, and bars

**Planned.** Search OpenStreetMap Overpass around the chosen meeting point,
filter by category, and rank locations using participant travel times.

## 10. Group history

**Planned.** Save selected meeting points as group visits and provide list and
map history views.

## 11. Photos

**Planned.** Resize photos before upload, store them in Supabase Storage, and
enforce group-member access for upload and viewing. Provide a clear retry path
for failed uploads.

## 12. Demo mode and polish

**Planned.** Add offline demo data, cached results, loading and error states,
privacy behavior, and final UI polish.

## Last validation

On 2026-11-27, `flutter analyze`, `flutter test`, and `flutter build web`
passed. The Supabase migration has not been applied to a live project, and no
live Supabase or transit-provider integration test has been run.