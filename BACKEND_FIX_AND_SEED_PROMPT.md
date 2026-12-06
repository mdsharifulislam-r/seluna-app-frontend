# Backend Fix + Demo Data Task (for the Seluna backend developer / AI)

**Backend:** Express 4 · TypeScript · Mongoose 8 · MongoDB — repo `seluna-app-backend`
**Base URL used by the Flutter app:** `https://shariful5003.binarybards.online/api/v1` (sockets on the bare host, files at `/files`)
**Client:** Flutter app (GetX + Dio). Client calls the endpoints listed in Section 7.

You are receiving this file from the Flutter team. Do **all** tasks below, then produce the handoff report described in **Section 8** (`BACKEND_HANDOFF_REPORT.md`). The Flutter team will feed that report back to their developer, who will wire the Flutter code to exactly what you document. **Do not change an existing response shape without documenting it in the report.**

---

## 0. Ground rules
- Every response (success and error) must be JSON: `{ "success": boolean, "message": string, "data"?: any, "meta"?: {page,limit,total,totalPage}, "errorMessages"?: [{path,message}] }`.
- Never return HTML error pages. Never return `stack` in responses when `NODE_ENV=production`.
- Use correct status codes: 400 validation, 401 unauthenticated, 403 forbidden / account not verified, 404 not found, 409 conflict, 500 only for real unexpected faults.
- Keep all currently working routes working (backwards compatible).

---

## 1. P0 – Crashes (HTTP 500 → proper errors)

The Flutter QA run found these return an **HTML 500** when the body is empty/missing fields (`TypeError: Cannot read properties of undefined (reading 'value')`):

| Endpoint | Fix |
|---|---|
| `POST /user` (register) | Validate body (email, password, optional name). Missing → 400 JSON. Duplicate email → 409. |
| `POST /auth/verify-email` | Validate `email`, `oneTimeCode` (or whatever field the code uses). |
| `POST /auth/resend-otp` | Validate `email`. Unknown user → 404 JSON. |
| `POST /auth/login` | Validate `email`, `password`. Wrong → 400/401 JSON, never 500. |
| `POST /auth/forget-password` | Validate `email`. |
| `POST /auth/reset-password` | Validate password fields + token header. |
| `GET /place/photo` | Validate `name`, `maxWidthPx` query; stream/redirect image; missing → 400 JSON. |
| `POST /user/complete-onboarding/:id` | Unknown/invalid ObjectId → 404/400 JSON. Handle missing multipart parts. |

Implementation notes:
- Add `express.json()` + multer error handling so an empty/malformed body cannot throw.
- Add a `validateRequest(zodSchema)` middleware (or equivalent) on all the routes above.
- Add a global `catchAsync` wrapper if not present.

### 1.1 Invalid / expired JWT must be 401, not 500
In `src/app/middlewares/auth.ts`, wrap `jwtHelper.verifyToken` in try/catch and `throw new ApiError(401, "Invalid or expired token")`. Same for malformed `Authorization` header, missing `Bearer`, and non-ObjectId `:id` params (return 400 "Invalid id").

### 1.2 Hide stack traces
In `globalErrorHandler`, include `stack` only when `config.env !== "production"`. Remove any local path leakage.

---

## 2. P1 – Auth contract fixes (Flutter depends on these)

1. **Login error message** must be a single clean string. The Flutter toast currently shows `"User doesn't exist! (User doesn't exist!)"` because both `message` and `errorMessages[0].message` are shown. Keep them identical **but** return a stable machine `code` field too, e.g. `"code": "USER_NOT_FOUND" | "INVALID_CREDENTIALS" | "ACCOUNT_NOT_VERIFIED" | "OTP_INVALID" | "OTP_EXPIRED"`.
2. Unverified account: return **403** with `{ success:false, code:"ACCOUNT_NOT_VERIFIED", suggestRoute:"verify-email", message }` (the Flutter interceptor already handles this).
3. Login success must return `{ accessToken, refreshToken?, user:{ _id, name, email, role, verified, onboardingComplete, profileImage } }` — document the exact shape in the report.
4. Add `POST /auth/refresh-token` if not present (Flutter will use it to avoid forced logout on expiry). Document it.
5. `GET /user/profile` must include `notificationSettings` (the app reads `notifications_settings`; pick **one** key name and document it).
6. Add `GET /user/notification-settings` (currently 404; app uses `PATCH /user/notification-settings`).
7. `PATCH /user/complete-onboarding/:id` vs `POST` — the app sends **POST multipart** to `/user/complete-onboarding/:id`; keep POST working (add PATCH alias if you prefer REST).

