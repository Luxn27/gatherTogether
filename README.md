# GatherTogether

GatherTogether helps groups choose a fair public-transport meeting point. It
uses no hard-coded city data.

## Supabase setup

Enable anonymous sign-ins in Supabase Authentication, then run
`supabase/migrations/20261126220000_groups_meetings.sql` in the Supabase SQL
Editor. The migration creates groups, meetings, membership policies, secure
invitation functions, participant realtime, and the 24-hour participant cleanup.

Run the app from PowerShell with the project URL and public Publishable Key:

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLIC_PUBLISHABLE_KEY
```

Never use a Supabase `service_role` key in the app.

## Current features

- Choose a starting point with the global OpenStreetMap map, device location,
  or address search.
- Create groups, join with a copied invitation link, and create timed meetings
  with departure or arrival mode.
- Invite members to a meeting using a QR code or `gathertogether://` link.
- Join a meeting by choosing a starting point; participant locations update
  live through Supabase Realtime and expire after 24 hours.

Public Nominatim searches are user-triggered, rate-limited, and cached in
memory. Search queries are sent to OpenStreetMap; do not enter private or
sensitive addresses. Public tile and geocoding endpoints are intended for
low-volume use.

## Test

```powershell
flutter pub get
flutter analyze
flutter test
```
