# Seluna — API & App Test Report

- **Backend:** `https://shariful5003.binarybards.online/api/v1`
- **Run:** 2026-12-06T04:56:13.958Z
- **Script:** `docs/api_contract_test.js` (re-run: `node docs/api_contract_test.js`; raw results in `docs/api_results.json`)
- **Credentials used:** none (see Limits)

## 1. Summary

| Area | Result |
|---|---|
| Endpoints the app calls, tested | **50** |
| Reachable and answering as expected | **50/50** |
| Extra contract checks | **5/5** |
| Average response time | **220 ms** (slowest 756 ms) |
| HTML error pages / stack traces leaked | **0** |
| Seed data visible without login | Plans: 3, Disclaimer: 970 chars. Everything else is behind login, so its row counts are **not verified**. |

## 2. Endpoint status

Expected: *Public* = 200 with data; *Auth* = 401 JSON when no token (proves the route exists and is protected); *Validation* = 400 JSON with `errorMessages` on an empty body.

### Public

| Method | Path | HTTP | ms | Result | Note |
|---|---|---|---|---|---|
| GET | `/plan` | 200 | 756 | ✅ PASS | 3 item(s) |
| GET | `/disclaimer` | 200 | 303 | ✅ PASS | 970 chars |

### Auth

| Method | Path | HTTP | ms | Result | Note |
|---|---|---|---|---|---|
| POST | `/user` | 400 | 231 | ✅ PASS | Email is required |
| POST | `/auth/login` | 400 | 598 | ✅ PASS | Email is required |
| POST | `/auth/verify-email` | 400 | 176 | ✅ PASS | Email is required |
| POST | `/auth/resend-otp` | 400 | 162 | ✅ PASS | Email is required |
| POST | `/auth/forget-password` | 400 | 267 | ✅ PASS | Email is required |
| POST | `/auth/reset-password` | 400 | 216 | ✅ PASS | New password is required |
| POST | `/auth/change-password` | 401 | 179 | ✅ PASS | You are not authorized |

### Profile

| Method | Path | HTTP | ms | Result | Note |
|---|---|---|---|---|---|
| GET | `/user/profile` | 401 | 278 | ✅ PASS | You are not authorized |
| DELETE | `/user/profile` | 401 | 201 | ✅ PASS | You are not authorized |
| GET | `/user/notification-settings` | 401 | 201 | ✅ PASS | You are not authorized |
| GET | `/user/friends` | 401 | 158 | ✅ PASS | You are not authorized |
| GET | `/user/blocked-members` | 401 | 173 | ✅ PASS | You are not authorized |
| POST | `/user/block/:id` | 401 | 197 | ✅ PASS | You are not authorized |
| GET | `/user/details/:id` | 401 | 181 | ✅ PASS | You are not authorized |

### Match

| Method | Path | HTTP | ms | Result | Note |
|---|---|---|---|---|---|
| GET | `/user/match-users` | 401 | 175 | ✅ PASS | You are not authorized |
| POST | `/user/match-action/:id` | 401 | 194 | ✅ PASS | You are not authorized |
| GET | `/user/connection-requests` | 401 | 176 | ✅ PASS | You are not authorized |

### Home feed

| Method | Path | HTTP | ms | Result | Note |
|---|---|---|---|---|---|
| GET | `/user/recommended-places` | 401 | 161 | ✅ PASS | You are not authorized |
| GET | `/user/trending-destinations` | 401 | 162 | ✅ PASS | You are not authorized |
| GET | `/user/popular-events` | 401 | 189 | ✅ PASS | You are not authorized |
| GET | `/user/recent-travelers` | 401 | 171 | ✅ PASS | You are not authorized |
| GET | `/deal` | 401 | 185 | ✅ PASS | You are not authorized |
| GET | `/deal/:id` | 401 | 176 | ✅ PASS | You are not authorized |

### Trips

| Method | Path | HTTP | ms | Result | Note |
|---|---|---|---|---|---|
| GET | `/trip` | 401 | 184 | ✅ PASS | You are not authorized |
| GET | `/trip/discover` | 401 | 186 | ✅ PASS | You are not authorized |
| GET | `/trip/:id` | 401 | 195 | ✅ PASS | You are not authorized |
| POST | `/trip` | 401 | 512 | ✅ PASS | You are not authorized |

### Events

| Method | Path | HTTP | ms | Result | Note |
|---|---|---|---|---|---|
| GET | `/event/discover` | 401 | 207 | ✅ PASS | You are not authorized |
| GET | `/event/going` | 401 | 267 | ✅ PASS | You are not authorized |
| GET | `/event` | 401 | 555 | ✅ PASS | You are not authorized |
| GET | `/event/:id` | 401 | 177 | ✅ PASS | You are not authorized |
| POST | `/event` | 401 | 169 | ✅ PASS | You are not authorized |
| POST | `/event/join/:id` | 401 | 166 | ✅ PASS | You are not authorized |
| POST | `/event/leave/:id` | 401 | 198 | ✅ PASS | You are not authorized |
| GET | `/event/join-members/:id` | 401 | 178 | ✅ PASS | You are not authorized |

### Chat