---

## 3. P1 – Endpoints the app does not use yet (must be production-ready)

The Flutter app will be wired to these next. Make sure each works, is documented, and returns paginated data where listed.

| Feature | Endpoint(s) | Notes |
|---|---|---|
| Home – recommended places | `GET /user/recommended-places` | Return ≥ 6 items: `_id, name, city, country, image, travellersCount` |
| Home – trending destinations | `GET /user/trending-destinations` | Same shape |
| Home – popular events | `GET /user/popular-events` | Event card shape (see events) |
| Home – recent travelers ("Women travelling soon") | `GET /user/recent-travelers` | `_id, name, avatar, destination, date` |
| Notifications list | `GET /notification` (paginated) | `_id, title, body, type(match|event|message|system), isRead, createdAt, data{}` |
| Mark notification read | `PATCH /notification/:id`, plus add `PATCH /notification/read-all` | |
| Deals | `GET /deal`, `GET /deal/:id` | `_id,title,description,image,discount,partner,validUntil` |
| Plans | `GET /plan` | **Currently returns `[]`** – seed real plans (see Section 6) |
| Subscription | `GET /subscription`, `POST /subscription/stripe` | Return Stripe Checkout URL in test mode; document env vars needed |
| Chat detail | `GET /chat/:id` | |
| Place photo | `GET /place/photo?name=&maxWidthPx=` | Fix the 500 (Section 1) |
| Disclaimer | `GET /disclaimer` | **Currently returns `data:""`** – seed content (Section 6) |

Also add (needed to remove mock data in the app):
- `GET /user/match-users` must return real candidates from the seed data (the app currently falls back to fake "Maya Rivera").
- `GET /chat` must return real seeded chats; `GET /chat/unread-counts` real counts.
- `GET /user/friends` must return `{ friends[], count }` or a documented shape (the drawer badge is hardcoded "2" today; it should come from `count` / a `pendingRequests` count).

---

## 4. P2 – Known defects from earlier audits (re-verify, fix if still present)
Reference: `.artifacts/BACKEND_API_ISSUES_REPORT.md` in the Flutter repo (17 issues: missing routes, schema inconsistencies, anomalous status codes, casing bugs). For each item, mark **Fixed / Already OK / Won't fix (why)** in the handoff report.

---

## 5. Security / hygiene
- Rate-limit `/auth/login`, `/auth/resend-otp`, `/auth/forget-password` (e.g. 5/min/IP).
- CORS: allow the Flutter web dev origins (`http://localhost:*`) in non-production. (Flutter web calls the API directly from the browser.)
- Don't expose OTPs in responses in production. In **non-production**, optionally return `devOtp` in the resend/register response so QA can finish verification without email (document it, gate it by env).
- Add a `GET /health` returning `{success:true, db:"up", uptime}`.
- Make `/api/v1` return a JSON index/404 (it returns 404 JSON now — fine).

---

## 6. Demo / seed data (create a repeatable seed script)

Create `src/seed/seed.ts` + npm script `npm run seed` (idempotent: upsert by email/slug, `--reset` flag to wipe seeded docs only). Seeded records must be flagged `isSeed: true` so they can be removed.

### 6.1 Users (all `verified: true`, `onboardingComplete: true`, bcrypt-hashed password)
| Name | Email | Password | Notes |
|---|---|---|---|
| Demo Traveler (primary test account) | `demo@seluna.test` | `Demo@12345` | Has trips, events, chats, notifications, 2 pending friend requests |
| Maya Rivera, 26 | `maya@seluna.test` | `Demo@12345` | London, UK · heading to Bali · interests: hiking, photography, food, adventure |
| Ava Laurent, 29 | `ava@seluna.test` | `Demo@12345` | Paris · heading to Lisbon |
| Isabella Rossi, 31 | `isabella@seluna.test` | `Demo@12345` | Rome · heading to Santorini |
| Sofia Tanaka, 27 | `sofia@seluna.test` | `Demo@12345` | Tokyo · heading to Kyoto |
| Lina Haddad, 33 | `lina@seluna.test` | `Demo@12345` | Dubai · heading to Cappadocia |
| Unverified User | `unverified@seluna.test` | `Demo@12345` | `verified:false` — to test ACCOUNT_NOT_VERIFIED |
| Admin | `admin@seluna.test` | `Admin@12345` | role admin |

