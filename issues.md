# Seluna – Issues Found (Mobile 375×812 browser test + backend probe)

**Date:** 2026-12-05
**How tested:** `flutter run -d web-server` (debug) opened in the in-app browser at 375×812, plus curl probes against `https://shariful5003.binarybards.online/api/v1`.
**Limits:** No test account was created, so logged-in flows (real Home/Match/Chat/Trips/Events data, create trip/event, profile edit, payments) were **not** tested. Google sign-in and the register submit were not exercised. Flutter unit tests could not run (Windows Application Control blocks `flutter_tester.exe`).

**Overall integration estimate: ~75%**

---

## 🔴 Critical

### 1. No auth guard – unauthenticated users can open the whole app
- **Repro:** Without logging in, open `http://localhost:8088/#/main-bottom-nav-screen` (after a fresh load).
- **Actual:** Home, Match, Trips, Events, Messages, Notifications and the drawer all open. Home says "Hello Unknown".
- **Expected:** Redirect to `/auth/welcome` or login when there is no token.
- **Evidence:** Console shows repeated `401` responses, but the UI does not react.

### 2. 401 responses are not handled in the UI
- With no token, Trips shows "No trips planned yet.", Events shows "Data Empty", and nothing redirects to login or shows "session expired".
- `ApiInterceptor` only clears tokens on 401; there is no navigation to login.

### 3. Backend returns HTTP 500 on empty/invalid bodies (7 endpoints)
Probed with `{}` / no body (should be 400):
`POST /user`, `/auth/verify-email`, `/auth/resend-otp`, `/auth/login`, `/auth/forget-password`, `/auth/reset-password`, `GET /place/photo`.
- Response is an HTML error page (`TypeError: Cannot read properties of undefined (reading 'value')`), not JSON.
- `POST /user/complete-onboarding/:id` also returns 500 for an unknown id (should be 404/400).

### 4. Backend leaks stack traces and local file paths
- Error JSON includes `stack` with `C:\Users\<name>\OneDrive\...\seluna-app-backend\src\...`.
- Must be hidden in production.

---

## 🟠 High

### 5. Mock data is shown as real data
| Screen | What is fake |
|---|---|
| Home | Whole screen hardcoded: Paris, Lucerne, Cappadocia, Bali, etc. (~37 placeholder entries). Endpoints exist (`/user/recommended-places`, `/trending-destinations`, `/popular-events`, `/recent-travelers`) but the controller has no repository. |
| Match | "Maya Rivera, 26" (`mock_1`, `mock_2`) shown when the API returns nothing |
| Messages | "Maya R." / "Ava L." chats (`mock_chat_1/2`) |
| Notifications | `_loadMockNotifications()` – "New match with Maya Rivera", "Sunset Yoga"; `/notification` is never called |
| Explore | `_loadMockData()` fallback places |
| Drawer | Hardcoded name "MD NAZMUL" and a Friends badge "2" |

### 6. Endpoints declared but never used by the app
`subscription`, `stripeCheckout`, `plans`, `deals`/`dealDetails`, `notifications`, `readNotification`, `popularEvents`, `chatDetails`, `placePhoto`. Subscription/payments are not wired at all.

### 7. Login error toast is unreliable and the message is duplicated
- Server returns 400 "User doesn't exist!".
- Toast appeared late (after navigating) and read **"User doesn't exist! (User doesn't exist!)"** – the message is shown twice.
- Right after tapping Sign in there is no loading/disabled-state feedback beyond a button flicker.

---

## 🟡 Medium

### 8. Terms / 18+ checkboxes are pre-checked on Sign up
- Both consent boxes are ticked when the screen opens. Consent should be an explicit user action.

### 9. Form state leaks between Login and Sign up
- The email and password typed on Login appear on the Sign up screen (same `emailController`/`passwordController` in `AuthController`). Controllers should be cleared or separate.

### 10. Hash navigation does not route
- Changing the URL hash on a loaded page (e.g. `#/auth/register`) changes the address but not the screen (still Login). Deep links only work after a full reload.

### 11. Placeholder copy left on Welcome screen
- "Use this neutral authentication entry point as the starting surface for your app." – template text, not product copy.

### 12. Generic empty states
- "Data Empty" on Events is a developer string; no illustration, no retry, no distinction between "no data" and "request failed".

---

## 🔵 Low / Debug notes

### 13. Uncaught Dart assertion on browser resize
`_viewInsets.isNonNegative – ViewInsets cannot be negative` (engine assertion, debug build, triggered by viewport change). Likely a Flutter-web debug issue, but worth re-checking in release.

### 14. Drawer text appeared clipped during open animation
Section labels ("MENU", "SOCIAL", "OUR LIBRARY") were cut off on the left in the screenshot; may be mid-animation – verify on a real device.

### 15. Config / repo hygiene
- `.env.example` still has `https://api.example.com` and is not read by the app (uses `--dart-define`).
- Hardcoded host `shariful5003.binarybards.online` appears in both `app_config.dart` and `api_constants.dart` (duplicated; can drift).
- `googleMapApiKey` is an empty string; Mapbox static map uses `pk.placeholder`.
- Many hardcoded Unsplash image URLs in controllers/screens.
- Only 7 unit-test files (models + network helpers); no repository, controller or widget flow tests.

---

## ✅ What worked
- Onboarding (3 slides + Skip/Next/Done) → Welcome → Login navigation.
- Client-side validation on Login: "Email is required", "Password is required", "Enter a valid email address", "Password must be at least 6 characters".
- Forgot-password flow reaches the server and shows a toast ("User doesn't exist!") for unknown email.
- All 57 declared API routes exist on the server (48 return 401 as expected, 2 public routes return 200).
- Mobile layout at 375×812 renders cleanly on the screens tested (no overflow seen); bottom navigation works.

## Suggested next steps
1. Add a route guard + global 401 → login redirect.
2. Fix backend validation (400 not 500) and hide stack traces.
3. Replace mock data on Home, Notifications, Match, Messages, Explore with API calls.
4. Wire up Subscription / Plans / Deals.
5. Uncheck consent boxes by default; clear auth form state.
6. Provide a test account so the logged-in flows can be tested end to end.