| Method | Path | HTTP | ms | Result | Note |
|---|---|---|---|---|---|
| GET | `/chat` | 401 | 163 | ✅ PASS | You are not authorized |
| GET | `/chat/unread-counts` | 401 | 158 | ✅ PASS | You are not authorized |
| POST | `/chat/:id` | 401 | 182 | ✅ PASS | You are not authorized |
| POST | `/message` | 401 | 166 | ✅ PASS | You are not authorized |
| GET | `/message/:id` | 401 | 172 | ✅ PASS | You are not authorized |

### Places

| Method | Path | HTTP | ms | Result | Note |
|---|---|---|---|---|---|
| GET | `/place/filters` | 401 | 159 | ✅ PASS | You are not authorized |
| GET | `/place` | 401 | 160 | ✅ PASS | You are not authorized |
| GET | `/place/:id` | 401 | 157 | ✅ PASS | You are not authorized |
| GET | `/place/photo` | 400 | 159 | ✅ PASS | Photo name is required (checks the `name` query before login — harmless) |

### Notifications

| Method | Path | HTTP | ms | Result | Note |
|---|---|---|---|---|---|
| GET | `/notification` | 401 | 170 | ✅ PASS | You are not authorized |
| PATCH | `/notification` | 401 | 177 | ✅ PASS | You are not authorized |

### Subscription

| Method | Path | HTTP | ms | Result | Note |
|---|---|---|---|---|---|
| GET | `/subscription` | 401 | 157 | ✅ PASS | You are not authorized |
| POST | `/subscription/stripe` | 401 | 158 | ✅ PASS | You are not authorized |

## 3. Extra contract checks

| Check | Result | Detail |
|---|---|---|
| Invalid bearer token is rejected with JSON 401 | ✅ PASS | 401 Invalid or expired token |
| Unknown route returns JSON 404 (not HTML) | ✅ PASS | 404 application/json; charset=utf-8 |
| Malformed JSON body returns JSON 400 | ✅ PASS | 400 |
| Login with unknown user returns clear error | ✅ PASS | 404 User doesn't exist! |
| All responses under 3 s | ✅ PASS | 0 slow |

Plans returned: Free (price 0), Plus (price 9.99), Premium (price 19.99).

## 4. App tests (web build, 375x812, against a LOCAL mock backend)

The live backend needs a verified account that was not available, so the logged-in screens were exercised against `docs/mock_backend.js` (spec-shaped data). These prove the app screens and parsing; they do **not** prove the live server returns the same shapes.

| # | Function | Result | Evidence |
|---|---|---|---|
| 1 | App starts, onboarding, Skip → welcome | ✅ PASS | — |
| 2 | Route guard blocks logged-out access to Home | ✅ PASS | — |
| 3 | Login: empty fields show validation messages | ✅ PASS | — |
| 4 | Login: unknown user shows backend message (live backend) | ✅ PASS | ![](test-evidence/01-login-wrong-user-error.jpg) |
| 5 | Terms & Conditions page | ✅ PASS | ![](test-evidence/02-terms-page.jpg) |
| 6 | Forgot Password page opens | ✅ PASS | — |
| 7 | Sign-up: consents default off, fields cleared | ✅ PASS | ![](test-evidence/03-register-defaults.jpg) |
| 8 | Login (mock) → Home, real name shown | ✅ PASS | ![](test-evidence/04-home-after-login.jpg) |
| 9 | Home sections from API (recommended, trending, events, travelers, deals) | ✅ PASS | ![](test-evidence/04-home-after-login.jpg) |
| 10 | Notifications list + Mark all read | ✅ PASS | ![](test-evidence/05-notifications.jpg) |
| 11 | Drawer: name, photo, links, logout | ✅ PASS | ![](test-evidence/06-drawer.jpg) |
| 12 | Match tab empty state | ✅ PASS | ![](test-evidence/07-match-empty.jpg) |
| 13 | Trips tab empty state | ✅ PASS | ![](test-evidence/08-trips-empty.jpg) |
| 14 | Home avatar shows user photo | ✅ PASS | ![](test-evidence/09-home-avatar-fixed.jpg) |
| 15 | Events empty message | ✅ PASS | ![](test-evidence/10-events-empty-fixed.jpg) |
| 16 | Messages: no empty heading | ✅ PASS | ![](test-evidence/11-messages-fixed.jpg) |
| 17 | Reload keeps session | ✅ PASS | — |
| 18 | Logout → welcome; guard blocks Home | ✅ PASS | — |

## 5. Limits and what is NOT verified

- **No login on the live backend.** It needs an email OTP. I did not create an account or use real credentials. Every login-protected endpoint was checked only for existence, auth protection and JSON errors.
- **"New backend, no data":** cannot be confirmed or refuted for trips, events, chats, places, deals, notifications and matches without a token. Once you give me a test account (or the backend dev provides the seed login), the same script can be extended to count rows per endpoint.
- **No screen video.** The tools here cannot record video, so evidence is step-by-step screenshots (above) plus these logs.
- **Create/update/delete flows** (join event, send message, create trip, match actions) were not run, to avoid changing real data.
- **Unit tests and APK** are still blocked on this PC by Windows Application Control.