Each user: profile photo URL (hosted under `/files/seed/…` or a stable public URL), bio (≥ 1 sentence), age, city/country, gender `female`, 3–5 interests, notification settings all `true`.

### 6.2 Relationships
- Demo ↔ Maya: **connected** (friends). Demo ↔ Ava: connected.
- Isabella → Demo and Sofia → Demo: **pending connection requests** (shows the Friends badge = 2).
- Lina: blocked by Demo (so Blocked Members list is non-empty).
- Match candidates for Demo: Maya, Ava, Isabella, Sofia, Lina minus already-actioned ones (at least 3 remain un-actioned).

### 6.3 Places / destinations (≥ 12, with real image URLs)
Paris (France), Lucerne (Switzerland), Lisbon (Portugal), Santorini (Greece), Rome (Italy), Tokyo (Japan), Kyoto (Japan), Cappadocia (Türkiye), Bali (Indonesia), Amalfi Coast (Italy), Barcelona (Spain), Cape Town (South Africa). Fields: `name, city, country, description, images[3], rating, reviewCount, category (cafes|restaurants|hotels|attractions), lat, lng, travellersCount, isTrending, isRecommended`.
Also seed place **filters** for `/place/filters` (categories + price levels + ratings).

### 6.4 Trips (≥ 8; owner mix of Demo and others)
Examples: "Bali Wellness Escape" (Maya), "Lisbon Food & Fado" (Ava), "Santorini Sunsets" (Isabella), "Kyoto Spring" (Sofia), "Cappadocia Balloons" (Lina), "Paris Art Week" (Demo), "Amalfi Coast Road Trip" (Demo), "Barcelona Weekend" (Demo). Fields: `title, destination, startDate/endDate (future dates relative to seed time), description, budget, travellersCount, coverImage, isPublic, members[]`. Demo must own 3 and be a member of 2 others so **My Trips**, **Discover**, and **Trip matches** tabs are all non-empty.

### 6.5 Events (≥ 10) with categories used in app tabs (All, Coffee, Brunch, Dinner, Beach, …)
Examples: Sunset Yoga (Santorini), Brunch & Banter (Lisbon), Beach Cleanup (Bali), Rooftop Dinner (Paris), Coffee & Co-working (London), Hiking Day (Lucerne), Photography Walk (Tokyo), Wine Tasting (Rome). Fields: `title, description, category, location{name,address,lat,lng}, date/time (future), capacity, attendees[], coverImage, host`. Demo hosts 2 events (**My events**), attends 3 (**Going**), and ≥ 5 are open for **Discover**.

### 6.6 Chats & messages
- Demo ↔ Maya: 12+ messages, last: "Hey! Are you still planning for Bali?", 2 unread.
- Demo ↔ Ava: 8+ messages, last: "Sure! Let's discuss the itinerary."
- Demo ↔ Isabella: 1 chat, last message "That sounds great! Let's meet at Café Norden."
Message fields: `chat, sender, text, createdAt, readBy[]`.

### 6.7 Notifications for Demo (≥ 8)
Types: new match (Maya), upcoming event (Sunset Yoga), message (Isabella), friend request ×2, system welcome, deal, trip invite. Mix of read/unread. `createdAt` spread across the last 7 days.

### 6.8 Deals (≥ 5)
e.g. "20% off Bali Spa Retreat", "Free night – Lisbon Boutique Hotel", "2-for-1 Santorini Sunset Cruise"… with partner, discount, validUntil, image.

### 6.9 Plans / subscription
Seed 3 plans: **Free** ($0), **Plus** ($9.99/mo), **Premium** ($19.99/mo) with `features[]`, `stripePriceId` (test mode), `interval`. Seed an active **Free** subscription for every demo user.

### 6.10 Static content
Seed `GET /disclaimer` with real text (≥ 3 paragraphs). Also expose (or confirm existing) endpoints for **Terms & Conditions**, **Privacy Policy**, **Community Guidelines**, **Help & Support / FAQ (≥ 6 Q&As)** — the app has screens for each but no API; document the routes you create.

