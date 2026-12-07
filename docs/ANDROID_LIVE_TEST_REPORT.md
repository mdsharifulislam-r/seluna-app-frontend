# Seluna — Live Backend Test on Android Emulator

- **Date:** 2026-12-06
- **App:** debug build of current code (branch `main` + UI fixes), Android emulator "Medium Phone API 37"
- **Backend:** `https://shariful5003.binarybards.online/api/v1` (live)
- **Account:** test account created by the user (temp-mail address). Password was entered by the user only.
- **Evidence:** screenshots in `docs/test-evidence/android/`

## 1. Result at a glance

| Area | Result |
|---|---|
| Sign-up (`POST /user`) and email code (`POST /auth/verify-email`) | PASS |
| Login (`POST /auth/login`) and session kept after app restart | PASS |
| Home feed with real seed data | PASS |
| Match tab (real profile card) | PASS |
| Trips: My Trips (empty for new user), Discover (real trips) | PASS |
| Events: Discover list, details, Join, Going, Leave | PASS |
| Notifications (real "Event Joined" notification created by the backend) | PASS |
| Messages (empty for new user) | PASS (empty state) |
| Drawer and Profile screen | FAIL — shows fake data (see issues) |
| Profile setup (photos required by backend) | PASS on Android, but UI mismatch (see issues) |

**The new backend does have data.** Seen on the live API: destinations (Santorini, Kyoto, …), travellers (Camila Torres, Priya Sharma, Emma Schmidt), deals (Bali Spa Retreat 20% off, Lisbon hotel 33% off), events (Table Mountain Sunrise Hike, Sunrise Balloon Breakfast, Matcha & Temples Morning, …), trips (Barcelona Tapas Trail, Cape Town Coast & Wine, …), and a match profile (Sofia Tanaka, 27).

## 2. API calls observed from the app (live)

Captured from the device log (the log buffer only kept the later part of the session).

| Method | Path | HTTP | Avg ms |
|---|---|---|---|
| GET | `/event/discover` | 200 | 84 |
| GET | `/event/going` | 200 | 66 |
| POST | `/event/join/:id` | 200 | 119 |
| POST | `/event/leave/:id` | 200 | 142 |
| GET | `/notification` | 200 | 135 |
| GET | `/trip` | 200 | 122 |
| GET | `/trip/discover` | 200 | 122 |
| GET | `/user/profile` | 200 | 200 |
| GET | `/user/recent-travelers` | 200 | 423 |
| GET | `/user/connection-requests` | 200 | 876 |

Earlier in the session (web build, same backend): `POST /user` 200 (910 ms), `POST /auth/verify-email` 200 (58 ms), `POST /user/complete-onboarding/:id` 400 when no photos sent.
Full unauthenticated contract test of all 50 endpoints: `docs/API_TEST_REPORT.md`.

## 3. Step-by-step functional tests

| # | Step | Result | Evidence |
|---|---|---|---|
| 1 | Install and launch app | PASS | — |
| 2 | Onboarding → Skip → Welcome → Login screen | PASS | — |
| 3 | Login with test account | PASS | — |
| 4 | Home top (greeting, search, Explore, Recommended) | PASS | `01-home-top.png` |
| 5 | Home lower (Women travelling soon, Exclusive deals) | PASS | `03-home-lower.png` |
| 6 | Match tab shows real profile with Pass / Connect | PASS | `05-match.png` |
| 7 | Trips → My Trips empty state | PASS | `06-trips.png` |
| 8 | Trips → Discover shows real trips | PASS | `09-trips-discover.png` |
| 9 | Events → Discover shows real events | PASS | `07-events.png` |
| 10 | Event details open | PASS | `10-event-details.png` |
| 11 | Join event → "Joined!" toast, count 1 → 2 | PASS | `12-event-after-join.png`, `14-going-event-details.png` |
| 12 | Leave event → "Left Event" toast, Going tab empty again | PASS | `15-after-leave.png` |
| 13 | Notifications list shows "Event Joined" | PASS | `17-notifications.png` |
| 14 | Messages empty state | PASS | `08-messages.png` |
| 15 | Drawer opens | PASS | `18-drawer.png` |
| 16 | Profile screen | FAIL | `19-profile.png` |

Not run on purpose (they change other people's data or cannot be undone): Match Connect/Pass, create trip/event, send message, delete account, change password, block member.

## 4. Issues found

| # | Severity | Issue | Where |
|---|---|---|---|
| 1 | High | **Profile screen shows fake data.** Avatar is a hardcoded stock photo, the name line is hardcoded `· 30` (and falls back to "Clara Nielsen"), and a "Seluna Plus Member — ACTIVE" banner is always shown, even for a new free account. | `lib/features/profile/presentation/screen/profile_screen.dart` lines 44-45, 75, 91-170 |
| 2 | High | **Profile setup: the app says "Skip" but the backend requires at least 2 photos.** Continue without photos returns 400 (`At least 2 gallery images are required`) and no error is shown. | Onboarding photos/interests screens + backend rule |
| 3 | Medium | **Name is not saved.** Greeting says "Hello Wowot50947" (email prefix). The name typed at profile setup did not reach the backend because setup never completed (see 2). | Onboarding |
| 4 | Medium | **Host name missing** on event details opened from Discover (shows a stock photo and a blank name); the real host ("Priya Sharma") appears only after joining. | Event details / list response |
| 5 | Low | **Raw dates** like `2026-12-19` on Events cards and details, while Home shows "Dec 19". | Events screens |
| 6 | Low | The "Add a few photos" step shows the subtitle "A first name is enough…" (copied from the name step). | Onboarding photos |
| 7 | Low | Event details shows a static world-map picture, not a real map. | Event details |
| 8 | Low (web only) | Photo picking crashes on the web build (`dart:io`). Android/iOS are unaffected. | Photos |
| 9 | Info | A stock-photo fallback avatar is used in several places (friends, blocked members, event host). | `user_models.dart`, `event_details_screen.dart` |

## 5. Test data left on the live backend

- One test account (temp-mail address). Profile setup was not completed.
- A notification "You have joined the event: Table Mountain Sunrise Hike" (the join was undone by leaving).
- No trips, events, messages or connections were created.

## 6. Not verified

- Anything that needs other users' data to change (Connect, chat).
- Photo upload and finishing profile setup, until a build/step with photos is run on the emulator.
- Release (Play Store) build: blocked on this PC by Windows Application Control; debug build used.
