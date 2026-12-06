# Seluna Backend Integration Contract & Verification Specification

> **Generated:** 2026-11-23 by auditing the working tree of `seluna-app-backend` (branch `main`, including uncommitted modules).
> **Stack:** Node.js · Express 4 · TypeScript · Mongoose 8 (MongoDB) · Zod 3 · Multer (local disk) · Socket.IO 4 · JWT (HS256) · Redis (place cache) · Google Places/Geocoding · Stripe.
> **Grounding rule:** Everything below comes from the source code. JSON examples were built from the Mongoose schemas and service code; they were **not** captured from a live database. Values are illustrative and the shapes are exact.
> **Status of patches:** None of the patches in §3 have been applied yet. §4 documents the **current** behaviour. Where a patch changes the contract, the entry is tagged **[changes after P-xx]**.

---

## 0. TL;DR for the Flutter agent

1. **Base path is `/api/v1`, and resource segments are singular:** `/user`, `/trip`, `/event`, `/chat`, `/message`, `/place`, `/deal`, `/plan`, `/subscription`, `/disclaimer`. The client's `/users`, `/trips`, `/events`, `/matches`, `/friends`, `/places`, `/chats` paths **do not exist**.
2. **All payload and response keys are `snake_case`** (`start_date`, `max_joiners`, `cover_image`, `is_public`, `date_of_birth`, `location_visibility`…). The exceptions are event `startTime`/`endTime`, auth `oneTimeCode`/`newPassword`/`confirmPassword`/`currentPassword`, and the subscription `planId`.
3. **The success envelope has no `statusCode` in the body** (it's `{success, message, pagination?, data?}`). The error envelope uses `errorMessages[{path,message}]`, not `errors[{field,message}]`.
4. **Uploaded file paths are relative** (`/image/foo-1716.jpg`). Prefix them with `{HOST}/files`. The default avatar is an absolute URL, so handle both.
5. **For multipart arrays use `key[]` notation** (`languages[]=English`). The single-element case fails validation otherwise.
6. **The OTP is 4 digits and must be sent as a JSON number** (`"oneTimeCode": 1234`). There is no `/auth/resend-otp` endpoint.
7. **There's no refresh token.** The access token lives 350 days (`JWT_EXPIRE_IN=350d`).
8. Endpoints the client expects that are **missing**: friends list, suggested friends, block/unblock/blocked list, report user, delete account, event leave/kick/bookmark, app-native place reviews, resend OTP, refresh token. Notification routes exist in code but are **not mounted**. See §2.3 and §3.5.

---

## 1. Global API Configuration

### 1.1 Hosts & base URLs

| Item | Value |
| :--- | :--- |
| Dev host (from `.env`) | `http://10.10.26.164:5002` (`IP_ADDRESS`, `PORT`) |
| REST base | `{HOST}/api/v1` → dev: `http://10.10.26.164:5002/api/v1` |
| Static files | `{HOST}/files/{folder}/{filename}`. A DB value like `/gallery/a-1716.jpg` becomes `{HOST}/files/gallery/a-1716.jpg` |
| Google place photos | Relative path `/api/v1/place/photo?name=…&maxWidthPx=…` → prefix `{HOST}`. **302 redirect**, no auth required |
| Socket.IO | `{HOST}` with default path `/socket.io`. No handshake auth today (see P-15) |
| Stripe webhook | `POST /api/v1/stripe/webhook` (raw body, server-to-server only) |
| Swagger | `swagger-jsdoc` is installed but **not wired** in `src/app.ts`. No `/docs` route |

**Production URL:** not defined in the repo. `docker-compose.app.yaml` maps `${IP_ADDRESS}:${PORT} → container:8000`, and `kong.yaml` references `default-service:5044` / `asset-service:5043/files`. The Flutter app must read the base URL from build config (`--dart-define=API_BASE_URL=…`).

### 1.2 Global middleware (order, from `src/app.ts`)

1. `express-session` (unused by the API)
2. `request-ip`
3. **Rate limit:** 1000 requests / 15 min per client IP. On overflow the server throws `ApiError(429, "Rate limit exceeded. Try again in 15 minutes.")`
4. Morgan logging → `cors()` (all origins)
5. `express.json()` / `express.urlencoded({extended:true})`. Default JSON body limit is **100 kb**
6. `/files/:folder/:file` static streaming (supports `Range`)
7. `POST /api/v1/upload/chunk` (unauthenticated, broken; see P-16)
8. `/api/v1` router → global error handler → 404 handler

### 1.3 Standard success envelope (actual, `src/shared/sendResponse.ts`)

```json
{
  "success": true,
  "message": "Trips fetched successfully",
  "pagination": { "total": 42, "limit": 10, "page": 1, "totalPage": 5 },
  "data": {}
}
```

- The HTTP status is on the response line only. **`statusCode` is NOT in the body** (P-17 adds it).
- `pagination` appears only on list endpoints. When `data` is `undefined` the key is **omitted** (e.g. `POST /user/match-action/:id`, `POST /auth/change-password`).
- Pagination query params on all `QueryBuilder` lists: `page` (default 1), `limit` (default 10), `sort` (Mongo sort string, default `-createdAt`), `searchTerm`.

### 1.4 Standard error envelope (actual, `src/app/middlewares/globalErrorHandler.ts`)

```json
{
  "success": false,
  "message": "Email is required",
  "errorMessages": [
    { "path": "email", "message": "Email is required" }
  ],
  "stack": "Error: ... (only when NODE_ENV !== 'production')"
}
```

- `path` is the **last segment** of the Zod path (string or number), or `""` for `ApiError`.
- For Zod errors, `message` = the **first** field error's message.
- Unknown route → HTTP 404: `{"success":false,"message":"Not found","errorMessages":[{"path":"/api/v1/xyz","message":"API DOESN'T EXIST"}]}`.

**Anomalous response (current):** unverified-account login/registration returns **HTTP 400 with `success: true`**:
```json
{ "success": true, "statusCode": 400, "message": "Account is not verified. Please check your email for verification code.", "suggestRoute": "/api/v1/auth/verify-email", "email": "amelia@example.com" }
```
The Flutter interceptor must special-case it: `statusCode == 400 && body.suggestRoute != null` → go to OTP screen. P-12 changes it to `403` + `success:false` + `code:"ACCOUNT_NOT_VERIFIED"`.

### 1.5 Status-code matrix (current vs. after patches)

| Scenario | Current | After patch |
| :--- | :--- | :--- |
| Zod validation failure | 400 | 400 (unchanged) |
| Mongoose `ValidationError` (e.g. missing `cover_image`) | 400, `message: "Validation Error"` | 400 |
| Invalid ObjectId in URL (`CastError`) | **500** | 400 (P-07) |
| Duplicate key (`E11000`) | **500** | 409 (P-07) |
| Duplicate email on register | 400 `"Email already exist!"` | 409 (P-07/P-04) |
| Missing `Authorization` header | 401 | 401 |
| Header present but not starting with `Bearer` | **request hangs forever** (client times out at 60 s) | 401 (P-06) |
| Malformed / bad-signature JWT (`JsonWebTokenError`) | **500** `"invalid signature"` / `"jwt malformed"` | 401 (P-06/P-07) |
| Expired JWT | 401 `"Session Expired"` | 401 |
| Token for a deleted user | **accepted** | 401 (P-06) |
| Wrong role | 403 | 403 |
| Unverified account login | 400 with `success:true` | 403 (P-12) |
| Wrong password | 400 `"Password is incorrect!"` | 400 (consider 401) |
| User not found (`"User doesn't exist!"`) | 400 | 400/404 |
| Trip / event not found | 404 | 404 |
| Chat not found | **500** (`throw new Error`) | 404 (P-10) |
| Too many files / unexpected file field (`MulterError`) | **500** | 400 (P-07) |
| File too large | no limit at all | 413 (P-08) |
| Malformed JSON body | **500** | 400 (P-07) |
| Rate limited | 429 | 429 |
| Google Places upstream error | 502 / 504 / upstream status | same |

### 1.6 Authentication scheme

- Header: `Authorization: Bearer <accessToken>`.
- JWT HS256, secret `JWT_SECRET`, expiry `JWT_EXPIRE_IN` = **`350d`**.
- Payload: `{ "id": "<userObjectId>", "role": "USER" | "ADMIN" | "SUPER_ADMIN", "email": "<email>", "iat": 0, "exp": 0 }`. **The key is `id`, not `sub`.**
- **No refresh token, no refresh endpoint, no logout endpoint** (stateless; logout = delete the token on the client).
- Exception: `POST /auth/reset-password` takes the **raw reset token without the `Bearer` prefix** in `Authorization` (see §4.1.6).

### 1.7 File uploads (`src/app/middlewares/fileUploadHandler.ts`)

| Field name | Allowed MIME | Max count | Stored at |
| :--- | :--- | :--- | :--- |
| `image` | `image/jpeg`, `image/png`, `image/jpg` | 3 (1 on `PATCH /user/profile`) | `uploads/image/` |
| `media` | mp4/ogg/webm video, mpeg/ogg/webm/wav audio | 3 | `uploads/media/` |
| `doc` | `application/pdf` | 3 | `uploads/doc/` |
| `gallery` (profile & onboarding only) | **any MIME (`*`)** | 6 | `uploads/gallery/` |

- Destination: **local disk** (`./uploads`). No S3 or Cloudinary.
- Filename: `<lowercased-original-basename-with-dashes>-<Date.now()><ext>`. The DB stores `/<field>/<filename>`.
- **No file size limit** (P-08 adds 10 MB).
- **HEIC/WebP are rejected** for `image`. The Flutter picker must output JPEG/PNG (`imageQuality: 85` forces JPEG on iOS).
- If the request fails, the global error handler deletes the files that were already uploaded.
- Sending an unknown field name → 400 `"Invalid file field"`. Exceeding maxCount → currently **500** (`LIMIT_UNEXPECTED_FILE`).

### 1.8 Multipart text fields — rules the client MUST follow

Verified empirically against this repo's multer + zod versions:

| Client sends (multipart) | Server receives | Validation |
| :--- | :--- | :--- |
| `languages[]=English` | `["English"]` | ✅ `z.array` passes |
| `languages=English&languages=French` | `["English","French"]` | ✅ |
| `languages=English` (single, no `[]`) | `"English"` | ❌ 400 `Expected array, received string` |
| `is_public=false` | `"false"` | passes; Mongoose casts it to `false` today. **After P-05 without P-11 it becomes `true`**, so P-05 and P-11 must ship together |
| `max_joiners=8` | `"8"` | ✅ coerced |

**Rule:** always serialize lists as `key[]` repeated entries. Send booleans as `"true"`/`"false"`. Send dates as `YYYY-MM-DD` (parsed as UTC midnight).

---

## 2. Discrepancy & Gap Analysis (Backend vs Flutter Client)

### 2.1 Route mismatches

| Feature | Client assumption | Actual backend | Action |
| :--- | :--- | :--- | :--- |
| Login | `POST /auth/login` | `POST /api/v1/auth/login` | ✅ match (add base path) |
| Register | `POST /auth/register` | `POST /api/v1/user` | **Flutter:** use `/user` |
| Forgot password | `POST /auth/forgot-password` | `POST /api/v1/auth/forget-password` (sic) | **Flutter:** use `forget-password` |
| Verify OTP | `POST /auth/verify-otp` | `POST /api/v1/auth/verify-email` (used for **both** signup verification and password-reset OTP) | **Flutter:** use `verify-email` |
| Resend OTP | `POST /auth/resend-otp` | ❌ none. Workarounds: signup → re-`POST /user`; reset → re-`POST /auth/forget-password`; unverified login → re-`POST /auth/login` | **Backend:** add endpoint (§3.5.1) |
| Reset password | `POST /auth/reset-password` `{email,newPassword}` | `POST /auth/reset-password`, header `Authorization: <resetToken>` (no Bearer), body `{newPassword, confirmPassword}` | **Flutter:** store the token returned by verify-email |
| Change password | `POST /change-password` `{oldPassword,newPassword}` | `POST /auth/change-password` `{currentPassword,newPassword,confirmPassword}` | **Flutter:** rename keys, add confirm |
| Profile setup wizard | (part of register) | `POST /user/complete-onboarding/:userId` multipart: `name`, `interests[]`, `gallery` ×2–6 → returns `accessToken` | **Flutter:** call after verify-email. **Backend:** secure it (P-02) |
| Events feed – Discover | `GET /events?tab=0` | `GET /event/discover` | split per tab |
| Events feed – Going | `GET /events?tab=1` | `GET /event/going` | split per tab |
| Events feed – My events | `GET /events?tab=2` | `GET /event` (author = me) | split per tab |
| Create event | `POST /events` | `POST /event` (multipart, `image`) | rename |
| Edit event | `PUT /events/:id` | **`PATCH`** `/event/:id` | **Flutter:** use PATCH |
| Join event | `POST /events/:id/join` | `POST /event/join/:id` | reorder path |
| Attendees | `GET /events/:id/attendees` | `GET /event/join-members/:id` | rename |
| Kick attendee | `DELETE /events/:id/attendees/:userId` | ❌ missing | **Backend** (§3.5.6) |
| Leave event | (implicit) | ❌ missing | **Backend** (§3.5.6) |
| Bookmark event | `POST /events/:id/bookmark` | ❌ missing | **Backend** (§3.5.7) |
| Trips – My | `GET /trips?tab=0` | `GET /trip` | rename |
| Trips – Discover | `GET /trips?tab=1` | `GET /trip/discover` (all public active trips; **no** date-overlap logic; includes own trips) | **Backend:** add overlap/exclude-self (optional) |
| Create / edit trip | `POST /trips`, `PUT /trips/:id` | `POST /trip`, `PUT /trip/:id` (multipart, `image`) | rename |
| Match deck | `GET /matches` | `GET /user/match-users` | rename |
| Swipe right | `POST /matches/:userId/connect` | `POST /user/match-action/:userId` `{"type":"Connect"}` | **Flutter:** single endpoint + body |
| Swipe left | `POST /matches/:userId/pass` | `POST /user/match-action/:userId` `{"type":"Pass"}` | same |
| Report user | `POST /reports` | ❌ missing | **Backend** (§3.5.4) |
| Block user | `POST /users/:id/block` | ❌ no route. The chat-scoped `Block` model and `ChatService.blockAndUnblockUser` exist but aren't routed | **Backend** (§3.5.3) |
| Send message (REST) | `POST /chats/:chatId/messages` | `POST /message` multipart `{chatId, type, text}` + `image`/`doc` files | **Flutter:** rename |
| Send message (WS) | `chat:send_message` | ❌ the server listens to **no** client events; it only emits | **Flutter:** use REST, listen on socket |
| Message history | `GET /chats/:chatId/messages` | `GET /message/:chatId` | rename (note nested pagination §4.5.6) |
| Open/create chat | (implicit) | `POST /chat/:otherUserId` | **Flutter:** call before first message |
| Friends list | `GET /friends` | ❌ missing (`Friends` collection exists) | **Backend** (§3.5.2) |
| Suggested friends | `GET /friends/suggested` | ❌ closest equivalent: `GET /user/recent-travelers` | **Flutter:** use recent-travelers, or add backend |
| Connection requests | `GET /friends/requests` | `GET /user/connection-requests` | rename |
| Accept / decline | `POST /friends/requests/:id/accept` / `decline` | `PATCH /user/connection-requests/:id` `{"status":"accepted"|"rejected"}` | **Flutter:** single endpoint + body |
| Places | `GET /places` | `GET /place` (Google Places proxy; `type` **required**) | rename + params (§2.2) |
| Place reviews (write) | `POST /places/:id/reviews` | ❌ missing (reviews are read-only from Google, in `GET /place/:id`) | **Backend** (§3.5.8) or drop the feature |
| Profile get | `GET /users/profile` | `GET /user/profile` | rename |
| Profile update | `PATCH /users/profile` | `PATCH /user/profile` (multipart with `data` JSON string + `image` + `gallery`) | rename; see §4.8.2 |
| Profile photos | `POST /users/profile/photos` | via `PATCH /user/profile` field `gallery` (replaces the whole array; no reorder/delete-single) | **Flutter:** send the full set each time |
| Preferences | `PUT /users/preferences` | via `PATCH /user/profile` (`languages`, `interests`) **[works only after P-03]** | rename |
| Privacy | `PUT /users/privacy` | via `PATCH /user/profile` | rename + key mapping |
| Notification settings | `PUT /users/notifications/settings` | via `PATCH /user/profile` `notifications_settings` | rename + key mapping |
| Notifications list | (implicit) | `GET /notification`, `PATCH /notification`, `PATCH /notification/:id`: **not mounted → 404** | **Backend:** P-13 |
| Blocked users | `GET /users/blocked`, `DELETE /users/blocked/:userId` | ❌ missing | **Backend** (§3.5.3) |
| Delete account | `DELETE /users/me` `{password}` | ❌ missing | **Backend** (§3.5.5) |
| Refresh token | (optional) | ❌ none; 350-day access token | none needed for v1 |
| Legal pages | (Terms consent) | `GET /disclaimer?type=terms\|privacy\|community-guideline` (public) | **Flutter:** use for ToS screen |

### 2.2 Field / key / enum mismatches

| Feature | Client | Backend | Action |
| :--- | :--- | :--- | :--- |
| Register | `name, email, password, travelStyles[], interests[]` + photos | `POST /user` accepts **only** `email`, `password` (and passes through other keys unvalidated; see P-04). Name, interests and photos go to `complete-onboarding` | Split into 2 calls |
| Travel styles on user | `travelStyles[]` | ❌ **no field on User**. Only `Trip.travel_type[]` exists | **Backend:** add `travel_styles` (P-03) |
| Login response | `accessToken, refreshToken?, user{id,name,email,avatar}` | `{ accessToken, role }` only | **Flutter:** call `GET /user/profile` after login (P-18 adds `user`) |
| OTP | `"otp": "123456"` (6-digit string) | `"oneTimeCode": 1234` (**4-digit number**, expires in **3 min**) | **Flutter:** 4 boxes, send an int. Resend countdown 60 s is fine |
| Event description | `description` | `about` | rename |
| Event capacity | `maxAttendees` | `max_joiners` (0 = unlimited) | rename |
| Event ages | `minAge`, `maxAge: null` | `min_age` (required), `max_age`: number or `"any"` (default `"any"`) | send `"any"` or omit, **never `null`** |
| Event flags | `isPaid`, `isOpenToJoin` | `is_paid`, `open_to_join` | rename |
| Event meeting point | `meetingPoint` | ❌ **no field** | **Backend:** add `meeting_point` (P-11) |
| Event category | `COFFEE…NETWORKING` (upper) | free string, case-sensitive exact match on filter | send the UPPERCASE enum consistently; omit for `ALL` (P-11 adds enum validation) |
| Event cover | `coverPhoto` | multipart field `image` → stored `cover_image` | rename |
| Event times | `"10:00 AM"` | `startTime`/`endTime` free strings (camelCase!) | ✅ send as-is |
| Trip title | `title` | `name` (required) | rename |
| Trip dates | `startDate`, `endDate` (endDate nullable) | `start_date`, `end_date`, **both required on create**; no `start <= end` check | always send both (P-09 adds the check) |
| Trip styles | `travelStyles[]`, `lookingFor[]` | `travel_type[]`, `looking_for[]` (both **required** on create) | rename; send `[]`-notation |
| Trip description | optional | `description` **required** | send `""`? No: `z.string()` accepts `""` but Mongoose `required` rejects `""` → 400. Require it in the UI |
| Trip public | `isPublic` | `is_public` | rename |
| Trip cover | `coverPhoto` (file or url) | multipart `image` → `cover_image`, **required by the model** (create without an image → 400 `Validation Error`). URLs aren't accepted | require an image in the UI |
| Match filters | `livingIn, travellingTo, minAge, maxAge, dateFrom, dateTo, interests (csv), languages (csv)` | `living_address, traveling_address, minAge (≥18), maxAge (≤100), startDate, endDate, interests, languages`. **CSV is NOT split**: send repeated `interests=Beach&interests=Cafes` | rename + repeat params |
| Match deck size | paginated | **max 5 cards**, no pagination; only users with an **active trip** appear | refetch when the deck runs out |
| Report | `{reportedUserId, reason, details, alsoBlock}` | ❌ | §3.5.4 |
| Message type | `text \| image \| file` | `text \| image \| document \| zoom-link` | map `file` → `document` |
| Message attachment | `attachment` | `image` (≤3 jpg/png) and/or `doc` (≤3 pdf) | rename |
| Places category | `Beach, Cafes, Coworking…` | `type` = `cafe \| restaurant \| hotel` (**required**) | map chips → type + `search` text |
| Places amenities | free | `wifi, work_spot, outdoor, seaview, vegan, solo, accessible, pet_friendly` (csv OK here) | map |
| Places price | `Any, €, €€, €€€` | `any` or `1..4` (csv OK); labels returned as `$…$$$$` | map `€`→`1`, `€€`→`2`, `€€€`→`3`; display your own currency symbol |
| Places min rating | `minRating` | `rating` (0–5) | rename |
| Places sort | `nearest`, `topRated` | `nearest`, `top_rated` | rename |
| Profile | `dateOfBirth, about` | `date_of_birth, bio` | rename |
| Privacy | `locationVisibility: exact\|approximate\|hide` | `location_visibility`: `"Show exact city"` \| `"Show approximate location only"` \| `"Hide current location"` (**full strings**) | map |
| Privacy | `showAge, showTrips, allowSuggestions, allowInvitations` | `show_my_age, show_up_coming_trips, allow_match_suggestions, allow_all_events_invitations` | rename |
| Notif. settings | `all, matches, messages, events, offersAndUpdates` | `notifications_settings.{all_notifications, matches, messages, events, offer_and_updates}` | rename. Backend does **not** enforce the master/child sync rule; the client must send the full object (see P-03 note) |
| Profile photos | min 2 / max 6; index 0 = avatar | onboarding: `gallery` 2–6 (min 2 enforced). Avatar = separate `image` field, default `https://i.ibb.co/z5YHLV9/profile.png`. Onboarding does **not** set `image = gallery[0]` | P-02 sets it. Until then, the client should also send `image` via the profile PATCH |
| IDs | `id` | `_id` everywhere (no `id` virtual), except Place items, which have both `_id` and `id` | map `_id` |
| Timestamps | — | `createdAt`, `updatedAt` (ISO 8601 UTC), plus `__v` | — |

### 2.3 Missing backend endpoints (summary; boilerplate in §3.5)

| # | Endpoint (proposed) | Priority |
| :- | :--- | :--- |
| M-1 | `POST /auth/resend-otp` | High |
| M-2 | `GET /user/friends`, `DELETE /user/friends/:userId` | High |
| M-3 | `POST /user/block/:id`, `DELETE /user/block/:id`, `GET /user/blocked` | High (safety app) |
| M-4 | `POST /report` | High (safety app) |
| M-5 | `DELETE /user/me` `{password}` | High (App Store requirement) |
| M-6 | `POST /event/leave/:id`, `DELETE /event/:id/attendees/:userId` | Medium |
| M-7 | `POST /event/bookmark/:id` (toggle), `GET /event/bookmarks` | Medium |
| M-8 | `POST /place/:id/reviews`, `GET /place/:id/reviews` | Low (or drop the feature) |
| M-9 | Mount `/notification` (one line, P-13) | High |
| M-10 | `GET /friends/suggested` | Low (use `/user/recent-travelers`) |
| M-11 | `POST /auth/refresh-token` | Not needed while TTL = 350 d |

---

## 3. Required Backend Patches & Error Handling Enhancements

### 3.0 Severity overview

| ID | Severity | Issue | File(s) |
| :- | :- | :--- | :--- |
| **P-01** | 🔴 Critical | **Path traversal in `/files/:folder/:file`.** `GET /files/%2e%2e/.env` returns the server `.env` (DB URL, JWT secret, Stripe keys). **Verified with an isolated reproduction.** | `src/helpers/fileStreamingHelper.ts` |
| **P-02** | 🔴 Critical | `POST /user/complete-onboarding/:id` is **unauthenticated** and returns a valid `accessToken` for **any user ID**, so anyone can take over any account. It also overwrites name/gallery/interests | `user.route.ts`, `user.controller.ts`, `user.service.ts`, `auth.service.ts` |
| **P-03** | 🔴 Critical | `PATCH /user/profile` with a JSON body (no `data` field) skips validation. Privilege escalation (`"role":"SUPER_ADMIN"`), `"verified":true`, and `"password":"x"` stored **in plaintext** (bypasses the bcrypt pre-save hook). With `data`: `location_visibility` is required, `languages`/`interests` are silently stripped, and toggles reset to `true` because of `.default(true)` | `user.route.ts`, `user.validation.ts`, `user.service.ts` |
| **P-04** | 🟠 High | `POST /user` passes the raw body to `User.create`: `{"verified":true}` skips email verification. The duplicate-email check is case-sensitive (the model lowercases on save) → `E11000` 500 | `user.service.ts`, `user.validation.ts` |
| **P-05** | 🟠 High | `validateRequest` discards Zod output (no stripping, no coercion, no transforms), so mass-assignment is possible on trip/event (`total_joined`, `status`…) | `validateRequest.ts` |
| **P-06** | 🟠 High | `auth`: a non-`Bearer` header hangs the request; invalid JWT → 500; deleted users keep access | `auth.ts` |
| **P-07** | 🟠 High | Global error handler: CastError/E11000/MulterError/JsonWebTokenError/malformed JSON → 500 | `globalErrorHandler.ts` |
| **P-08** | 🟠 High | No upload size limit; `gallery` accepts any MIME | `fileUploadHandler.ts` |
| **P-09** | 🟠 High | IDOR: any user can update/delete **any** trip or event. Trip update skips re-geocoding; no date-order check | `trip.*`, `event.*` |
| **P-10** | 🟠 High | IDOR: any user can read any chat's messages (`GET /message/:chatId` also marks them seen), post into any chat, or delete any chat. "Chat not found" → 500 | `chat.service.ts`, `message.*` |
| **P-11** | 🟡 Medium | Multipart boolean/array helpers (required by P-05); event `meeting_point`, category enum | new `src/shared/zodHelpers.ts`, trip/event validation |
| **P-12** | 🟡 Medium | Unverified-account response is `400` + `success:true`, and the controller then double-sends (`ERR_HTTP_HEADERS_SENT` logged) | `auth.helper.ts`, `user.controller.ts`, `auth.controller.ts` |
| **P-13** | 🟡 Medium | Notification routes not mounted | `src/routes/index.ts` |
| **P-14** | 🟡 Medium | `POST /subscription/demo` lets any user grant themselves a paid subscription for free (no env guard). `GET /subscription/details/:id` is IDOR | `subscription.*` |
| **P-15** | 🟡 Medium | Socket.IO: no auth. `io.emit` broadcasts **every** message & notification to **every** connected client (anyone can listen to `getMessage::<chatId>`) | `socketHelper.ts`, `message.service.ts`, `notificationHelper.ts` |
| **P-16** | 🟡 Medium | `POST /api/v1/upload/chunk`: unauthenticated, no multer (`req.file` undefined → uncaught TypeError → **process crash** in dev), path traversal via `originalname` | `app.ts` |
| **P-17** | 🟢 Low | Add `statusCode` to the success envelope (contract consistency) | `sendResponse.ts` |
| **P-18** | 🟢 Low | Login returns no user object | `auth.service.ts` |
| **P-19** | 🟢 Low | Privacy: `email` of other users is exposed via trip/event populates; `show_my_age`/`allow_match_suggestions` are not enforced in the match deck; blocked users are not excluded | various |
| **P-20** | 🟢 Low | `QueryBuilder.filter()` forwards raw query objects into Mongo: `?status=deleted` overrides the base filter, and `?category[$ne]=x` injects operators | `QueryBuilder.ts` |
| P-21 | 🟢 Low | Misc: match-action lacks a self-check and returns no data; a mutual connect sends both a "match" and a "request" notification; `receiver: []` notifications are created with no recipients; `JoinEvent` pre-save increments `total_joined` before the unique-index check; age calc is year-only; OTP is `Math.random` | various |

---

### P-01 🔴 Path traversal in file streaming

**Repro (verified):** `curl --path-as-is "http://HOST:5002/files/%2e%2e/.env"` → 200 with `.env` contents. Express decodes `%2e%2e` → `..` in `req.params`, and `path.join(cwd,'uploads','..','.env')` = `cwd/.env`. **Rotate `JWT_SECRET`, DB credentials and Stripe keys if any build has been reachable from an untrusted network.**

`src/helpers/fileStreamingHelper.ts`, replace the path resolution at the top of the handler:

```ts
const UPLOAD_ROOT = path.resolve(process.cwd(), 'uploads');
const ALLOWED_FOLDERS = new Set(['image', 'media', 'doc', 'gallery']);

export const fileStreamHandler = async (req: Request, res: Response) => {
  try {
    const { folder, file } = req.params;

    if (!ALLOWED_FOLDERS.has(folder) || !file || file !== path.basename(file)) {
      return res.status(400).json({ success: false, message: 'Invalid file path', errorMessages: [] });
    }

    const filePath = path.resolve(UPLOAD_ROOT, folder, file);
    if (!filePath.startsWith(UPLOAD_ROOT + path.sep)) {
      return res.status(400).json({ success: false, message: 'Invalid file path', errorMessages: [] });
    }

    if (!fs.existsSync(filePath) || !fs.statSync(filePath).isFile()) {
      return res.status(404).json({ success: false, message: 'File not found', errorMessages: [] });
    }
    // ... keep the rest of the existing streaming logic unchanged (stat / HEAD / Range)
```

### P-02 🔴 Secure onboarding (account takeover)

Flow after the patch: `POST /user` → `POST /auth/verify-email` (now returns `accessToken`) → `POST /user/complete-onboarding` with `Authorization: Bearer <accessToken>`.

`src/app/modules/auth/auth.service.ts`, the unverified branch of `verifyEmailToDB`:

```ts
  if (!isExistUser.verified) {
    await User.findOneAndUpdate(
      { _id: isExistUser._id },
      { verified: true, authentication: { oneTimeCode: null, expireAt: null } }
    );
    const accessToken = jwtHelper.createToken(
      { id: isExistUser._id, role: isExistUser.role, email: isExistUser.email },
      config.jwt.jwt_secret as Secret,
      config.jwt.jwt_expire_in as string
    );
    data = {
      email: isExistUser.email,
      _id: isExistUser._id,
      accessToken,
      is_onboarding_completed: isExistUser.is_onboarding_completed,
    };
    message = 'Email verify successfully';
  }
```

`src/app/modules/user/user.route.ts`:

```ts
router.post(
  ['/complete-onboarding', '/complete-onboarding/:id'],
  auth(USER_ROLES.USER),
  fileUploadHandler([{ name: 'gallery', maxCount: 6, type: ['image/jpeg', 'image/png', 'image/jpg'] }]),
  validateRequest(UserValidation.completeOnboardingZodSchema),
  UserController.completeOnboarding
);
```

`src/app/modules/user/user.controller.ts` (`completeOnboarding`): ignore the URL param and use the token:

```ts
  if (req.params.id && req.params.id !== req.user.id) {
    throw new ApiError(StatusCodes.FORBIDDEN, 'You can only complete your own onboarding');
  }
  const result = await UserService.completeOnboardingToDB(req.user.id, payload);
```

`src/app/modules/user/user.service.ts` (`completeOnboardingToDB`): make the first photo the avatar:

```ts
  const updateDoc = await User.findOneAndUpdate(
    { _id: id },
    {
      name: payload.name,
      interests: payload.interests,
      travel_styles: payload.travel_styles ?? [],
      gallery: payload.gallery,
      image: payload.gallery[0],
      is_onboarding_completed: true,
    },
    { new: true }
  );
```

`user.validation.ts`:

```ts
const completeOnboardingZodSchema = z.object({
  body: z.object({
    name: z.string({ required_error: 'Name is required' }).trim().min(1),
    interests: zStringArray,              // from P-11
    travel_styles: zStringArray.optional(),
  }),
});
```

Add `travel_styles?: string[]` to `IUser` and `ICompleteOnboarding`, and to the user schema: `travel_styles: { type: [String], default: [] },`.

### P-03 🔴 Profile update: validation, mass assignment, plaintext password

`src/app/modules/user/user.validation.ts`, replace `updateUserZodSchema`. No defaults; `.strict()` rejects `role`, `email`, `password`, `verified`, etc. with a 400:

```ts
const updateUserZodSchema = z
  .object({
    name: z.string().trim().min(1).optional(),
    contact: z.string().optional(),
    city: z.string().optional(),
    country: z.string().optional(),
    bio: z.string().max(1000).optional(),
    date_of_birth: z.coerce.date().optional(),
    interests: z.array(z.string()).optional(),
    languages: z.array(z.string()).optional(),
    travel_styles: z.array(z.string()).optional(),
    location_visibility: z.nativeEnum(LOCATION_VISIBILITY).optional(),
    show_my_age: z.boolean().optional(),
    show_up_coming_trips: z.boolean().optional(),
    allow_match_suggestions: z.boolean().optional(),
    allow_all_events_invitations: z.boolean().optional(),
    notifications_settings: z
      .object({
        all_notifications: z.boolean().optional(),
        matches: z.boolean().optional(),
        messages: z.boolean().optional(),
        events: z.boolean().optional(),
        offer_and_updates: z.boolean().optional(),
      })
      .strict()
      .optional(),
  })
  .strict();
```

`src/app/modules/user/user.route.ts`: validate **both** JSON and multipart bodies:

```ts
  .patch(
    auth(USER_ROLES.SUPER_ADMIN, USER_ROLES.ADMIN, USER_ROLES.USER),
    fileUploadHandler([
      { name: 'image', maxCount: 1, type: ['image/jpeg', 'image/png', 'image/jpg'] },
      { name: 'gallery', maxCount: 6, type: ['image/jpeg', 'image/png', 'image/jpg'] },
    ]),
    (req: Request, res: Response, next: NextFunction) => {
      try {
        const raw = typeof req.body?.data === 'string' ? JSON.parse(req.body.data) : req.body ?? {};
        req.body = UserValidation.updateUserZodSchema.parse(raw);
        return UserController.updateProfile(req, res, next);
      } catch (err) {
        return next(err);
      }
    }
  );
```

`src/app/modules/user/user.controller.ts` (`updateProfile`): don't send `undefined` image/gallery keys, and spread the validated body first:

```ts
    const data: Record<string, unknown> = { ...req.body };
    const image = getSingleFilePath(req.files, 'image');
    const gallery = getMultipleFilesPath(req.files, 'gallery');
    if (image) data.image = image;
    if (gallery?.length) data.gallery = gallery;
```

`src/app/modules/user/user.service.ts` (`updateProfileToDB`): partial nested update + correct age:

```ts
  if (payload.date_of_birth) {
    const dob = new Date(payload.date_of_birth);
    const now = new Date();
    let age = now.getFullYear() - dob.getFullYear();
    const m = now.getMonth() - dob.getMonth();
    if (m < 0 || (m === 0 && now.getDate() < dob.getDate())) age--;
    if (age < 18) throw new ApiError(StatusCodes.BAD_REQUEST, 'You must be at least 18 years old');
    payload.age = age;
  }

  const update: Record<string, unknown> = { ...payload };
  if (payload.notifications_settings) {
    for (const [k, v] of Object.entries(payload.notifications_settings)) {
      update[`notifications_settings.${k}`] = v;
    }
    delete update.notifications_settings;
  }
  // ...geocode block unchanged...
  const updateDoc = await User.findOneAndUpdate({ _id: id }, { $set: update }, { new: true });
```

> **Contract after P-03:** `PATCH /user/profile` accepts either `application/json` (validated) or `multipart/form-data` with `data` = JSON string + `image` + `gallery`. Partial updates are safe. Unknown keys → 400 `Unrecognized key(s) in object: 'role'`.

### P-04 🟠 Registration hardening + 409 on duplicate

`user.validation.ts`:

```ts
const createUserZodSchema = z.object({
  body: z.object({
    email: z.string({ required_error: 'Email is required' }).trim().toLowerCase().email('Invalid email address'),
    password: z.string({ required_error: 'Password is required' }).min(8, 'Password must be at least 8 characters'),
    name: z.string().trim().min(1).optional(),
  }),
});
```

`user.service.ts` (`createUserToDB`): whitelist and use 409:

```ts
const createUserToDB = async (payload: Partial<IUser>, res: Response) => {
  const email = String(payload.email).trim().toLowerCase();
  const isExist = await User.findOne({ email });
  if (isExist) {
    if (isExist.status === 'delete') throw new ApiError(StatusCodes.FORBIDDEN, 'This account has been deactivated.');
    if (!isExist.verified) return await AuthHelper.unverifiedAccountHandle(email, res);
    throw new ApiError(StatusCodes.CONFLICT, 'Email already exist!');
  }
  const createUser = await User.create({
    email,
    password: payload.password,
    name: payload.name,
    role: USER_ROLES.USER,
  });
  // ...rest unchanged
```

Also in `user.model.ts` pre-save: `throw new ApiError(StatusCodes.CONFLICT, 'Email already exist!')`, and **only run the check/hash on new docs or a modified password**:

```ts
userSchema.pre('save', async function (next) {
  if (this.isNew) {
    const isExist = await User.findOne({ email: this.email });
    if (isExist) throw new ApiError(StatusCodes.CONFLICT, 'Email already exist!');
  }
  if (this.isModified('password')) {
    this.password = await bcrypt.hash(this.password, Number(config.bcrypt_salt_rounds));
  }
  next();
});
```

Also lowercase emails in `createLoginZodSchema` / `createForgetPasswordZodSchema` / `createVerifyEmailZodSchema` (`.trim().toLowerCase()`). That only takes effect with P-05.

> Note: Mongoose `minlength: 8` on the *password* field currently echoes the raw password in the 400 error message (`Path \`password\` (\`abc\`) is shorter…`). The Zod `.min(8)` above catches it first.

### P-05 🟠 `validateRequest` must apply the parsed result

> ⚠️ **Ship together with P-11.** Today `z.coerce.boolean()` output is discarded and Mongoose casts `"false"` correctly. Once parsed output is written back, `z.coerce.boolean()` turns `"false"` into `true`.

`src/app/middlewares/validateRequest.ts`:

```ts
import { NextFunction, Request, Response } from 'express';
import { AnyZodObject } from 'zod';

const validateRequest =
  (schema: AnyZodObject) =>
  async (req: Request, res: Response, next: NextFunction) => {
    try {
      const parsed = await schema.parseAsync({
        body: req.body,
        params: req.params,
        query: req.query,
        cookies: req.cookies,
      });
      // Only body is written back (stripped + coerced). Query/params stay raw to avoid side effects.
      if (parsed && 'body' in parsed && parsed.body !== undefined) {
        req.body = parsed.body;
      }
      next();
    } catch (error) {
      next(error);
    }
  };

export default validateRequest;
```

Audit after enabling: every body key a controller reads must be declared in its schema (verified for auth, user, trip, event, message, deal, plan, subscription, disclaimer; the `name` key was missing on `createUserZodSchema` and is added in P-04).

### P-06 🟠 Auth middleware

`src/app/middlewares/auth.ts` (full replacement):

```ts
import { NextFunction, Request, Response } from 'express';
import { StatusCodes } from 'http-status-codes';
import { Secret } from 'jsonwebtoken';
import config from '../../config';
import ApiError from '../../errors/ApiError';
import { jwtHelper } from '../../helpers/jwtHelper';
import { User } from '../modules/user/user.model';

const auth =
  (...roles: string[]) =>
  async (req: Request, res: Response, next: NextFunction) => {
    try {
      const header = req.headers.authorization;
      if (!header || !header.startsWith('Bearer ')) {
        throw new ApiError(StatusCodes.UNAUTHORIZED, 'You are not authorized');
      }
      const token = header.slice(7).trim();
      if (!token || token === 'null' || token === 'undefined') {
        throw new ApiError(StatusCodes.UNAUTHORIZED, 'You are not authorized');
      }

      const decoded = jwtHelper.verifyToken(token, config.jwt.jwt_secret as Secret);

      const user = await User.findById(decoded.id).select('status role').lean();
      if (!user || user.status === 'delete') {
        throw new ApiError(StatusCodes.UNAUTHORIZED, 'Account not found or deactivated');
      }

      req.user = decoded;

      if (roles.length && !roles.includes(user.role)) {
        throw new ApiError(StatusCodes.FORBIDDEN, "You don't have permission to access this api");
      }
      next();
    } catch (error) {
      next(error);
    }
  };

export default auth;
```

### P-07 🟠 Global error handler

`src/app/middlewares/globalErrorHandler.ts` (full replacement):

```ts
import { ErrorRequestHandler } from 'express';
import { StatusCodes } from 'http-status-codes';
import multer from 'multer';
import config from '../../config';
import ApiError from '../../errors/ApiError';
import handleValidationError from '../../errors/handleValidationError';
import handleZodError from '../../errors/handleZodError';
import { errorLogger } from '../../shared/logger';
import { IErrorMessage } from '../../types/errors.types';
import { unlinkUnuseFile } from '../../helpers/unlinkUnuseFile';

const globalErrorHandler: ErrorRequestHandler = (error, req, res, next) => {
  config.node_env === 'development' ? console.log(error) : errorLogger.error(error);
  if (req.files) unlinkUnuseFile(req.files as any);
  if (res.headersSent) return next(error);

  let statusCode: number = StatusCodes.INTERNAL_SERVER_ERROR;
  let message = 'Something went wrong';
  let errorMessages: IErrorMessage[] = [];

  if (error?.name === 'ZodError') {
    ({ statusCode, message, errorMessages } = handleZodError(error));
  } else if (error?.name === 'ValidationError') {
    ({ statusCode, message, errorMessages } = handleValidationError(error));
  } else if (error?.name === 'CastError') {
    statusCode = StatusCodes.BAD_REQUEST;
    message = `Invalid ${error.path}: ${error.value}`;
    errorMessages = [{ path: error.path, message }];
  } else if (error?.code === 11000) {
    const fields = Object.keys(error.keyValue || {});
    statusCode = StatusCodes.CONFLICT;
    message = `${fields.join(', ') || 'Resource'} already exists`;
    errorMessages = fields.map(f => ({ path: f, message: `${f} already exists` }));
  } else if (error?.name === 'TokenExpiredError') {
    statusCode = StatusCodes.UNAUTHORIZED;
    message = 'Session Expired';
    errorMessages = [{ path: '', message: 'Your session has expired. Please log in again to continue.' }];
  } else if (error?.name === 'JsonWebTokenError' || error?.name === 'NotBeforeError') {
    statusCode = StatusCodes.UNAUTHORIZED;
    message = 'Invalid token';
    errorMessages = [{ path: '', message: 'Invalid token. Please log in again.' }];
  } else if (error instanceof multer.MulterError) {
    statusCode = error.code === 'LIMIT_FILE_SIZE' ? StatusCodes.REQUEST_TOO_LONG : StatusCodes.BAD_REQUEST;
    message =
      error.code === 'LIMIT_UNEXPECTED_FILE'
        ? `Unexpected file field or too many files: ${error.field}`
        : error.message;
    errorMessages = [{ path: error.field || '', message }];
  } else if (error instanceof SyntaxError && 'body' in error) {
    statusCode = StatusCodes.BAD_REQUEST;
    message = 'Malformed JSON body';
    errorMessages = [{ path: '', message }];
  } else if (error instanceof ApiError) {
    statusCode = error.statusCode;
    message = error.message;
    errorMessages = error.message ? [{ path: '', message: error.message }] : [];
  } else if (error instanceof Error) {
    message = config.node_env === 'production' ? 'Something went wrong' : error.message;
    errorMessages = [{ path: '', message }];
  }

  res.status(statusCode).json({
    success: false,
    statusCode,
    message,
    errorMessages,
    stack: config.node_env !== 'production' ? error?.stack : undefined,
  });
};

export default globalErrorHandler;
```

### P-08 🟠 Upload limits

`src/app/middlewares/fileUploadHandler.ts`: in the custom-field merge, default to images instead of `*`, and add limits:

```ts
      fileTypeArray.push({
        name: el.name,
        type: el.type?.length ? el.type : ['image/jpeg', 'image/png', 'image/jpg'],
        maxCount: el.maxCount ?? 3,
      });
  // ...
  return multer({
    storage,
    fileFilter,
    limits: { fileSize: 10 * 1024 * 1024, files: 12, fields: 50 },
  }).fields(/* unchanged */);
```

Also sanitize the stored filename (strip everything but `[a-z0-9-_]`):

```ts
      const base = path.basename(file.originalname, ext).toLowerCase().replace(/[^a-z0-9-_]+/g, '-').slice(0, 60);
      cb(null, `${base}-${Date.now()}${ext.toLowerCase()}`);
```

### P-09 🟠 Ownership checks on trips & events

`trip.controller.ts`: pass the user:

```ts
const result = await TripServices.updateTripToDB(id, req.user.id, tripData);
// ...
const result = await TripServices.deleteTripFromDB(id, req.user.id);
```

`trip.service.ts`:

```ts
const updateTripToDB = async (id: string, userId: string, payload: Partial<ITrip>) => {
  const trip = await Trip.findOne({ _id: id, user: userId });
  if (!trip) throw new ApiError(StatusCodes.NOT_FOUND, 'Trip not found');

  const start = payload.start_date ?? trip.start_date;
  const end = payload.end_date ?? trip.end_date;
  if (start && end && new Date(start) > new Date(end)) {
    throw new ApiError(StatusCodes.BAD_REQUEST, 'Start date cannot be after end date');
  }
  if (payload.cover_image && trip.cover_image) unlinkFile(trip.cover_image);

  Object.assign(trip, payload);
  await trip.save(); // triggers the geocoding pre-save hook
  return trip;
};

const deleteTripFromDB = async (id: string, userId: string) => {
  const trip = await Trip.findOneAndDelete({ _id: id, user: userId });
  if (!trip) throw new ApiError(StatusCodes.NOT_FOUND, 'Trip not found');
  return trip;
};
```

Add to `createTripZodSchema` (body):

```ts
}).refine(b => !b.start_date || !b.end_date || b.start_date <= b.end_date, {
  message: 'Start date cannot be after end date', path: ['start_date'],
}),
```

Also fix `search(['title','description'])` → `search(['name','description','city','country'])` in both trip list services (`title` doesn't exist on Trip).

`event.service.ts`:

```ts
const updateEvent = async (id: string, userId: string, payload: Partial<IEvent>) => {
  const event = await Event.findOne({ _id: id, author: userId, status: { $ne: 'deleted' } });
  if (!event) throw new ApiError(StatusCodes.NOT_FOUND, 'Event not found');
  if (payload.max_joiners && payload.max_joiners < event.total_joined) {
    throw new ApiError(StatusCodes.BAD_REQUEST, `Max joiners cannot be less than current attendees (${event.total_joined})`);
  }
  Object.assign(event, payload);
  await event.save(); // re-geocodes city/country
  return event;
};

const deleteEvent = async (id: string, userId: string) => {
  const event = await Event.findOneAndUpdate(
    { _id: id, author: userId, status: { $ne: 'deleted' } },
    { $set: { status: 'deleted' } },
    { new: true }
  );
  if (!event) throw new ApiError(StatusCodes.NOT_FOUND, 'Event not found');
  return event;
};
```

…and in `joinEvent`, reject deleted/past events and replace the pre-save counter with an atomic increment after a successful insert:

```ts
  if (!event || event.status === 'deleted') throw new ApiError(StatusCodes.NOT_FOUND, 'Event not found');
  if (String(event.author) === String(userId)) throw new ApiError(StatusCodes.BAD_REQUEST, 'You are the host of this event');
  if (event.date < new Date(new Date().setHours(0, 0, 0, 0))) throw new ApiError(StatusCodes.BAD_REQUEST, 'This event has already taken place');
```

In `event.model.ts`, delete `joinEventSchema.pre('save', …)` and, in `joinEvent`, after `JoinEvent.create`, run `await Event.updateOne({ _id: eventId }, { $inc: { total_joined: 1 } });`.

Update `event.controller.ts` to pass `req.user.id` to `updateEvent`/`deleteEvent`.

### P-10 🟠 Chat/message authorization

`src/app/modules/chat/chat.service.ts`, add and export:

```ts
import ApiError from '../../../errors/ApiError';
import { StatusCodes } from 'http-status-codes';

export const assertChatParticipant = async (chatId: string, userId: string) => {
  const chat = await Chat.findOne({ _id: chatId, participants: userId });
  if (!chat) throw new ApiError(StatusCodes.NOT_FOUND, 'Chat not found');
  return chat;
};
```

- `singleChatDetails`, `deleteChat`: call `await assertChatParticipant(chatId, user.id)` first and replace `throw new Error('Chat not found')` with the above.
- `MessageService.getMessageFromDB`: call `assertChatParticipant(id, user.id)` **before** the `updateMany` that marks messages as seen.
- `MessageService.sendMessageToDB`: `await assertChatParticipant(String(payload.chatId), String(payload.sender));` at the top. Also refuse sending if a `Block` exists for the chat.
- `ChatController.createChat`: reject `otherUser === user.id`, validate the ObjectId, and verify the other user exists.
- `message.routes.ts`: move `auth()` **before** `fileUploadHandler()` so unauthenticated uploads never hit disk.
- `MessageController.sendMessage`: return the saved message (`const msg = await MessageService.sendMessageToDB(payload); data: msg`) instead of echoing the request payload.

### P-11 🟡 Multipart-safe Zod helpers + event fields

New file `src/shared/zodHelpers.ts`:

```ts
import { z } from 'zod';

/** "true"/"false"/"1"/"0"/true/false → boolean. Plain z.coerce.boolean() turns "false" into true. */
export const zBooleanish = z.preprocess(v => {
  if (typeof v === 'string') {
    const s = v.trim().toLowerCase();
    if (s === 'true' || s === '1') return true;
    if (s === 'false' || s === '0') return false;
  }
  return v;
}, z.boolean());

/** Accepts ["a","b"], "a", "a,b" or '["a","b"]' (multipart-friendly). */
export const zStringArray = z.preprocess(v => {
  if (typeof v === 'string') {
    const s = v.trim();
    if (s.startsWith('[')) {
      try { const parsed = JSON.parse(s); if (Array.isArray(parsed)) return parsed; } catch { /* fallthrough */ }
    }
    return s ? s.split(',').map(x => x.trim()).filter(Boolean) : [];
  }
  return v;
}, z.array(z.string()));
```

`trip.validation.ts`: `is_public: zBooleanish`, `travel_type: zStringArray`, `looking_for: zStringArray` (and `.optional()` in update).

`event.validation.ts` (create; mirror with `.optional()` in update):

```ts
export const EVENT_CATEGORIES = ['COFFEE','BRUNCH','DINNER','BEACH','NIGHTLIFE','COWORKING','SIGHTSEEING','HIKING','SHOPPING','YOGA','WELLNESS','WINE','NETWORKING'] as const;

    category: z.preprocess(v => (typeof v === 'string' ? v.toUpperCase() : v), z.enum(EVENT_CATEGORIES)),
    meeting_point: z.string().trim().optional(),
    languages: zStringArray,
    min_age: z.coerce.number().int().min(18).max(100),
    max_age: z.union([z.literal('any'), z.coerce.number().int().min(18).max(100)]).optional(),
    is_paid: zBooleanish.optional(),
    open_to_join: zBooleanish.optional(),
```

`event.interface.ts` / `event.model.ts`: add `meeting_point?: string` / `meeting_point: { type: String, required: false }`.

### P-12 🟡 Unverified-account response

`src/app/modules/auth/auth.helper.ts`, change the response:

```ts
    response.status(403).json({
      success: false,
      statusCode: 403,
      code: 'ACCOUNT_NOT_VERIFIED',
      message: 'Account is not verified. Please check your email for verification code.',
      errorMessages: [{ path: 'email', message: 'Account is not verified' }],
      suggestRoute: '/api/v1/auth/verify-email',
      email,
    });
    return null;
```

In `UserController.createUser` and `AuthController.loginUser`, add `if (res.headersSent) return;` right after the service call (this stops the `ERR_HTTP_HEADERS_SENT` double-send).

### P-13 🟡 Mount notifications

`src/routes/index.ts`:

```ts
import { NotificationRoutes } from '../app/modules/notification/notification.routes';
// ...
  { path: '/notification', route: NotificationRoutes },
```

Also: in `notification.service.ts`, `updateNotificationToDB` should scope by `receiver: user.id`. In `notificationHelper.ts`, skip creation when `receiver` is an empty array (trip/event creation currently writes recipient-less docs).

### P-14 🟡 Subscription

`subscription.service.ts` (`demoSubscriptionForTest`), first line:

```ts
  if (config.node_env === 'production') throw new ApiError(StatusCodes.NOT_FOUND, 'Not found');
```

`getSubscriptionDetailsById(id, user)`: for `USER` role, filter `{ _id: id, user: user.id }`.

### P-15 🟡 Socket.IO authentication & rooms

`src/helpers/socketHelper.ts`:

```ts
import colors from 'colors';
import { Server } from 'socket.io';
import { Secret } from 'jsonwebtoken';
import config from '../config';
import { jwtHelper } from './jwtHelper';
import { logger } from '../shared/logger';

const socket = (io: Server) => {
  io.use((socket, next) => {
    try {
      const raw = (socket.handshake.auth?.token as string) || (socket.handshake.headers.authorization as string) || '';
      const token = raw.startsWith('Bearer ') ? raw.slice(7) : raw;
      const user = jwtHelper.verifyToken(token, config.jwt.jwt_secret as Secret);
      socket.data.userId = String(user.id);
      next();
    } catch {
      next(new Error('Unauthorized'));
    }
  });

  io.on('connection', socket => {
    socket.join(`user:${socket.data.userId}`);
    logger.info(colors.blue(`User ${socket.data.userId} connected`));
    socket.on('disconnect', () => logger.info(colors.red(`User ${socket.data.userId} disconnected`)));
  });
};

export const socketHelper = { socket };
```

Then replace every `io.emit('<event>::<userId>', …)` with `io.to('user:<userId>').emit('<event>::<userId>', …)`. Keep the event names so clients don't break. For `getMessage::<chatId>`, emit to each participant's room: `chat.participants.forEach(p => io.to(`user:${p}`).emit(`getMessage::${chatId}`, msg))`.

Client contract after P-15: `IO.io(HOST, OptionBuilder().setTransports(['websocket']).setAuth({'token': accessToken}).build())`.

### P-16 🟡 Remove the broken chunk-upload endpoint

`src/app.ts`: delete `app.post('/api/v1/upload/chunk', handleChunkUpload);` and its import. The Flutter app doesn't use it. If it's needed later, re-add it with `auth()`, multer `single('chunk')`, and `path.basename(originalname)`.

### P-17 🟢 `statusCode` in the success envelope

`src/shared/sendResponse.ts`:

```ts
  const resData = {
    success: data.success,
    statusCode: data.statusCode,
    message: data.message,
    pagination: data.pagination,
    data: data.data,
  };
```

### P-18 🟢 Login returns the user

`auth.service.ts` (`loginUserFromDB`), return:

```ts
  return {
    accessToken: createToken,
    role: isExistUser.role,
    user: {
      _id: isExistUser._id,
      name: isExistUser.name ?? null,
      email: isExistUser.email,
      image: isExistUser.image,
      is_onboarding_completed: isExistUser.is_onboarding_completed,
    },
  };
```

Also: `verifyEmailToDB` should use `Number(oneTimeCode)` and the Zod schema `z.coerce.number()` so a string OTP is accepted.

### P-19 🟢 Privacy hardening (recommended for a solo-female-travel app)

- Replace populate selects `'name email image'` with `'name image'` in `trip.service.ts` (`getTripByIdFromDB`, `discoverTripsFromDB`) and `event.service.ts` (all `joined_users`, `join-members`, `author`).
- `getMatchUsersFromDB`: add `allow_match_suggestions: { $ne: false }` to `userMatchQuery`; project `age` only when `show_my_age !== false` (`$cond`); exclude blocked users both ways (after M-3); exclude self in the user `$match` too.
- `getSingleUserDetailsFromDB`: respect `show_my_age`, `show_up_coming_trips`, `location_visibility`.

### P-20 🟢 Query filter sanitization

`src/app/builder/QueryBuilder.ts` (`filter`):

```ts
  filter(excludeFieldss: string[] = []) {
    const queryObj: Record<string, unknown> = { ...this.query };
    const excludeFields = ['searchTerm', 'sort', 'page', 'limit', 'fields', 'pageToken', ...excludeFieldss];
    excludeFields.forEach(el => delete queryObj[el]);
    for (const key of Object.keys(queryObj)) {
      const v = queryObj[key];
      if (v === undefined || v === '' || key.startsWith('$') || (typeof v === 'object' && v !== null)) {
        delete queryObj[key];
      }
    }
    this.modelQuery = this.modelQuery.find(queryObj as FilterQuery<T>);
    return this;
  }
```

And in event/trip lists, pass `['status', 'author', 'user']` as `excludeFieldss` so clients can't override base filters.

### 3.5 Missing Backend Endpoints: boilerplate

#### 3.5.1 M-1 `POST /auth/resend-otp`

```ts
// auth.validation.ts
const createResendOtpZodSchema = z.object({ body: z.object({ email: z.string().trim().toLowerCase().email() }) });

// auth.service.ts
const resendOtpToDB = async (email: string) => {
  const user = await User.findOne({ email });
  if (!user) throw new ApiError(StatusCodes.NOT_FOUND, "User doesn't exist!");
  const otp = generateOTP();
  await User.updateOne({ _id: user._id }, { $set: { authentication: { oneTimeCode: otp, expireAt: new Date(Date.now() + 3 * 60000), isResetPassword: false } } });
  const template = user.verified
    ? emailTemplate.resetPassword({ otp, email: user.email })
    : emailTemplate.createAccount({ otp, email: user.email, name: user.name });
  emailHelper.sendEmail(template);
  return { email: user.email, purpose: user.verified ? 'reset_password' : 'verify_email' };
};

// auth.controller.ts
const resendOtp = catchAsync(async (req, res) => {
  const result = await AuthService.resendOtpToDB(req.body.email);
  sendResponse(res, { success: true, statusCode: StatusCodes.OK, message: 'OTP sent to your email', data: result });
});

// auth.route.ts
router.post('/resend-otp', validateRequest(AuthValidation.createResendOtpZodSchema), AuthController.resendOtp);
```

Add a per-email cooldown (≥ 60 s, matching the client countdown) using Redis `SET otp:cooldown:<email> 1 EX 60 NX`.

#### 3.5.2 M-2 Friends list

```ts
// user.service.ts
const getFriendsFromDB = async (user: JwtPayload, query: Record<string, any>) => {
  const q = new QueryBuilder(Friends.find({ user: user.id }), query)
    .paginate().sort()
    .populate(['friend'], { friend: { name: 1, image: 1, age: 1, city: 1, country: 1 } });
  const [data, pagination] = await Promise.all([q.modelQuery.lean(), q.getPaginationInfo()]);
  return { data: data.map((f: any) => ({ ...f.friend, friends_since: f.createdAt })), pagination };
};

const removeFriendFromDB = async (user: JwtPayload, friendId: string) => {
  await Friends.deleteMany({ $or: [{ user: user.id, friend: friendId }, { user: friendId, friend: user.id }] });
  return null;
};

// user.route.ts
router.get('/friends', auth(USER_ROLES.USER), UserController.getFriends);
router.delete('/friends/:id', auth(USER_ROLES.USER), UserController.removeFriend);
```

Also add a unique index to `friendsSchema` (`{ user: 1, friend: 1 }, { unique: true }`) and `await` the `Friends.create` calls in `acceptOrRejectConnectionRequests` / `createMatchActionToDB` (they're currently fire-and-forget).

#### 3.5.3 M-3 Block / unblock / blocked list

```ts
// user.model.ts
const userBlockSchema = new Schema({
  blocker: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  blocked: { type: Schema.Types.ObjectId, ref: 'User', required: true },
}, { timestamps: true });
userBlockSchema.index({ blocker: 1, blocked: 1 }, { unique: true });
export const UserBlock = model('UserBlock', userBlockSchema);

// user.service.ts
const blockUserToDB = async (user: JwtPayload, targetId: string) => {
  if (user.id === targetId) throw new ApiError(StatusCodes.BAD_REQUEST, 'You cannot block yourself');
  if (!(await User.exists({ _id: targetId }))) throw new ApiError(StatusCodes.NOT_FOUND, "User doesn't exist!");
  await UserBlock.updateOne({ blocker: user.id, blocked: targetId }, { $setOnInsert: { blocker: user.id, blocked: targetId } }, { upsert: true });
  await Friends.deleteMany({ $or: [{ user: user.id, friend: targetId }, { user: targetId, friend: user.id }] });
  await MatchAction.updateMany({ $or: [{ user: user.id, match_user: targetId }, { user: targetId, match_user: user.id }], status: 'pending' }, { $set: { status: 'rejected' } });
  return null;
};
const unblockUserToDB = async (user: JwtPayload, targetId: string) => { await UserBlock.deleteOne({ blocker: user.id, blocked: targetId }); return null; };
const getBlockedUsersFromDB = async (user: JwtPayload, query: Record<string, any>) => {
  const q = new QueryBuilder(UserBlock.find({ blocker: user.id }), query).paginate().sort()
    .populate(['blocked'], { blocked: { name: 1, image: 1 } });
  const [data, pagination] = await Promise.all([q.modelQuery.lean(), q.getPaginationInfo()]);
  return { data: data.map((b: any) => ({ ...b.blocked, blocked_at: b.createdAt })), pagination };
};

// user.route.ts
router.post('/block/:id', auth(USER_ROLES.USER), UserController.blockUser);
router.delete('/block/:id', auth(USER_ROLES.USER), UserController.unblockUser);
router.get('/blocked', auth(USER_ROLES.USER), UserController.getBlockedUsers);
```

Enforcement points: exclude `UserBlock` pairs in `getMatchUsersFromDB`, `getRecentTravelersFromDB`, `ChatService.createChatToDB` and `sendMessageToDB`.

#### 3.5.4 M-4 Report user (`POST /report`)

```ts
// src/app/modules/report/report.model.ts
const reportSchema = new Schema({
  reporter: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  reported_user: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  reason: { type: String, required: true },
  details: { type: String, default: '' },
  status: { type: String, enum: ['open', 'reviewing', 'resolved', 'dismissed'], default: 'open' },
}, { timestamps: true });
export const Report = model('Report', reportSchema);

// report.validation.ts
const createReportZodSchema = z.object({ body: z.object({
  reported_user: z.string().refine(Types.ObjectId.isValid, 'Invalid user id'),
  reason: z.string().trim().min(1),
  details: z.string().max(2000).optional(),
  also_block: z.boolean().optional(),
}) });

// report.service.ts
const createReportToDB = async (user: JwtPayload, body: any) => {
  if (body.reported_user === user.id) throw new ApiError(StatusCodes.BAD_REQUEST, 'You cannot report yourself');
  const report = await Report.create({ reporter: user.id, reported_user: body.reported_user, reason: body.reason, details: body.details });
  if (body.also_block) await UserService.blockUserToDB(user, body.reported_user);
  await sendNotificationsAdmin({ title: 'New user report', message: body.reason, isRead: false, filePath: 'other', referenceId: report._id } as any);
  return report;
};

// routes/index.ts → { path: '/report', route: ReportRoutes }
router.post('/', auth(USER_ROLES.USER), validateRequest(ReportValidation.createReportZodSchema), ReportController.createReport);
```

#### 3.5.5 M-5 Delete account (`DELETE /user/me`)

```ts
// user.validation.ts
const deleteAccountZodSchema = z.object({ body: z.object({ password: z.string({ required_error: 'Password is required' }) }) });

// user.service.ts
const deleteMyAccountFromDB = async (user: JwtPayload, password: string) => {
  const doc = await User.findById(user.id).select('+password');
  if (!doc) throw new ApiError(StatusCodes.NOT_FOUND, "User doesn't exist!");
  if (!(await User.isMatchPassword(password, doc.password))) throw new ApiError(StatusCodes.BAD_REQUEST, 'Password is incorrect');
  await Promise.all([
    User.updateOne({ _id: user.id }, { $set: { status: 'delete', email: `deleted+${user.id}@seluna.invalid`, name: 'Deleted user', image: null, gallery: [], bio: null } }),
    Trip.updateMany({ user: user.id }, { $set: { status: 'deleted', is_public: false } }),
    Event.updateMany({ author: user.id }, { $set: { status: 'deleted' } }),
    Friends.deleteMany({ $or: [{ user: user.id }, { friend: user.id }] }),
  ]);
  return null;
};

// user.route.ts  (declare BEFORE any '/:id' style routes)
router.delete('/me', auth(USER_ROLES.USER), validateRequest(UserValidation.deleteAccountZodSchema), UserController.deleteMyAccount);
```

> `DELETE` with a JSON body is supported by Dio (`dio.delete(path, data: {...})`) and Express.

#### 3.5.6 M-6 Leave event / kick attendee

```ts
// event.service.ts
const leaveEvent = async (eventId: string, userId: string) => {
  const removed = await JoinEvent.findOneAndDelete({ event: eventId, user: userId });
  if (!removed) throw new ApiError(StatusCodes.BAD_REQUEST, 'You have not joined this event');
  await Event.updateOne({ _id: eventId, total_joined: { $gt: 0 } }, { $inc: { total_joined: -1 } });
  return null;
};
const kickAttendee = async (eventId: string, hostId: string, attendeeId: string) => {
  const event = await Event.findOne({ _id: eventId, author: hostId });
  if (!event) throw new ApiError(StatusCodes.NOT_FOUND, 'Event not found');
  await leaveEvent(eventId, attendeeId);
  await sendNotifications({ title: 'Removed from event', message: `You were removed from ${event.title}`, receiver: [new Types.ObjectId(attendeeId)], isRead: false, filePath: 'event', referenceId: event._id });
  return null;
};

// event.route.ts (before "/:id")
router.post('/leave/:id', auth(USER_ROLES.USER), EventController.leaveEvent);
router.delete('/:id/attendees/:userId', auth(USER_ROLES.USER), EventController.kickAttendee);
```

#### 3.5.7 M-7 Event bookmarks

```ts
// event.model.ts
const eventBookmarkSchema = new Schema({ event: { type: Schema.Types.ObjectId, ref: 'Event', required: true }, user: { type: Schema.Types.ObjectId, ref: 'User', required: true } }, { timestamps: true });
eventBookmarkSchema.index({ event: 1, user: 1 }, { unique: true });
export const EventBookmark = model('EventBookmark', eventBookmarkSchema);

// event.service.ts
const toggleBookmark = async (eventId: string, userId: string) => {
  const removed = await EventBookmark.findOneAndDelete({ event: eventId, user: userId });
  if (removed) return { is_bookmarked: false };
  if (!(await Event.exists({ _id: eventId, status: { $ne: 'deleted' } }))) throw new ApiError(StatusCodes.NOT_FOUND, 'Event not found');
  await EventBookmark.create({ event: eventId, user: userId });
  return { is_bookmarked: true };
};

// event.route.ts (before "/:id")
router.post('/bookmark/:id', auth(USER_ROLES.USER), EventController.toggleBookmark);
router.get('/bookmarks', auth(USER_ROLES.USER), EventController.getBookmarks);
```

Also add `is_bookmarked` to `getEventById` and the list responses.

#### 3.5.8 M-8 App-native place reviews (optional)

Places are proxied from Google, so app reviews need their own collection keyed by the Google `place_id`:

```ts
const placeReviewSchema = new Schema({
  place_id: { type: String, required: true, index: true },
  user: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  rating: { type: Number, min: 1, max: 5, required: true },
  comment: { type: String, default: '' },
  photos: { type: [String], default: [] },
}, { timestamps: true });
placeReviewSchema.index({ place_id: 1, user: 1 }, { unique: true });

// place.route.ts
router.post('/:id/reviews', auth(USER_ROLES.USER), fileUploadHandler(), validateRequest(PlaceValidations.createReviewZodSchema), PlaceController.createReview); // multipart: rating, comment, image ×3
router.get('/:id/reviews', auth(USER_ROLES.USER), PlaceController.getReviews);
```

---

## 4. Feature-by-Feature API Catalog

Conventions for every entry:
- Base `{BASE} = {HOST}/api/v1`. "Auth: USER" means `Authorization: Bearer <token>` with role `USER`; "Auth: any" means any role.
- Error statuses follow §1.5. Only endpoint-specific errors are listed.
- `ObjectId` = 24-char hex string.

Shared error examples:

```json
// 400 (Zod)
{ "success": false, "message": "Title is required", "errorMessages": [{ "path": "title", "message": "Title is required" }] }
// 401
{ "success": false, "message": "You are not authorized", "errorMessages": [{ "path": "", "message": "You are not authorized" }] }
// 403
{ "success": false, "message": "You don't have permission to access this api", "errorMessages": [{ "path": "", "message": "You don't have permission to access this api" }] }
// 404
{ "success": false, "message": "Event not found", "errorMessages": [{ "path": "", "message": "Event not found" }] }
```

### 4.1 Auth & Onboarding

#### 4.1.1 Register — `POST /user`
- **Auth:** No. **Content-Type:** `application/json`
- **Body:**

| name | type | required | validation | notes |
| :- | :- | :- | :- | :- |
| `email` | string | ✅ | Zod: string only (no format check). Stored lowercased | P-04 adds `.email()` + lowercase |
| `password` | string | ✅ | Mongoose `minlength: 8` (400 `Validation Error`) | |
| `name` | string | ❌ | not validated; passes through today | P-04 whitelists it |

```json
{ "email": "amelia@example.com", "password": "Sup3rSecret!" }
```
- **200** (sends a 4-digit OTP email, valid 3 min):
```json
{ "success": true, "message": "User created successfully", "data": { "email": "amelia@example.com" } }
```
- **Errors:** 400 `"Email already exist!"` (409 after P-04); 400 deactivated account; **400 + `success:true` + `suggestRoute`** if the email exists but is unverified (a new OTP is sent; 403 after P-12).

#### 4.1.2 Verify email / OTP — `POST /auth/verify-email`
- **Auth:** No. Used for **both** signup verification and forgot-password OTP.
- **Body:**

| name | type | required | validation |
| :- | :- | :- | :- |
| `email` | string | ✅ | |
| `oneTimeCode` | **number** (integer 1000–9999) | ✅ | `z.number()`, so a string `"1234"` → 400 `Expected number, received string` (accepted after P-18) |

```json
{ "email": "amelia@example.com", "oneTimeCode": 4821 }
```
- **200, signup (user not yet verified):**
```json
{ "success": true, "message": "Email verify successfully", "data": { "email": "amelia@example.com", "_id": "6650f1c2a9d3e4b5c6d7e8f9" } }
```
**[changes after P-02]** → `data` also contains `accessToken` and `is_onboarding_completed`.
- **200, password reset (user already verified):** `data` is the **reset token string** (valid 5 min):
```json
{ "success": true, "message": "Verification Successful: Please securely store and utilize this code for reset password", "data": "a3f9c1e0b7d24c5e9f..." }
```
- **Errors (all 400):** `"User doesn't exist!"`, `"You provided wrong otp"`, `"Otp already expired, Please try again"`.

#### 4.1.3 Complete onboarding (profile wizard) — `POST /user/complete-onboarding/:id`
- **Auth:** ❌ none today (**P-02 requires `Bearer`**). `:id` = the `_id` from verify-email.
- **Content-Type:** `multipart/form-data`

| name | type | required | validation |
| :- | :- | :- | :- |
| `name` | text | ✅ | string |
| `interests[]` | text (repeat) | ✅ | `z.array(z.string())`; use `[]` notation |
| `gallery` | file ×2–6 | ✅ | min 2 (400 `"At least 2 images are required"`), max 6 (500 → 400 after P-07); any MIME today, jpeg/png after P-08 |
| `travel_styles[]` | text (repeat) | ❌ | **ignored today**; stored after P-02/P-03 |

- **200:**
```json
{ "success": true, "message": "Onboarding completed successfully", "data": { "accessToken": "eyJhbGciOiJIUzI1NiIs...", "role": "USER" } }
```
- The avatar (`image`) is **not** set from `gallery[0]` until P-02.

#### 4.1.4 Login — `POST /auth/login`
- **Auth:** No. **Body:** `{ "email": string ✅, "password": string ✅ }`. Email lookup is **case-sensitive** against the lowercased DB value: the client must `.trim().toLowerCase()`.
- **200:**
```json
{ "success": true, "message": "User logged in successfully.", "data": { "accessToken": "eyJhbGciOiJIUzI1NiIs...", "role": "USER" } }
```
**[changes after P-18]** → adds `data.user { _id, name, email, image, is_onboarding_completed }`.
- **Errors:** 400 `"User doesn't exist!"`, 400 `"Password is incorrect!"`, 400 deactivated, **400 + `success:true` unverified** (a new OTP is emailed → route to the OTP screen).
- After login: `GET /user/profile` → if `is_onboarding_completed == false`, route to the wizard.

#### 4.1.5 Forgot password — `POST /auth/forget-password`
- **Body:** `{ "email": "amelia@example.com" }` → emails a 4-digit OTP (3 min).
- **200:** `{ "success": true, "message": "Please check your email. We have sent you a one-time passcode (OTP)." }` (no `data`).
- **Errors:** 400 `"User doesn't exist!"`.
- Next: `POST /auth/verify-email` → reset token.

#### 4.1.6 Reset password — `POST /auth/reset-password`
- **Headers:** `Authorization: <resetToken>`, **raw, no `Bearer ` prefix** (the token from 4.1.2).
- **Body:** `{ "newPassword": string ✅, "confirmPassword": string ✅ }`. Must match; no Zod length rule (client enforces 8+).
- **200:** `{ "success": true, "message": "Your password has been successfully reset." }`
- **Errors:** 401 `"You are not authorized"` (bad token), 401 no reset permission, 400 `"Token expired, Please click again to the forget password"`, 400 mismatch.

#### 4.1.7 Change password — `POST /auth/change-password`
- **Auth:** USER or ADMIN. **Body:** `{ "currentPassword" ✅, "newPassword" ✅, "confirmPassword" ✅ }`.
- **200:** `{ "success": true, "message": "Your password has been successfully changed" }` (no `data`).
- **Errors (400):** `"Password is incorrect"`, `"Please give different password from current password"`, `"Password and Confirm password doesn't matched"`.

#### 4.1.8 Legal content — `GET /disclaimer?type=terms|privacy|community-guideline`
- **Auth:** No. **200:** `data` is an **HTML/text string** (`""` if not set):
```json
{ "success": true, "message": "Disclaimer fetched successfully", "data": "<h1>Terms of Service</h1>..." }
```

### 4.2 Events

**Event object** (as returned by `Event.create` / `findById`):
```json
{
  "_id": "6651a0b3c4d5e6f708192a3b",
  "title": "Sunset coffee in Alfama",
  "category": "COFFEE",
  "about": "Let's meet for coffee and a walk to the miradouro.",
  "date": "2026-12-05T00:00:00.000Z",
  "startTime": "10:00 AM",
  "endTime": "11:30 AM",
  "city": "Lisbon",
  "country": "Portugal",
  "location": { "type": "Point", "coordinates": [-9.1393366, 38.7222524] },
  "max_joiners": 8,
  "total_joined": 3,
  "languages": ["English", "Portuguese"],
  "min_age": 18,
  "max_age": "any",
  "is_paid": false,
  "open_to_join": true,
  "status": "active",
  "author": "6650f1c2a9d3e4b5c6d7e8f9",
  "cover_image": "/image/alfama-1732350000000.jpg",
  "createdAt": "2026-11-23T10:00:00.000Z",
  "updatedAt": "2026-11-23T10:00:00.000Z",
  "__v": 0
}
```
- `max_age`: `number | "any"`. `max_joiners`: `0` = unlimited. `cover_image`: optional (may be absent). `status`: `pending|active|deleted|completed`.
- List endpoints add `joined_users: [{ _id, name, email, image }]` (first 3).

#### 4.2.1 Discover tab — `GET /event/discover`
- **Auth:** USER. **Query:** `page`, `limit`, `sort` (default `-createdAt`), `searchTerm` (title/category/city/country, case-insensitive), any exact-match field e.g. `category=COFFEE`, `city=Lisbon`. **Omit `category` for ALL.**
- Returns non-deleted events the user hasn't joined (**includes past events and the user's own**).
- **200:** `{ success, message: "Events fetched successfully", pagination, data: Event[] (with joined_users) }`

#### 4.2.2 Going tab — `GET /event/going`
- **Auth:** USER. **Query:** `page`, `limit`, `sort`. (`searchTerm` has no effect.)
- **200:** `data: Event[]` where `author` is **populated** `{ _id, name, email, image }` + `joined_users`.

#### 4.2.3 My events tab — `GET /event`
- **Auth:** USER. Same query as Discover. Returns events where `author == me` and `status != deleted`.

#### 4.2.4 Event details — `GET /event/:id`
- **Auth:** USER. **200:** Event with `author` populated `{_id,name,email,image}`, plus `joined_users` (3) and `is_joined: boolean`.
- **Errors:** 404 `"Event not found"`; invalid id → 500 (400 after P-07). Deleted events are still returned (check `status`).

#### 4.2.5 Create event — `POST /event`
- **Auth:** USER. **Content-Type:** `multipart/form-data` (or JSON without a cover).

| name | type | required | validation |
| :- | :- | :- | :- |
| `title` | string | ✅ | |
| `category` | string | ✅ | free string today; send UPPERCASE enum. Enum enforced after P-11 |
| `about` | string | ✅ | (client `description`) |
| `date` | `YYYY-MM-DD` | ✅ | `z.coerce.date()` |
| `startTime` | string | ✅ | e.g. `"10:00 AM"` |
| `endTime` | string | ✅ | |
| `city` | string | ✅ | geocoded via Google |
| `country` | string | ✅ | |
| `max_joiners` | int | ✅ | `0` = unlimited |
| `languages[]` | string[] | ✅ | `[]` notation |
| `min_age` | int | ✅ | |
| `max_age` | int \| `"any"` | ❌ | default `"any"`, **not null** |
| `is_paid` | `"true"/"false"` | ❌ | default false |
| `open_to_join` | `"true"/"false"` | ❌ | default true |
| `meeting_point` | string | ❌ | **ignored until P-11** |
| `image` | file (jpeg/png) | ❌ | cover → `cover_image` |

Multipart example:
```
title=Sunset coffee in Alfama
category=COFFEE
about=Let's meet for coffee...
date=2026-12-05
startTime=10:00 AM
endTime=11:30 AM
city=Lisbon
country=Portugal
max_joiners=8
languages[]=English
languages[]=Portuguese
min_age=18
max_age=any
is_paid=false
open_to_join=true
image=@cover.jpg
```
- **201:** `{ success: true, message: "Event created successfully", data: Event }`

#### 4.2.6 Update event — `PATCH /event/:id`
- **Auth:** USER (**ownership not checked until P-09**). Same fields as create, all optional. **Method is PATCH, not PUT.**
- **200:** `{ message: "Event updated successfully", data: Event }`. 404 if missing.

#### 4.2.7 Delete event — `DELETE /event/:id`
- **Auth:** USER (ownership after P-09). Soft delete (`status: "deleted"`). **200:** `data: Event`.

#### 4.2.8 Join event — `POST /event/join/:id`
- **Auth:** USER. No body.
- **200:** `{ message: "Event joined successfully", data: { _id, event: Event, user: User, createdAt, updatedAt } }`. Both are populated in full; the client only needs `data.event._id`.
- **Errors (400):** `"You have already joined this event"`, `"Event is full, you can't join this event"`, `"Event is not open to join, you can't join this event"`; 404 `"Event not found"`.

#### 4.2.9 Attendees (Who's coming) — `GET /event/join-members/:id`
- **Auth:** USER. **Query:** `page`, `limit`.
- **200:** `{ message: "Event joined successfully", pagination, data: [{ "_id": "...", "name": "Sofia", "email": "sofia@example.com", "image": "/gallery/s-1.jpg" }] }`
- The host is **not** included unless they joined.

#### 4.2.10 Popular events (home) — `GET /user/popular-events`
- **Auth:** USER. **Query:** `page` (≥1), `limit` (1–50).
- **200:** `data: [{ _id, title, category, city, country, date, startTime, cover_image, total_joined, max_joiners, going_users: [{_id,name,image}] }]`, sorted by `total_joined` desc then date, future events only.

#### 4.2.11 Missing: leave, kick, bookmark → §3.5.6 / §3.5.7.

### 4.3 Trips

**Trip object:**
```json
{
  "_id": "6652b1c4d5e6f7081920a3b4",
  "name": "Trip to Lisbon",
  "description": "Looking for café buddies and a day trip to Sintra.",
  "cover_image": "/image/lisbon-1732350000000.jpg",
  "is_public": true,
  "user": "6650f1c2a9d3e4b5c6d7e8f9",
  "city": "Lisbon",
  "country": "Portugal",
  "start_date": "2026-12-01T00:00:00.000Z",
  "end_date": "2026-12-10T00:00:00.000Z",
  "travel_type": ["City Breaks", "Wellness"],
  "looking_for": ["Travel buddy", "Dinner companions"],
  "status": "active",
  "location": { "type": "Point", "coordinates": [-9.1393366, 38.7222524] },
  "createdAt": "2026-11-23T10:00:00.000Z",
  "updatedAt": "2026-11-23T10:00:00.000Z",
  "__v": 0
}
```

#### 4.3.1 My trips — `GET /trip`
- **Auth:** USER. **Query:** `page`, `limit`, `sort`, exact filters (e.g. `status=active`). `searchTerm` is currently ineffective (searches a non-existent `title`; fixed in P-09).
- **200:** `{ message: "Trips fetched successfully", pagination, data: Trip[] }` (`user` not populated).

#### 4.3.2 Discover trips — `GET /trip/discover`
- **Auth:** USER. Same query. Returns all `is_public=true, status=active` trips, **including the caller's own**, with `user` populated `{ _id, name, email, image }`. No date-overlap filter. The client can filter with `start_date`/`end_date` exact match only; overlap needs a backend change.

#### 4.3.3 Trip details — `GET /trip/:id`
- **Auth:** USER. **200:** Trip with `user` populated `{_id,name,email,image}`. 404 `"Trip not found"`.

#### 4.3.4 Create trip — `POST /trip`
- **Auth:** USER. **Content-Type:** `multipart/form-data` (the cover is **required** by the model).

| name | type | required | validation |
| :- | :- | :- | :- |
| `name` | string | ✅ | client default `"Trip to <city>"` |
| `description` | string | ✅ | non-empty (Mongoose required) |
| `start_date` | `YYYY-MM-DD` | ✅ | |
| `end_date` | `YYYY-MM-DD` | ✅ | `start <= end` only after P-09 |
| `city` | string | ✅ | geocoded |
| `country` | string | ✅ | |
| `travel_type[]` | string[] | ✅ | may be empty only via JSON; in multipart send ≥1 or `travel_type[]=` |
| `looking_for[]` | string[] | ✅ | same |
| `is_public` | `"true"/"false"` | ✅ | |
| `image` | file | ✅ (model) | → `cover_image`; missing → 400 `Validation Error` (`cover_image`) |

- **201:** `{ message: "Trip created successfully", data: Trip }` with `user` populated `{ _id, name, email }`.

#### 4.3.5 Update trip — `PUT /trip/:id`
- **Auth:** USER (ownership after P-09). All fields optional; `image` optional. Location is **not** re-geocoded on update until P-09.
- **200:** `{ message: "Trip updated successfully", data: Trip | null }`. A missing id currently returns `data: null` with 200 (404 after P-09).

#### 4.3.6 Delete trip — `DELETE /trip/:id`
- **Auth:** USER (ownership after P-09). **Hard delete.** **200:** `data: Trip | null`.

#### 4.3.7 Home feed (trip-derived)

| Route | Auth | Query | `data` item shape |
| :- | :- | :- | :- |
| `GET /user/recommended-places` | USER | `page`, `limit≤50` | `{ _id (tripId), city, country, cover_image, travelling_soon: int, location: { lat, lng } }` |
| `GET /user/trending-destinations` | USER | same | same |
| `GET /user/recent-travelers` | USER | same | `{ _id (userId), name, image, from_city, from_country, to_city, to_country, trip_id, start_date, end_date, createdAt }` |

All return top-level `pagination: { page, limit, total, totalPage }`.

### 4.4 Match & Discovery Deck

#### 4.4.1 Card deck — `GET /user/match-users`
- **Auth:** USER.
- **Query:**

| name | type | notes |
| :- | :- | :- |
| `minAge` | int ≥18 | |
| `maxAge` | int ≤100 | `minAge <= maxAge` |
| `interests` | string, repeatable | `interests=Beach&interests=Cafes` (**CSV not split**) |
| `languages` | string, repeatable | same |
| `startDate` / `endDate` | `YYYY-MM-DD` | trip `start_date >= startDate`, `end_date <= endDate` |
| `traveling_address` | string | geocoded; trips within 50 km |
| `living_address` | string | geocoded; users within 50 km of their profile location |

- **Behaviour:** returns **at most 5** users who have an *active* trip (not yours), whom you haven't acted on. No pagination.
- **200:**
```json
{ "success": true, "message": "Match users retrieved successfully", "data": [
  { "_id": "6650f9...", "name": "Sofia", "age": 27, "city": "Berlin", "country": "Germany",
    "interests": ["Cafes", "Yoga"], "languages": ["English", "German"], "image": "/gallery/sofia-1.jpg",
    "bio": "Coffee & sunsets", "traveling_country": "Portugal", "traveling_city": "Lisbon" }
] }
```

#### 4.4.2 Profile card details — `GET /user/details/:id`
- **Auth:** USER. **200:**
```json
{ "success": true, "message": "User details retrieved successfully", "data": {
  "user": { "_id": "...", "name": "Sofia", "age": 27, "city": "Berlin", "country": "Germany", "interests": [], "languages": [], "image": "...", "bio": "...", "gallery": ["/gallery/s-1.jpg", "/gallery/s-2.jpg"] },
  "upcomingTrip": { "_id": "...", "name": "Trip to Lisbon", "start_date": "...", "end_date": "...", "city": "Lisbon", "country": "Portugal" }
} }
```
`upcomingTrip` may be `null`.

#### 4.4.3 Swipe (connect / pass) — `POST /user/match-action/:userId`
- **Auth:** USER. **Body:** `{ "type": "Connect" | "Pass" }` (case-sensitive).
- **200:** `{ "success": true, "message": "Match action created successfully" }`. **No `data`.**
- On `Connect`, if the other user already connected with you, both become friends and both get a "You got a new match!" notification. The client can't tell from the response; listen for the `get-notification::<myId>` socket event or refetch friends.
- **Errors:** 400 `"Match action already exist!"`, 400 `"Invalid id"`.

#### 4.4.4 Report / block → missing (§3.5.3, §3.5.4).

### 4.5 Direct Messaging & Chat

#### 4.5.1 Open/create a 1:1 chat — `POST /chat/:otherUserId`
- **Auth:** any. Idempotent: returns the existing chat if there is one. `:otherUserId = "admin-chat"` creates a support chat.
- **200:** `{ "message": "Create Chat Successfully", "data": { "_id": "...", "participants": ["<me>", "<other>"], "status": "active", "isAdminChat": false, "delete_form": [], "blockedBy": [], "createdAt": "...", "updatedAt": "..." } }`

#### 4.5.2 Chat list — `GET /chat`
- **Auth:** any. **Query:** `page`, `limit`, `searchTerm` (matches the other participant's name, applied after pagination).
- **200:**
```json
{ "success": true, "message": "Chat Retrieve Successfully", "pagination": { "total": 3, "limit": 10, "page": 1, "totalPage": 1 },
  "data": [ {
    "_id": "6653...", "status": "active",
    "participants": { "_id": "6650f9...", "name": "Sofia", "image": "/gallery/s-1.jpg" },
    "lastMessage": { "_id": "...", "text": "See you at 10!", "sender": "6650f9...", "createdAt": "..." },
    "unreadMessageCount": 2, "is_blocked": false, "is_blocked_by_you": false
  } ] }
```
`participants` is a **single object** (the other user), not an array. `lastMessage` may be `null`.

#### 4.5.3 Chat details — `GET /chat/:id`
Same shape as a list item, without `unreadMessageCount`. Not found → 500 today (404 after P-10).

#### 4.5.4 Unread total — `GET /chat/unread-counts` → `data: 5` (integer).

#### 4.5.5 Delete chat (for me) — `DELETE /chat/:id` → `{ "success": true, "message": "Chat Deleted Successfully" }`.

#### 4.5.6 Message history — `GET /message/:chatId`
- **Auth:** any (participant check after P-10). Marks all messages as seen by the caller. **Query:** `page`, `limit`, `sort` (default `-createdAt`, **newest first**).
- **200: pagination is nested inside `data`:**
```json
{ "success": true, "message": "Message Retrieve Successfully", "data": {
  "pagination": { "total": 57, "limit": 20, "page": 1, "totalPage": 3 },
  "messages": [ {
    "_id": "...", "chatId": "6653...", "sender": "6650f1...", "text": "Hi!", "image": [], "docs": [],
    "type": "text", "seenBy": ["6650f9..."], "seen": true, "createdAt": "...", "updatedAt": "...", "__v": 0
  } ]
} }
```
`seen` = the other participant has seen it.

#### 4.5.7 Send message — `POST /message`
- **Auth:** any. **Content-Type:** `multipart/form-data` (or JSON for text-only).

| name | type | required | validation |
| :- | :- | :- | :- |
| `chatId` | ObjectId | ✅ | |
| `type` | `text \| image \| document \| zoom-link` | ✅ | |
| `text` | string | ❌ | |
| `image` | file ×≤3 | ❌ | jpeg/png/jpg |
| `doc` | file ×≤3 | ❌ | pdf |

- **200:** `data` currently **echoes the request** (`{chatId, type, text, image: [paths], docs: [paths], sender}`, with no `_id`/`createdAt`). Use the socket event for the canonical message. P-10 returns the saved doc.

#### 4.5.8 Real-time (Socket.IO): server → client only

| Event name | Payload | When |
| :- | :- | :- |
| `getMessage::<chatId>` | Message document | any message in that chat |
| `chatList::<userId>` | Message document | a chat involving you got a message |
| `get-notification::<userId>` | Notification document | a new notification for you |

- There are **no client → server events** (`chat:send_message` doesn't exist). Send messages via REST.
- Today the socket requires no auth and events are broadcast to every client. After P-15, connect with `auth: { token }`; the event names stay the same.

### 4.6 Friends & Connection Requests

#### 4.6.1 Incoming requests — `GET /user/connection-requests`
- **Auth:** USER. **Query:** `page`, `limit`.
- **200:**
```json
{ "success": true, "message": "Connection requests retrieved successfully", "pagination": { "total": 1, "limit": 10, "page": 1, "totalPage": 1 },
  "data": [ { "_id": "<requestId>", "user": { "_id": "...", "name": "Sofia", "image": "...", "age": 27, "city": "Berlin", "country": "Germany" } } ] }
```

#### 4.6.2 Accept / decline — `PATCH /user/connection-requests/:requestId`
- **Body:** `{ "status": "accepted" | "rejected" }`.
- **200:** `{ "message": "Connection request accepted successfully" | "Connection request rejected successfully", "data": MatchAction }`. `MatchAction = { _id, user, match_user, type: "Connect", status, createdAt, updatedAt }`.
- **Errors (400):** `"Invalid request!"`, `"You are not authorized to do this!"`, `"You are already connected!"`.

#### 4.6.3 Friends list / suggested → missing (§3.5.2). For suggestions, use `GET /user/recent-travelers` (§4.3.7).

### 4.7 Explore & Curated Places (Google Places proxy)

#### 4.7.1 Filter metadata — `GET /place/filters`
- **Auth:** USER. **200 `data`:**
```json
{ "types": [{ "key": "cafe", "label": "Cafes" }, { "key": "restaurant", "label": "Restaurants" }, { "key": "hotel", "label": "Hotels" }],
  "amenities": [{ "key": "wifi", "label": "Wi-Fi" }, { "key": "work_spot", "label": "Work spot" }, { "key": "outdoor", "label": "Outdoor" }, { "key": "seaview", "label": "Seaview" }, { "key": "vegan", "label": "Vegan" }, { "key": "solo", "label": "Solo" }, { "key": "accessible", "label": "Accessible" }, { "key": "pet_friendly", "label": "Pet friendly" }],
  "price_levels": [{ "key": "any", "label": "Price Any" }, { "key": "1", "label": "$" }, { "key": "2", "label": "$$" }, { "key": "3", "label": "$$$" }, { "key": "4", "label": "$$$$" }],
  "ratings": [3, 3.5, 4, 4.5],
  "sort": [{ "key": "nearest", "label": "Nearest" }, { "key": "top_rated", "label": "Top-rated" }] }
```
**The Flutter UI should be driven by this endpoint.**

#### 4.7.2 Search — `GET /place`
- **Auth:** USER. **Query:**

| name | type | required | notes |
| :- | :- | :- | :- |
| `type` | `cafe\|restaurant\|hotel` | ✅ | 400 `"type is required (cafe, restaurant, hotel)"` |
| `lat`, `lng` | number | ⚠️ | falls back to the user's profile location; with neither coords nor `search` → 400 `"Provide coordinates (lat, lng) or a place name"` |
| `search` | string | ❌ | free text, e.g. `"coworking Lisbon"` |
| `radius` | int 100–50000 m | ❌ | default 5000 |
| `amenities` | CSV or repeated | ❌ | keys from filters |
| `price` | `any` or `1..4` (CSV ok) | ❌ | |
| `rating` | 0–5 | ❌ | min rating |
| `sort` | `nearest\|top_rated` | ❌ | default `nearest` if coords, else `top_rated` |
| `page`, `limit` | int, limit ≤20 | ❌ | pages within the current 20-result Google batch |
| `pageToken` | string | ❌ | the next Google batch (from `data.nextPageToken`) |

- **200:**
```json
{ "success": true, "message": "Places fetched successfully",
  "pagination": { "page": 1, "limit": 10, "total": 18, "totalPage": 2 },
  "data": {
    "places": [ {
      "_id": "ChIJN1t_tDeuEmsRUsoyG83frY4", "id": "ChIJN1t_tDeuEmsRUsoyG83frY4",
      "name": "Fábrica Coffee Roasters", "type": "cafe", "primary_type": "cafe",
      "address": "R. das Portas de Santo Antão 136, 1150-269 Lisboa, Portugal", "city": "Lisboa",
      "location": { "lat": 38.7169, "lng": -9.1399 }, "distance_km": 0.8,
      "rating": 4.6, "review_count": 2140, "price_level": "PRICE_LEVEL_MODERATE", "price_label": "$$",
      "image": "/api/v1/place/photo?name=places%2FChIJ...%2Fphotos%2FAX...&maxWidthPx=1200",
      "photos": [ { "name": "places/ChIJ.../photos/AX...", "url": "/api/v1/place/photo?...&maxWidthPx=1200", "thumbnail": "/api/v1/place/photo?...&maxWidthPx=400", "width": 4032, "height": 3024 } ],
      "amenities": { "wifi": true, "work_spot": null, "outdoor": true, "seaview": null, "vegan": true, "solo": null, "accessible": true, "pet_friendly": null },
      "facilities": ["Wi-Fi", "Outdoor", "Vegan", "Accessible"],
      "open_now": true, "google_maps_uri": "https://maps.google.com/?cid=..."
    } ],
    "nextPageToken": "AeJbb3d..."
  } }
```
Nullable: `distance_km`, `rating`, `price_level`, `price_label`, `image`, `open_now`, each `amenities.*` (tri-state `true|false|null`).

#### 4.7.3 Details — `GET /place/:placeId?lat=&lng=`
- **Auth:** USER. **200 `data`:** list item + `description?`, `phone?`, `website?`, `opening_hours: { open_now, weekday_text: string[], summary: string|null }`, `reviews: [{ author, author_photo?, rating?, text?, time?, relative_time? }]` (Google reviews, read-only).

#### 4.7.4 Photo — `GET /place/photo?name=&maxWidthPx=&maxHeightPx=`
- **No auth.** Responds with **302** to a Google CDN URL. `Image.network('$HOST$path')` follows the redirect.

#### 4.7.5 Deals / offers — `GET /deal`, `GET /deal/:id`
- **Auth:** any. Query: `page`, `limit`, `searchTerm`. **Item:** `{ _id, title, description, ref_url, image ("/image/..."), address, location, discount_percent?, coupon_code?, status, createdAt, updatedAt }`.

### 4.8 Profile

#### 4.8.1 Get profile — `GET /user/profile`
- **Auth:** USER or ADMIN.
- **200:**
```json
{ "success": true, "message": "Profile data retrieved successfully", "data": {
  "_id": "6650f1c2a9d3e4b5c6d7e8f9", "name": "Amelia", "role": "USER", "email": "amelia@example.com",
  "image": "https://i.ibb.co/z5YHLV9/profile.png",
  "gallery": ["/gallery/a1-1732350000000.jpg", "/gallery/a2-1732350000001.jpg"],
  "interests": ["Beach", "Cafes"], "languages": ["English"],
  "status": "active", "verified": true, "is_onboarding_completed": true,
  "age": 29, "date_of_birth": "1997-04-12T00:00:00.000Z", "bio": null,
  "city": "Lisbon", "country": "Portugal", "contact": null,
  "location": { "type": "Point", "coordinates": [-9.1393366, 38.7222524] },
  "location_visibility": "Show exact city",
  "show_my_age": true, "show_up_coming_trips": true, "allow_match_suggestions": true, "allow_all_events_invitations": true,
  "notifications_settings": { "all_notifications": true, "matches": true, "messages": true, "events": true, "offer_and_updates": true },
  "subscription": null,
  "createdAt": "...", "updatedAt": "...", "__v": 0
} }
```
- `subscription`: `null`/absent, or a populated Subscription `{ _id, name, price, startDate, endDate, status, user, plan, ... }`.
- `image`: an absolute URL (default) **or** a relative `/image/...`. `name`, `age`, `date_of_birth`, `bio`, `city`, `country`, `contact` are nullable.

#### 4.8.2 Update profile / preferences / privacy / notification settings — `PATCH /user/profile`
- **Auth:** any role.
- **Recommended client format (works today and after P-03):** `multipart/form-data` with:
  - `data`: **JSON string** containing the fields below
  - `image`: file ×1 (avatar), optional
  - `gallery`: file ×≤6, optional (**replaces** the whole gallery)
- **`data` JSON fields:**

| key | type | notes |
| :- | :- | :- |
| `name` | string | |
| `date_of_birth` | `YYYY-MM-DD` | server computes `age` |
| `city`, `country` | string | server geocodes → `location` |
| `bio` | string | (client `about`) |
| `contact` | string | |
| `location_visibility` | enum string | ⚠️ **REQUIRED today** whenever `data` is sent; send the current value. Optional after P-03 |
| `show_my_age`, `show_up_coming_trips`, `allow_match_suggestions`, `allow_all_events_invitations` | bool | ⚠️ today, omitted keys are **reset to `true`** (`show_my_age`, `show_up_coming_trips`); always send current values |
| `notifications_settings` | object | ⚠️ today **replaces the whole object** and omitted children default to `true`; always send all 5 keys |
| `languages`, `interests` | string[] | ⚠️ **silently dropped today** via `data` (fixed by P-03) |
| `travel_styles` | string[] | only after P-03 |

Example (privacy screen):
```
data={"location_visibility":"Show approximate location only","show_my_age":false,"show_up_coming_trips":true,"allow_match_suggestions":true,"allow_all_events_invitations":true}
```
- **200:** `{ "message": "Profile updated successfully", "data": <User as in 4.8.1, without populated subscription> }`
- **Error:** missing `location_visibility` in `data` → 400 `Required` (path `location_visibility`).

> ⚠️ Sending a plain JSON body (no `data`) **also works today but is unvalidated** (P-03 security hole). The Flutter agent must **not** rely on unvalidated JSON for fields like `languages`. Use the multipart `data` format and accept that `languages`/`interests` updates take effect only once P-03 is deployed.

#### 4.8.3 Notifications (after P-13) — `GET /notification`, `PATCH /notification`, `PATCH /notification/:id`
- **Today: 404.** After mounting:
- `GET /notification?page&limit&date=YYYY-MM-DD`:
```json
{ "success": true, "message": "Notification retrieved successfully", "pagination": { "total": 12, "limit": 10, "page": 1, "totalPage": 2 },
  "data": { "unreadCount": 3, "data": [ { "_id": "...", "title": "You got a new match!", "message": "You and Sofia have connected!", "receiver": ["..."], "filePath": "connect", "referenceId": "...", "readers": [], "isRead": false, "createdAt": "...", "updatedAt": "..." } ] } }
```
`filePath` enum (used as a type): `booking|payment|general|review|referral|newssletter|imagebanner|other|trip|event|connect`.
- `PATCH /notification` → marks all read. `PATCH /notification/:id` → marks one read (`data` = the updated doc or `null` if already read).

#### 4.8.4 Subscriptions & plans

| Route | Auth | Notes |
| :- | :- | :- |
| `GET /plan` | optional | `data: [{ _id, name, subtitle, price, features[], status, category: week\|month\|year, duration, priceId, paymentLink, productId }]` |
| `GET /subscription` | any | active subscription (`plan` populated) or `null` |
| `POST /subscription/stripe` `{planId}` | USER | `data` = Stripe Checkout URL (open in a browser / webview) |
| `POST /subscription/stripe/renew` | USER | `data` = Checkout URL |
| `GET /subscription/subscription-history` | any | paginated |
| `POST /subscription/demo` `{planId}` | USER | **dev only; disable in prod (P-14)** |

#### 4.8.5 Blocked users, delete account → missing (§3.5.3, §3.5.5).

---

## 5. Machine-Readable Flutter Code-Generation Metadata

### 5.1 Endpoint manifest (YAML)

```yaml
api:
  base_url: "${API_BASE_URL}"          # e.g. http://10.10.26.164:5002/api/v1
  files_base_url: "${API_HOST}/files"  # prefix for relative upload paths
  socket_url: "${API_HOST}"            # Socket.IO, path /socket.io
  auth_header: "Authorization: Bearer {accessToken}"
  timeouts_ms: { connect: 60000, receive: 60000 }
  envelope:
    success_keys: [success, message, data, pagination]   # statusCode only after P-17
    error_keys: [success, message, errorMessages, stack]  # errorMessages: [{path, message}]
    unverified_quirk: { http: 400, body_success: true, detect: "suggestRoute != null" }  # 403 after P-12

endpoints:
  # ---------- AUTH ----------
  - { id: register,          method: POST,   path: /user,                              auth: false, body: json,      model_in: RegisterRequest,       model_out: RegisterResponse }
  - { id: verifyEmail,       method: POST,   path: /auth/verify-email,                 auth: false, body: json,      model_in: VerifyOtpRequest,      model_out: "VerifyEmailData | String(resetToken)" }
  - { id: completeOnboarding,method: POST,   path: "/user/complete-onboarding/{userId}", auth: false_now_true_after_P02, body: multipart, files: { gallery: "2..6" }, fields: [name, "interests[]"], model_out: AuthTokenResponse }
  - { id: login,             method: POST,   path: /auth/login,                        auth: false, body: json,      model_in: LoginRequest,          model_out: AuthTokenResponse }
  - { id: forgetPassword,    method: POST,   path: /auth/forget-password,              auth: false, body: json,      fields: [email] }
  - { id: resetPassword,     method: POST,   path: /auth/reset-password,               auth: raw_reset_token_header, body: json, fields: [newPassword, confirmPassword] }
  - { id: changePassword,    method: POST,   path: /auth/change-password,              auth: true,  body: json,      fields: [currentPassword, newPassword, confirmPassword] }
  - { id: legal,             method: GET,    path: /disclaimer,                        auth: false, query: { type: "terms|privacy|community-guideline" }, model_out: String }
  # ---------- PROFILE ----------
  - { id: getProfile,        method: GET,    path: /user/profile,                      auth: true,  model_out: UserProfile }
  - { id: updateProfile,     method: PATCH,  path: /user/profile,                      auth: true,  body: multipart, fields: [data(json-string)], files: { image: 1, gallery: "0..6" }, model_out: UserProfile }
  - { id: userDetails,       method: GET,    path: "/user/details/{userId}",           auth: true,  model_out: UserDetails }
  # ---------- MATCH ----------
  - { id: matchDeck,         method: GET,    path: /user/match-users,                  auth: true,  query: [minAge, maxAge, "interests*", "languages*", startDate, endDate, traveling_address, living_address], model_out: "List<MatchCard>" }
  - { id: matchAction,       method: POST,   path: "/user/match-action/{userId}",      auth: true,  body: json, fields: { type: "Connect|Pass" } }
  - { id: connectionRequests,method: GET,    path: /user/connection-requests,          auth: true,  paginated: true, model_out: "List<ConnectionRequest>" }
  - { id: respondRequest,    method: PATCH,  path: "/user/connection-requests/{requestId}", auth: true, body: json, fields: { status: "accepted|rejected" } }
  # ---------- HOME ----------
  - { id: recommendedPlaces, method: GET,    path: /user/recommended-places,           auth: true,  paginated: true, model_out: "List<DestinationCard>" }
  - { id: trendingDest,      method: GET,    path: /user/trending-destinations,        auth: true,  paginated: true, model_out: "List<DestinationCard>" }
  - { id: popularEvents,     method: GET,    path: /user/popular-events,               auth: true,  paginated: true, model_out: "List<Event>" }
  - { id: recentTravelers,   method: GET,    path: /user/recent-travelers,             auth: true,  paginated: true, model_out: "List<RecentTraveler>" }
  # ---------- TRIPS ----------
  - { id: myTrips,           method: GET,    path: /trip,                              auth: true,  paginated: true, model_out: "List<Trip>" }
  - { id: discoverTrips,     method: GET,    path: /trip/discover,                     auth: true,  paginated: true, model_out: "List<Trip>" }
  - { id: tripById,          method: GET,    path: "/trip/{id}",                       auth: true,  model_out: Trip }
  - { id: createTrip,        method: POST,   path: /trip,                              auth: true,  body: multipart, files: { image: 1 }, model_in: TripUpsert, model_out: Trip }
  - { id: updateTrip,        method: PUT,    path: "/trip/{id}",                       auth: true,  body: multipart, files: { image: "0..1" }, model_in: TripUpsert, model_out: Trip }
  - { id: deleteTrip,        method: DELETE, path: "/trip/{id}",                       auth: true }
  # ---------- EVENTS ----------
  - { id: discoverEvents,    method: GET,    path: /event/discover,                    auth: true,  paginated: true, query: [searchTerm, category, city], model_out: "List<Event>" }
  - { id: goingEvents,       method: GET,    path: /event/going,                       auth: true,  paginated: true, model_out: "List<Event>" }
  - { id: myEvents,          method: GET,    path: /event,                             auth: true,  paginated: true, model_out: "List<Event>" }
  - { id: eventById,         method: GET,    path: "/event/{id}",                      auth: true,  model_out: Event }
  - { id: createEvent,       method: POST,   path: /event,                             auth: true,  body: multipart, files: { image: "0..1" }, model_in: EventUpsert, model_out: Event }
  - { id: updateEvent,       method: PATCH,  path: "/event/{id}",                      auth: true,  body: multipart, model_in: EventUpsert, model_out: Event }
  - { id: deleteEvent,       method: DELETE, path: "/event/{id}",                      auth: true }
  - { id: joinEvent,         method: POST,   path: "/event/join/{id}",                 auth: true }
  - { id: eventAttendees,    method: GET,    path: "/event/join-members/{id}",         auth: true,  paginated: true, model_out: "List<UserMini>" }
  # ---------- CHAT ----------
  - { id: openChat,          method: POST,   path: "/chat/{otherUserId}",              auth: true,  model_out: ChatRaw }
  - { id: chatList,          method: GET,    path: /chat,                              auth: true,  paginated: true, model_out: "List<ChatListItem>" }
  - { id: chatDetails,       method: GET,    path: "/chat/{id}",                       auth: true,  model_out: ChatListItem }
  - { id: unreadCount,       method: GET,    path: /chat/unread-counts,                auth: true,  model_out: int }
  - { id: deleteChat,        method: DELETE, path: "/chat/{id}",                       auth: true }
  - { id: messages,          method: GET,    path: "/message/{chatId}",                auth: true,  nested_pagination: true, model_out: MessagePage }
  - { id: sendMessage,       method: POST,   path: /message,                           auth: true,  body: multipart, fields: [chatId, type, text], files: { image: "0..3", doc: "0..3" } }
  # ---------- PLACES ----------
  - { id: placeFilters,      method: GET,    path: /place/filters,                     auth: true,  model_out: PlaceFilters }
  - { id: places,            method: GET,    path: /place,                             auth: true,  query: [type!, lat, lng, search, radius, amenities, price, rating, sort, page, limit, pageToken], model_out: PlaceListResult }
  - { id: placeById,         method: GET,    path: "/place/{placeId}",                 auth: true,  query: [lat, lng], model_out: PlaceDetails }
  - { id: deals,             method: GET,    path: /deal,                              auth: true,  paginated: true, model_out: "List<Deal>" }
  # ---------- NOTIFICATIONS (after P-13) ----------
  - { id: notifications,     method: GET,    path: /notification,                      auth: true,  available_after: P-13 }
  - { id: readAllNotif,      method: PATCH,  path: /notification,                      auth: true,  available_after: P-13 }
  - { id: readNotif,         method: PATCH,  path: "/notification/{id}",               auth: true,  available_after: P-13 }
  # ---------- SUBSCRIPTION ----------
  - { id: plans,             method: GET,    path: /plan,                              auth: optional }
  - { id: mySubscription,    method: GET,    path: /subscription,                      auth: true }
  - { id: checkout,          method: POST,   path: /subscription/stripe,               auth: true, body: json, fields: [planId], model_out: String(url) }

missing_endpoints_do_not_call_yet:
  - POST /auth/resend-otp
  - GET /user/friends
  - POST|DELETE /user/block/{id}, GET /user/blocked
  - POST /report
  - DELETE /user/me
  - POST /event/leave/{id}, DELETE /event/{id}/attendees/{userId}
  - POST /event/bookmark/{id}, GET /event/bookmarks
  - POST|GET /place/{id}/reviews

socket:
  client_emits: []
  server_events:
    - "getMessage::{chatId}"          # payload: Message
    - "chatList::{myUserId}"          # payload: Message
    - "get-notification::{myUserId}"  # payload: AppNotification
  auth_after_P15: "io(url, {auth: {token}})"

enum_maps:
  location_visibility:
    exact: "Show exact city"
    approximate: "Show approximate location only"
    hide: "Hide current location"
  message_type: { text: text, image: image, file: document }
  match_action: { connect: Connect, pass: Pass }
  request_status: { accept: accepted, decline: rejected }
  place_price: { Any: any, "€": "1", "€€": "2", "€€€": "3" }
  place_sort: { nearest: nearest, topRated: top_rated }
  event_category_all: "<omit param>"
```

### 5.2 Dart models (hand-written `fromJson`, no codegen needed)

```dart
// lib/core/network/api_envelope.dart
class Pagination {
  final int page, limit, total, totalPage;
  const Pagination({required this.page, required this.limit, required this.total, required this.totalPage});
  factory Pagination.fromJson(Map<String, dynamic> j) => Pagination(
        page: (j['page'] as num?)?.toInt() ?? 1,
        limit: (j['limit'] as num?)?.toInt() ?? 10,
        total: (j['total'] as num?)?.toInt() ?? 0,
        totalPage: (j['totalPage'] as num?)?.toInt() ?? 1,
      );
}

class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final Pagination? pagination;
  ApiResponse({required this.success, this.message, this.data, this.pagination});
  factory ApiResponse.fromJson(Map<String, dynamic> j, T Function(dynamic raw)? parse) => ApiResponse(
        success: j['success'] == true,
        message: j['message'] as String?,
        data: j.containsKey('data') && j['data'] != null && parse != null ? parse(j['data']) : null,
        pagination: j['pagination'] is Map ? Pagination.fromJson(j['pagination']) : null,
      );
}

class ApiFieldError {
  final String path; final String message;
  ApiFieldError(this.path, this.message);
  factory ApiFieldError.fromJson(Map<String, dynamic> j) => ApiFieldError('${j['path'] ?? ''}', '${j['message'] ?? ''}');
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final List<ApiFieldError> errors;
  final String? code;          // 'ACCOUNT_NOT_VERIFIED' after P-12
  final String? suggestRoute;  // unverified quirk
  final String? email;
  ApiException({required this.statusCode, required this.message, this.errors = const [], this.code, this.suggestRoute, this.email});

  bool get isUnverifiedAccount => code == 'ACCOUNT_NOT_VERIFIED' || suggestRoute != null;
  bool get isUnauthorized => statusCode == 401;

  /// Use in the Dio interceptor for ANY response (including 400 with success:true).
  factory ApiException.fromResponse(int status, dynamic body) {
    final j = body is Map<String, dynamic> ? body : <String, dynamic>{};
    return ApiException(
      statusCode: status,
      message: (j['message'] as String?) ?? 'Something went wrong',
      errors: ((j['errorMessages'] as List?) ?? const []).map((e) => ApiFieldError.fromJson(Map<String, dynamic>.from(e))).toList(),
      code: j['code'] as String?,
      suggestRoute: j['suggestRoute'] as String?,
      email: j['email'] as String?,
    );
  }
  String? fieldError(String field) => errors.where((e) => e.path == field).map((e) => e.message).firstOrNull;
}

// lib/core/network/media_url.dart
String? resolveMediaUrl(String? raw, {required String host}) {
  if (raw == null || raw.isEmpty) return null;
  if (raw.startsWith('http')) return raw;                 // default avatar / absolute
  if (raw.startsWith('/api/')) return '$host$raw';        // Google place photo proxy
  return '$host/files$raw';                               // '/image/x.jpg' -> host/files/image/x.jpg
}
```

```dart
// lib/data/models/auth_models.dart
class AuthTokenResponse {
  final String accessToken; final String role; final UserMini? user; // user after P-18
  AuthTokenResponse({required this.accessToken, required this.role, this.user});
  factory AuthTokenResponse.fromJson(Map<String, dynamic> j) => AuthTokenResponse(
        accessToken: j['accessToken'] as String,
        role: j['role'] as String? ?? 'USER',
        user: j['user'] is Map ? UserMini.fromJson(j['user']) : null,
      );
}

class VerifyEmailData { // signup branch; reset branch returns a plain String token
  final String id; final String email; final String? accessToken; // accessToken after P-02
  VerifyEmailData({required this.id, required this.email, this.accessToken});
  factory VerifyEmailData.fromJson(Map<String, dynamic> j) =>
      VerifyEmailData(id: j['_id'] as String, email: j['email'] as String, accessToken: j['accessToken'] as String?);
}
```

```dart
// lib/data/models/user_models.dart
class UserMini {
  final String id; final String? name; final String? image; final String? email;
  UserMini({required this.id, this.name, this.image, this.email});
  factory UserMini.fromJson(Map<String, dynamic> j) =>
      UserMini(id: j['_id'] as String, name: j['name'] as String?, image: j['image'] as String?, email: j['email'] as String?);
}

class NotificationSettings {
  final bool all, matches, messages, events, offerAndUpdates;
  NotificationSettings({this.all = true, this.matches = true, this.messages = true, this.events = true, this.offerAndUpdates = true});
  factory NotificationSettings.fromJson(Map<String, dynamic>? j) => NotificationSettings(
        all: j?['all_notifications'] ?? true, matches: j?['matches'] ?? true, messages: j?['messages'] ?? true,
        events: j?['events'] ?? true, offerAndUpdates: j?['offer_and_updates'] ?? true);
  Map<String, dynamic> toJson() => {
        'all_notifications': all, 'matches': matches, 'messages': messages, 'events': events, 'offer_and_updates': offerAndUpdates};
}

class UserProfile {
  final String id, email, role, image, locationVisibility;
  final String? name, bio, city, country, contact;
  final int? age; final DateTime? dateOfBirth;
  final List<String> gallery, interests, languages, travelStyles;
  final bool verified, isOnboardingCompleted, showMyAge, showUpcomingTrips, allowMatchSuggestions, allowAllEventsInvitations;
  final NotificationSettings notificationSettings;
  final Map<String, dynamic>? subscription;
  UserProfile({required this.id, required this.email, required this.role, required this.image, required this.locationVisibility,
      this.name, this.bio, this.city, this.country, this.contact, this.age, this.dateOfBirth,
      required this.gallery, required this.interests, required this.languages, required this.travelStyles,
      required this.verified, required this.isOnboardingCompleted, required this.showMyAge, required this.showUpcomingTrips,
      required this.allowMatchSuggestions, required this.allowAllEventsInvitations, required this.notificationSettings, this.subscription});
  static List<String> _ls(dynamic v) => (v as List?)?.map((e) => '$e').toList() ?? <String>[];
  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        id: j['_id'], email: j['email'], role: j['role'] ?? 'USER', image: j['image'] ?? '',
        locationVisibility: j['location_visibility'] ?? 'Show exact city',
        name: j['name'], bio: j['bio'], city: j['city'], country: j['country'], contact: j['contact'],
        age: (j['age'] as num?)?.toInt(), dateOfBirth: j['date_of_birth'] != null ? DateTime.parse(j['date_of_birth']) : null,
        gallery: _ls(j['gallery']), interests: _ls(j['interests']), languages: _ls(j['languages']), travelStyles: _ls(j['travel_styles']),
        verified: j['verified'] == true, isOnboardingCompleted: j['is_onboarding_completed'] == true,
        showMyAge: j['show_my_age'] ?? true, showUpcomingTrips: j['show_up_coming_trips'] ?? true,
        allowMatchSuggestions: j['allow_match_suggestions'] ?? true, allowAllEventsInvitations: j['allow_all_events_invitations'] ?? true,
        notificationSettings: NotificationSettings.fromJson(j['notifications_settings']),
        subscription: j['subscription'] is Map ? Map<String, dynamic>.from(j['subscription']) : null);

  /// Full privacy payload for PATCH /user/profile `data` (send ALL keys; see §4.8.2 warnings).
  Map<String, dynamic> privacyPayload() => {
        'location_visibility': locationVisibility, 'show_my_age': showMyAge, 'show_up_coming_trips': showUpcomingTrips,
        'allow_match_suggestions': allowMatchSuggestions, 'allow_all_events_invitations': allowAllEventsInvitations,
        'notifications_settings': notificationSettings.toJson()};
}

class MatchCard {
  final String id; final String? name, image, bio, city, country, travelingCity, travelingCountry; final int? age;
  final List<String> interests, languages;
  MatchCard({required this.id, this.name, this.image, this.bio, this.city, this.country, this.travelingCity, this.travelingCountry, this.age, required this.interests, required this.languages});
  factory MatchCard.fromJson(Map<String, dynamic> j) => MatchCard(
        id: j['_id'], name: j['name'], image: j['image'], bio: j['bio'], city: j['city'], country: j['country'],
        travelingCity: j['traveling_city'], travelingCountry: j['traveling_country'], age: (j['age'] as num?)?.toInt(),
        interests: UserProfile._ls(j['interests']), languages: UserProfile._ls(j['languages']));
}

class ConnectionRequest {
  final String id; final UserMini from; final int? age; final String? city, country;
  ConnectionRequest({required this.id, required this.from, this.age, this.city, this.country});
  factory ConnectionRequest.fromJson(Map<String, dynamic> j) {
    final u = Map<String, dynamic>.from(j['user']);
    return ConnectionRequest(id: j['_id'], from: UserMini.fromJson(u), age: (u['age'] as num?)?.toInt(), city: u['city'], country: u['country']);
  }
}
```

```dart
// lib/data/models/trip_event_models.dart
class Trip {
  final String id, name, description, city, country, status; final String? coverImage;
  final bool isPublic; final DateTime? startDate, endDate;
  final List<String> travelType, lookingFor;
  final String? userId; final UserMini? user; // user populated on discover/details
  Trip({required this.id, required this.name, required this.description, required this.city, required this.country, required this.status,
      this.coverImage, required this.isPublic, this.startDate, this.endDate, required this.travelType, required this.lookingFor, this.userId, this.user});
  factory Trip.fromJson(Map<String, dynamic> j) => Trip(
        id: j['_id'], name: j['name'] ?? '', description: j['description'] ?? '', city: j['city'] ?? '', country: j['country'] ?? '',
        status: j['status'] ?? 'active', coverImage: j['cover_image'], isPublic: j['is_public'] == true,
        startDate: j['start_date'] != null ? DateTime.parse(j['start_date']) : null,
        endDate: j['end_date'] != null ? DateTime.parse(j['end_date']) : null,
        travelType: UserProfile._ls(j['travel_type']), lookingFor: UserProfile._ls(j['looking_for']),
        userId: j['user'] is String ? j['user'] : null, user: j['user'] is Map ? UserMini.fromJson(j['user']) : null);
}

/// Multipart fields for POST /trip and PUT /trip/:id. Lists use `key[]`.
List<MapEntry<String, String>> tripFields({
  required String name, required String description, required String city, required String country,
  required String startDate, required String endDate, required List<String> travelType, required List<String> lookingFor, required bool isPublic,
}) => [
      MapEntry('name', name), MapEntry('description', description), MapEntry('city', city), MapEntry('country', country),
      MapEntry('start_date', startDate), MapEntry('end_date', endDate), MapEntry('is_public', '$isPublic'),
      ...travelType.map((v) => MapEntry('travel_type[]', v)), ...lookingFor.map((v) => MapEntry('looking_for[]', v)),
    ];

class Event {
  final String id, title, category, about, startTime, endTime, city, country, status;
  final DateTime date; final int maxJoiners, totalJoined, minAge; final Object maxAge; // int or "any"
  final List<String> languages; final bool isPaid, openToJoin; final String? coverImage, meetingPoint;
  final String? authorId; final UserMini? author; final List<UserMini> joinedUsers; final bool? isJoined;
  Event({required this.id, required this.title, required this.category, required this.about, required this.startTime, required this.endTime,
      required this.city, required this.country, required this.status, required this.date, required this.maxJoiners, required this.totalJoined,
      required this.minAge, required this.maxAge, required this.languages, required this.isPaid, required this.openToJoin,
      this.coverImage, this.meetingPoint, this.authorId, this.author, this.joinedUsers = const [], this.isJoined});
  factory Event.fromJson(Map<String, dynamic> j) => Event(
        id: j['_id'], title: j['title'] ?? '', category: j['category'] ?? '', about: j['about'] ?? '',
        startTime: j['startTime'] ?? '', endTime: j['endTime'] ?? '', city: j['city'] ?? '', country: j['country'] ?? '',
        status: j['status'] ?? 'active', date: DateTime.parse(j['date']),
        maxJoiners: (j['max_joiners'] as num?)?.toInt() ?? 0, totalJoined: (j['total_joined'] as num?)?.toInt() ?? 0,
        minAge: (j['min_age'] as num?)?.toInt() ?? 18, maxAge: j['max_age'] ?? 'any',
        languages: UserProfile._ls(j['languages']), isPaid: j['is_paid'] == true, openToJoin: j['open_to_join'] != false,
        coverImage: j['cover_image'], meetingPoint: j['meeting_point'],
        authorId: j['author'] is String ? j['author'] : null, author: j['author'] is Map ? UserMini.fromJson(j['author']) : null,
        joinedUsers: ((j['joined_users'] ?? j['going_users']) as List? ?? const []).map((e) => UserMini.fromJson(Map<String, dynamic>.from(e))).toList(),
        isJoined: j['is_joined'] as bool?);
}
```

```dart
// lib/data/models/chat_models.dart
class ChatListItem {
  final String id, status; final UserMini? other; final Message? lastMessage; final int unreadCount; final bool isBlocked, isBlockedByMe;
  ChatListItem({required this.id, required this.status, this.other, this.lastMessage, this.unreadCount = 0, this.isBlocked = false, this.isBlockedByMe = false});
  factory ChatListItem.fromJson(Map<String, dynamic> j) => ChatListItem(
        id: j['_id'], status: j['status'] ?? 'active',
        other: j['participants'] is Map ? UserMini.fromJson(j['participants']) : null,
        lastMessage: j['lastMessage'] is Map ? Message.fromJson(j['lastMessage']) : null,
        unreadCount: (j['unreadMessageCount'] as num?)?.toInt() ?? 0,
        isBlocked: j['is_blocked'] == true, isBlockedByMe: j['is_blocked_by_you'] == true);
}

class Message {
  final String id; final String? chatId, sender, text; final String type; // text|image|document|zoom-link
  final List<String> images, docs, seenBy; final bool seen; final DateTime? createdAt;
  Message({required this.id, this.chatId, this.sender, this.text, required this.type, this.images = const [], this.docs = const [], this.seenBy = const [], this.seen = false, this.createdAt});
  factory Message.fromJson(Map<String, dynamic> j) => Message(
        id: j['_id'] ?? '', chatId: j['chatId'], sender: j['sender'] is Map ? j['sender']['_id'] : j['sender'], text: j['text'],
        type: j['type'] ?? 'text', images: UserProfile._ls(j['image']), docs: UserProfile._ls(j['docs']), seenBy: UserProfile._ls(j['seenBy']),
        seen: j['seen'] == true, createdAt: j['createdAt'] != null ? DateTime.parse(j['createdAt']) : null);
}

class MessagePage { // GET /message/:chatId -> data: { pagination, messages }
  final Pagination pagination; final List<Message> messages;
  MessagePage(this.pagination, this.messages);
  factory MessagePage.fromJson(Map<String, dynamic> j) => MessagePage(
        Pagination.fromJson(j['pagination']), (j['messages'] as List).map((e) => Message.fromJson(Map<String, dynamic>.from(e))).toList());
}

class AppNotification {
  final String id, title, message, type; final String? referenceId; final bool isRead; final DateTime createdAt;
  AppNotification({required this.id, required this.title, required this.message, required this.type, this.referenceId, required this.isRead, required this.createdAt});
  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['_id'], title: j['title'] ?? '', message: j['message'] ?? '', type: j['filePath'] ?? 'general',
        referenceId: j['referenceId'], isRead: j['isRead'] == true, createdAt: DateTime.parse(j['createdAt']));
}
```

```dart
// lib/data/models/place_models.dart
class PlacePhoto { final String name, url, thumbnail; final int? width, height;
  PlacePhoto(this.name, this.url, this.thumbnail, this.width, this.height);
  factory PlacePhoto.fromJson(Map<String, dynamic> j) => PlacePhoto(j['name'], j['url'], j['thumbnail'], (j['width'] as num?)?.toInt(), (j['height'] as num?)?.toInt()); }

class PlaceItem {
  final String id, name, type; final String? primaryType, address, city, priceLevel, priceLabel, image, googleMapsUri;
  final double lat, lng; final double? distanceKm, rating; final int reviewCount; final bool? openNow;
  final List<PlacePhoto> photos; final Map<String, bool?> amenities; final List<String> facilities;
  PlaceItem({required this.id, required this.name, required this.type, this.primaryType, this.address, this.city, this.priceLevel, this.priceLabel,
      this.image, this.googleMapsUri, required this.lat, required this.lng, this.distanceKm, this.rating, required this.reviewCount, this.openNow,
      required this.photos, required this.amenities, required this.facilities});
  factory PlaceItem.fromJson(Map<String, dynamic> j) => PlaceItem(
        id: j['id'] ?? j['_id'], name: j['name'], type: j['type'], primaryType: j['primary_type'], address: j['address'], city: j['city'],
        priceLevel: j['price_level'], priceLabel: j['price_label'], image: j['image'], googleMapsUri: j['google_maps_uri'],
        lat: (j['location']['lat'] as num).toDouble(), lng: (j['location']['lng'] as num).toDouble(),
        distanceKm: (j['distance_km'] as num?)?.toDouble(), rating: (j['rating'] as num?)?.toDouble(),
        reviewCount: (j['review_count'] as num?)?.toInt() ?? 0, openNow: j['open_now'] as bool?,
        photos: ((j['photos'] as List?) ?? const []).map((e) => PlacePhoto.fromJson(Map<String, dynamic>.from(e))).toList(),
        amenities: Map<String, bool?>.from(j['amenities'] ?? const {}), facilities: UserProfile._ls(j['facilities']));
}

class PlaceListResult { // data: { places, nextPageToken } + top-level pagination
  final List<PlaceItem> places; final String? nextPageToken;
  PlaceListResult(this.places, this.nextPageToken);
  factory PlaceListResult.fromJson(Map<String, dynamic> j) => PlaceListResult(
        (j['places'] as List).map((e) => PlaceItem.fromJson(Map<String, dynamic>.from(e))).toList(), j['nextPageToken'] as String?);
}
```

### 5.3 Repository signatures (Dio)

```dart
abstract class AuthRepository {
  Future<String> register({required String email, required String password});                       // POST /user -> data.email
  Future<Object> verifyOtp({required String email, required int code});                               // VerifyEmailData | String(resetToken)
  Future<AuthTokenResponse> completeOnboarding({required String userId, required String name, required List<String> interests, required List<File> gallery});
  Future<AuthTokenResponse> login({required String email, required String password});
  Future<void> forgotPassword(String email);                                                          // POST /auth/forget-password
  Future<void> resetPassword({required String resetToken, required String newPassword, required String confirmPassword}); // header Authorization: <token>
  Future<void> changePassword({required String current, required String next, required String confirm});
}

abstract class ProfileRepository {
  Future<UserProfile> getProfile();
  Future<UserProfile> updateProfile({Map<String, dynamic>? data, File? avatar, List<File>? gallery});  // multipart, data -> jsonEncode
  Future<Map<String, dynamic>> userDetails(String userId);
}

abstract class MatchRepository {
  Future<List<MatchCard>> deck({int? minAge, int? maxAge, List<String>? interests, List<String>? languages, String? startDate, String? endDate, String? travelingAddress, String? livingAddress});
  Future<void> act(String userId, {required bool connect});                                          // {"type":"Connect"|"Pass"}
  Future<ApiResponse<List<ConnectionRequest>>> requests({int page = 1, int limit = 10});
  Future<void> respond(String requestId, {required bool accept});                                    // {"status":"accepted"|"rejected"}
}

abstract class TripRepository {
  Future<ApiResponse<List<Trip>>> myTrips({int page = 1, int limit = 10});
  Future<ApiResponse<List<Trip>>> discover({int page = 1, int limit = 10});
  Future<Trip> byId(String id);
  Future<Trip> create(List<MapEntry<String, String>> fields, File cover);
  Future<Trip> update(String id, List<MapEntry<String, String>> fields, {File? cover});              // PUT
  Future<void> delete(String id);
}

abstract class EventRepository {
  Future<ApiResponse<List<Event>>> discover({int page = 1, int limit = 10, String? category, String? searchTerm});
  Future<ApiResponse<List<Event>>> going({int page = 1, int limit = 10});
  Future<ApiResponse<List<Event>>> mine({int page = 1, int limit = 10});
  Future<Event> byId(String id);
  Future<Event> create(List<MapEntry<String, String>> fields, {File? cover});
  Future<Event> update(String id, List<MapEntry<String, String>> fields, {File? cover});             // PATCH
  Future<void> delete(String id);
  Future<void> join(String id);                                                                       // POST /event/join/:id
  Future<ApiResponse<List<UserMini>>> attendees(String id, {int page = 1, int limit = 20});           // /event/join-members/:id
}

abstract class ChatRepository {
  Future<String> openChat(String otherUserId);                                                        // returns chat _id
  Future<ApiResponse<List<ChatListItem>>> list({int page = 1, int limit = 20, String? search});
  Future<MessagePage> messages(String chatId, {int page = 1, int limit = 30});
  Future<void> send({required String chatId, String? text, String type = 'text', List<File> images = const [], List<File> pdfs = const []});
  Future<int> unreadCount();
  Future<void> deleteChat(String chatId);
}

abstract class PlaceRepository {
  Future<Map<String, dynamic>> filters();
  Future<(PlaceListResult, Pagination?)> search({required String type, double? lat, double? lng, String? search, List<String>? amenities, String? price, double? rating, String? sort, int page = 1, int limit = 10, String? pageToken});
  Future<Map<String, dynamic>> details(String placeId, {double? lat, double? lng});
}
```

### 5.4 Dio interceptor rules

```dart
// onRequest
if (!options.extra.containsKey('rawAuth')) {
  final t = await secureStorage.read(key: 'access_token');
  if (t != null && t.isNotEmpty) options.headers['Authorization'] = 'Bearer $t'; // never send "Bearer null"
}
// reset-password: options.extra['rawAuth']=true; options.headers['Authorization'] = resetToken;

// onResponse: treat the unverified quirk as an error
final b = response.data;
if (b is Map && (b['success'] == false || (response.statusCode ?? 200) >= 400 || b['suggestRoute'] != null)) {
  throw DioException(requestOptions: response.requestOptions, response: response,
      error: ApiException.fromResponse(response.statusCode ?? 400, b));
}

// onError
// 401 -> clear tokens, route to login (no refresh endpoint exists)
// 403 + ApiException.isUnverifiedAccount -> route to OTP screen with email
// map errorMessages[].path -> form field errors (path is snake_case backend key)
```

---

## 6. Two-Way Execution Protocol

### 6.1 Order of operations

1. **Backend (blocking, before shipping to any device):** apply **P-01, P-02, P-03, P-06, P-07, P-16**. P-05 and P-11 go together. Rotate secrets (P-01).
2. **Backend (same sprint):** P-04, P-08, P-09, P-10, P-12, P-13, P-14, P-15, P-17, P-18, then missing endpoints M-1 … M-5.
3. **Flutter agent:** may start immediately against the **current** contract (§4). Every place tagged **[changes after P-xx]** must be written to accept **both** shapes (e.g. `data.user` optional, `accessToken` optional on verify-email, unverified detected by `suggestRoute` **or** `code`).

### 6.2 What the Flutter agent must do

1. Replace `ApiEndpoint.dart` with the paths in §5.1 (singular resources, `/api/v1` base, `{HOST}/files` media base).
2. Implement `ApiResponse`, `Pagination`, `ApiException` and `resolveMediaUrl` (§5.2), and update the `ApiInterceptor` per §5.4.
3. Generate or update models with **snake_case JSON keys** and keep camelCase Dart fields (§5.2).
4. Rewrite the auth flow: register → OTP (4-digit int) → onboarding (multipart, `gallery` 2–6, `interests[]`) → token saved. Login → `GET /user/profile` → branch on `is_onboarding_completed`.
5. Serialize all multipart lists with `key[]` and booleans as `"true"`/`"false"`.
6. Profile/privacy/notifications: always send **complete** objects in the `data` JSON string and include `location_visibility` (§4.8.2).
7. Feature-flag or hide UI for endpoints listed under `missing_endpoints_do_not_call_yet`. Hide the notifications list until a probe `GET /notification` returns 200.
8. Socket: connect to `{HOST}` and subscribe to `getMessage::<chatId>`, `chatList::<myId>`, `get-notification::<myId>`. Pass `auth: {token}` (harmless before P-15, required after).

### 6.3 `INTEGRATION_EXECUTION_REPORT.md` (Flutter → Backend)

The Flutter agent must return a report with exactly these sections:

```markdown
# Integration Execution Report
## 1. Summary
- Spec version consumed: BACKEND_INTEGRATION_SPEC.md @ <git sha / date>
- Endpoints integrated: <n>/<total>  | Feature-flagged (missing backend): <list>
## 2. Endpoint Verification Matrix
| Endpoint id (§5.1) | Integrated | Live-tested | HTTP status seen | Shape matched spec | Notes |
## 3. Contract Deviations Observed
| Endpoint | Spec said | Server returned (raw JSON excerpt) | Impact |
## 4. Backend Requests
| Priority | Patch / Missing endpoint id (P-xx / M-x) | Why the client needs it | Proposed contract (if different from §3) |
## 5. Client-side Workarounds In Place (remove when backend patched)
| Workaround | Tied to patch | File:line |
## 6. Open Questions
```

### 6.4 Backend acceptance checklist (run after applying patches)

- [ ] `curl --path-as-is {HOST}/files/%2e%2e/.env` → **400**
- [ ] `POST /user/complete-onboarding/<someone-else-id>` without a token → **401**; with your own token but another id → **403**
- [ ] `PATCH /user/profile` JSON `{"role":"SUPER_ADMIN"}` → **400**; `{"password":"x"}` → **400**
- [ ] `POST /user` `{"email":"A@B.com","password":"12345678","verified":true}` → the user is created **unverified** with a lowercase email
- [ ] `Authorization: Token abc` → **401** (no hang); `Bearer garbage` → **401**
- [ ] `GET /event/not-an-id` → **400**; duplicate join race → **409** or **400**, never 500
- [ ] Multipart `is_public=false` → stored `false`
- [ ] User B `PUT /trip/<A's trip>` → **404**; user B `GET /message/<A's chat>` → **404**
- [ ] Gallery upload of 7 files → **400**; 20 MB file → **413**
- [ ] `GET /notification` → **200**
- [ ] Socket connect without a token → rejected; user B doesn't receive A's `getMessage::*`
- [ ] `POST /api/v1/upload/chunk` → **404**
- [ ] In `NODE_ENV=production`, `POST /subscription/demo` → **404**