### 6.11 Production safety
- The seed script must **refuse to run when `NODE_ENV=production`** unless `--force` is passed.
- Print a summary table (counts per collection) and the demo credentials at the end.
- Deploy the seeded data to the **staging/dev** database used by `https://shariful5003.binarybards.online` so the Flutter team can log in immediately with `demo@seluna.test`.

---

## 7. Endpoints the Flutter app calls (must all exist and be documented)
```
POST /user                         POST /auth/login               POST /auth/verify-email
POST /auth/resend-otp              POST /auth/forget-password     POST /auth/reset-password
POST /auth/change-password         POST /user/complete-onboarding/:id (multipart)
GET/DELETE /user/profile           PATCH /user/profile (edit)     PATCH /user/notification-settings
GET /user/friends                  GET /user/blocked-members      POST /user/block/:id
GET /user/details/:id              GET /user/match-users          POST /user/match-action/:id
GET /user/connection-requests      PATCH /user/connection-requests/:id
GET /user/recommended-places       GET /user/trending-destinations
GET /user/popular-events           GET /user/recent-travelers
GET/POST /trip   GET /trip/discover   GET/PATCH/DELETE /trip/:id
GET/POST /event  GET /event/discover  GET /event/going  GET/PATCH/DELETE /event/:id
POST /event/join/:id   POST /event/leave/:id   GET /event/join-members/:id
GET /chat   POST /chat/:otherUserId   GET/DELETE /chat/:id   GET /chat/unread-counts
POST /message   GET /message/:chatId   (+ Socket.IO events: document names & payloads)
GET /place   GET /place/filters   GET /place/:placeId   GET /place/photo
GET /deal   GET /deal/:id   GET /notification   PATCH /notification/:id
GET /plan   GET /subscription   POST /subscription/stripe
```

---

## 8. REQUIRED OUTPUT → `BACKEND_HANDOFF_REPORT.md`

When finished, create this file and return it. The Flutter developer will use **only** this file to implement the client, so it must be exact. Include:

1. **Summary table** – each task in Sections 1–6: ✅ Done / ⚠️ Partial / ❌ Not done, with one line of notes.
2. **Final base URL(s)**, environment (staging/prod), and whether CORS is open for `localhost`.
3. **Demo credentials** actually created (email/password per user) and seeded counts per collection.
4. **API contract for every endpoint in Section 7** — for each: method, path, auth required (yes/no), request (headers/query/body/multipart field names, with example), success response (full real JSON example from the seeded DB), error responses with `code`s, pagination params (`page`, `limit`) and `meta` shape.
5. **Auth details** – token lifetime, refresh flow, header format for `reset-password` (raw token vs `Bearer`), exact field names for OTP verification.
6. **Socket.IO spec** – URL, auth handshake, event names (client→server and server→client), payload examples (new message, typing, read receipts, unread count, notifications).
7. **Changed / renamed fields** versus the previous API (old → new), so the Flutter models can be updated. If nothing changed, say "No breaking changes".
8. **Error code catalogue** (`code` → HTTP status → meaning → suggested UI message).
9. **Curl test script** (`bash`) that logs in as `demo@seluna.test` and hits every endpoint in Section 7 with the expected status — plus its actual output (pass/fail per endpoint).
10. **Remaining known issues** and anything the Flutter team must do (env vars, Stripe test keys, Google sign-in client IDs, Google Places key, etc.).

### Acceptance criteria
- `curl` with an empty body to every auth endpoint returns **400/404 JSON**, never 500 or HTML.
- Bad/expired token → **401 JSON** everywhere.
- No `stack` field in production responses.
- Logging in as `demo@seluna.test` and calling every endpoint in Section 7 returns **non-empty, realistic data** (except where emptiness is legitimately expected, e.g. a brand-new user).
- `GET /plan` and `GET /disclaimer` return real content.
- The handoff report exists and every example JSON in it was copied from a real response.

---

## 9. What the Flutter side will do after receiving the handoff report (FYI, not for the backend)
- Add an auth guard + global 401 → login redirect.
- Replace mock data on Home, Match, Messages, Notifications, Explore, Drawer with the real endpoints.
- Wire Subscription / Plans / Deals / Terms / Privacy / Help screens to the new APIs.
- Fix sign-up consent defaults, clear form state between login/sign-up, de-duplicate error messages.
- Update models to the documented contract and re-run the full browser QA at 375×812, then re-issue `issues.md`.
