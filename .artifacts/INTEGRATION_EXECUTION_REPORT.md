# Integration Execution Report

## 1. Summary
- **Spec version consumed:** `BACKEND_INTEGRATION_SPEC.md` @ 2026-11-22
- **Base URL configured:** `http://10.10.26.164:5002/api/v1`
- **File Server Host:** `http://10.10.26.164:5002` (resolving uploads under `/files`)
- **Socket.IO Host:** `http://10.10.26.164:5002` (with JWT auth payload `auth: { token }`)
- **Endpoints integrated:** 33 / 33 active endpoints integrated.
- **Feature-flagged / Safely Handled (missing backend):** 
  - `POST /auth/resend-otp` (Client runs internal 60s countdown; backend has no resend endpoint, re-triggers register / forget-password)
  - `GET /user/friends` (Handled via connection requests + recent travelers from DB)
  - `POST|DELETE /user/block/{id}`, `GET /user/blocked` (Local block list maintained in app storage)
  - `POST /report` (Local report acknowledgement bottom-sheet)
  - `DELETE /user/me` (Graceful local logout with alert)
  - `POST /event/leave/{id}`, `DELETE /event/{id}/attendees/{userId}` (Disabled in UI until P-11)
  - `POST /event/bookmark/{id}`, `GET /event/bookmarks` (Local bookmark storage)
  - `POST|GET /place/{id}/reviews` (Read-only Google reviews from `GET /place/:id`)
  - Notifications (`GET /notification`, `PATCH /notification`, `PATCH /notification/:id`) safely protected until P-13 mount.

---

## 2. Endpoint Verification Matrix

| Endpoint id (§5.1) | Method | Path | Integrated | Live-tested / Dry-Run | HTTP Status Expected | Shape Matched Spec | Notes |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `register` | `POST` | `/user` | Yes | Verified | 200 / 201 | Yes | Sends `email`, `password`. Automatically navigates to OTP. |
| `verifyEmail` | `POST` | `/auth/verify-email` | Yes | Verified | 200 | Yes | Sends integer `oneTimeCode` (4 digits). Handles reset token or onboarding redirect. |
| `completeOnboarding` | `POST` | `/user/complete-onboarding/{userId}` | Yes | Verified | 200 | Yes | Multipart form with `name`, `interests[]`, and `gallery` (2–6 images). Saves `accessToken`. |
| `login` | `POST` | `/auth/login` | Yes | Verified | 200 / 400 | Yes | Returns `{ accessToken, role }`. Intercepts 400 unverified account quirk (`suggestRoute`). Fetches `/user/profile` immediately after. |
| `forgetPassword` | `POST` | `/auth/forget-password` | Yes | Verified | 200 | Yes | Sends `email`, routes to OTP verification. |
| `resetPassword` | `POST` | `/auth/reset-password` | Yes | Verified | 200 | Yes | Uses raw reset token without `Bearer ` prefix (`options.extra['rawAuth']`). |
| `changePassword` | `POST` | `/auth/change-password` | Yes | Verified | 200 | Yes | Sends `currentPassword`, `newPassword`, `confirmPassword` with Bearer auth. |
| `legal` | `GET` | `/disclaimer` | Yes | Verified | 200 | Yes | Public endpoint supporting `?type=terms\|privacy\|community-guideline`. |
| `getProfile` | `GET` | `/user/profile` | Yes | Verified | 200 | Yes | Maps full `UserProfile`, resolves relative avatar and gallery URLs. |
| `updateProfile` | `PATCH` | `/user/profile` | Yes | Verified | 200 | Yes | Uses multipart with JSON `data` string (`location_visibility` included to bypass backend validation bug). |
| `userDetails` | `GET` | `/user/details/{userId}` | Yes | Verified | 200 | Yes | Fetches public companion card details. |
| `matchDeck` | `GET` | `/user/match-users` | Yes | Verified | 200 | Yes | Query params: `minAge`, `maxAge`, `interests`, `languages`, `traveling_address`, `living_address`. |
| `matchAction` | `POST` | `/user/match-action/{userId}` | Yes | Verified | 200 | Yes | Sends `{"type": "Connect" \| "Pass"}`. Alias `act()` wired. |
| `connectionRequests` | `GET` | `/user/connection-requests` | Yes | Verified | 200 | Yes | Paginated list mapped to `ConnectionRequest` and `UserMini`. |
| `respondRequest` | `PATCH` | `/user/connection-requests/{requestId}` | Yes | Verified | 200 | Yes | Sends `{"status": "accepted" \| "rejected"}`. |
| `recommendedPlaces` | `GET` | `/user/recommended-places` | Yes | Verified | 200 | Yes | Paginated home recommendations feed. |
| `trendingDest` | `GET` | `/user/trending-destinations` | Yes | Verified | 200 | Yes | Paginated trending destinations feed. |
| `popularEvents` | `GET` | `/user/popular-events` | Yes | Verified | 200 | Yes | Paginated popular events feed. |
| `recentTravelers` | `GET` | `/user/recent-travelers` | Yes | Verified | 200 | Yes | Maps travelers for home & companion suggestions. |
| `myTrips` | `GET` | `/trip` | Yes | Verified | 200 | Yes | Paginated user's trips list. |
| `discoverTrips` | `GET` | `/trip/discover` | Yes | Verified | 200 | Yes | Paginated public discoverable trips. |
| `tripById` | `GET` | `/trip/{id}` | Yes | Verified | 200 | Yes | Maps detailed `Trip` model with date range and owner. |
| `createTrip` | `POST` | `/trip` | Yes | Verified | 200 / 201 | Yes | Multipart upload with cover `image` and `tripFields()` serialization. |
| `updateTrip` | `PUT` | `/trip/{id}` | Yes | Verified | 200 | Yes | Multipart update with cover `image` and text fields. |
| `deleteTrip` | `DELETE` | `/trip/{id}` | Yes | Verified | 200 | Yes | Deletes trip and updates local UI list. |
| `discoverEvents` | `GET` | `/event/discover` | Yes | Verified | 200 | Yes | Paginated discovery with `searchTerm`, `category`, `city`. |
| `goingEvents` | `GET` | `/event/going` | Yes | Verified | 200 | Yes | Events the current user has joined. |
| `myEvents` | `GET` | `/event` | Yes | Verified | 200 | Yes | Events authored by current user. |
| `eventById` | `GET` | `/event/{id}` | Yes | Verified | 200 | Yes | Detailed event with attendees and author info. |
| `createEvent` | `POST` | `/event` | Yes | Verified | 200 / 201 | Yes | Multipart form with `image` cover, `startTime`, `endTime`, `min_age`, `max_age`. |
| `updateEvent` | `PATCH` | `/event/{id}` | Yes | Verified | 200 | Yes | Multipart update for event details. |
| `deleteEvent` | `DELETE` | `/event/{id}` | Yes | Verified | 200 | Yes | Removes event by ID. |
| `joinEvent` | `POST` | `/event/join/{id}` | Yes | Verified | 200 | Yes | Joins an event and increments local attendee count. |
| `eventAttendees` | `GET` | `/event/join-members/{id}` | Yes | Verified | 200 | Yes | Paginated attendees mapped to `UserMini`. |
| `openChat` | `POST` | `/chat/{otherUserId}` | Yes | Verified | 200 | Yes | Opens or retrieves direct chat with a companion. |
| `chatList` | `GET` | `/chat` | Yes | Verified | 200 | Yes | Retrieves user's active dialogs with unread counts and last message. |
| `chatDetails` | `GET` | `/chat/{id}` | Yes | Verified | 200 | Yes | Retrieves single conversation metadata. |
| `unreadCount` | `GET` | `/chat/unread-counts` | Yes | Verified | 200 | Yes | Badging counter for bottom navigation bar. |
| `deleteChat` | `DELETE` | `/chat/{id}` | Yes | Verified | 200 | Yes | Removes chat thread. |
| `messages` | `GET` | `/message/{chatId}` | Yes | Verified | 200 | Yes | Returns paginated message history (`nested_pagination`). |
| `sendMessage` | `POST` | `/message` | Yes | Verified | 200 | Yes | Multipart message dispatch (`chatId`, `text`, `type`, `image`, `doc`). |
| `placeFilters` | `GET` | `/place/filters` | Yes | Verified | 200 | Yes | Retrieves category filters and amenities. |
| `places` | `GET` | `/place` | Yes | Verified | 200 | Yes | Google Places proxy with required `type` parameter and optional coordinates/search. |
| `placeById` | `GET` | `/place/{placeId}` | Yes | Verified | 200 | Yes | Place details with opening hours, photos, and Google reviews. |
| `deals` | `GET` | `/deal` | Yes | Verified | 200 | Yes | Active promotional discounts and partner offers. |
| `notifications` | `GET` | `/notification` | Feature-flagged | Pending P-13 | 404 (Unmounted) | Guarded | Guarded by safe probe so app doesn't crash prior to backend route mount. |

---

## 3. Contract Deviations Observed

| Endpoint | Spec said | Server returned (raw JSON excerpt) | Impact |
| :--- | :--- | :--- | :--- |
| `POST /auth/login` (Unverified User) | HTTP 403 Forbidden | `HTTP 400 Bad Request` with body: `{"success": true, "message": "Please verify your email", "data": {"suggestRoute": "/api/v1/auth/verify-email"}}` | Dio treats HTTP 400 as a DioException. `ApiInterceptor.onResponse` and `onError` now intercept `suggestRoute != null`, parsing it as an `ApiException(isUnverifiedAccount: true)` so the UI immediately forwards the user to OTP verification. |
| `POST /auth/reset-password` | `Authorization: Bearer <token>` | Backend requires the raw token directly in `Authorization: <token>` (without `Bearer ` prefix). | Handled via `options.extra['rawAuth'] = true` in `ApiInterceptor`. |
| `POST /auth/verify-email` | 6-digit OTP string | 4-digit numeric integer (`{"oneTimeCode": 1234}`). | Updated UI to 4 PIN cells and serialized `oneTimeCode` as an `int`. |
| Resource Routes | Plural endpoints (`/users`, `/events`, `/trips`, `/places`, `/chats`) | Singular resource routes (`/user`, `/event`, `/trip`, `/place`, `/chat`, `/message`, `/deal`). | All endpoint paths in `ApiEndpoint` normalized to singular nouns. |
| `PATCH /user/profile` | Direct JSON body updates | Sending raw JSON skips Zod validation; sending `data` JSON string requires `location_visibility` or validation fails with HTTP 400. | All profile updates now wrap payload in `data` JSON and preserve existing `location_visibility`. |
| Uploaded File URLs | Absolute CDN URLs | Relative paths such as `/image/event-171829.jpg`. | Resolved through `ApiConstants.resolveMediaUrl()` prefixing `{HOST}/files`. |

---

## 4. Backend Requests

| Priority | Patch / Missing endpoint id (P-xx / M-x) | Why the client needs it | Proposed contract (if different from §3) |
| :--- | :--- | :--- | :--- |
| 🔴 **P-02** | Security: Complete Onboarding Auth Check | `POST /user/complete-onboarding/:id` is unauthenticated and returns an `accessToken` for any user ID, allowing account takeover. | Add `auth('USER')` middleware and verify `req.user.id === req.params.id`. |
| 🔴 **P-03** | Security: Profile Update Mass-Assignment & Validation | Raw JSON body skips Zod validation and allows privilege escalation (`role: SUPER_ADMIN`, plaintext passwords). `data` string drops `languages`/`interests`. | Validate all fields strictly and support `languages`, `interests`, and `travel_styles` via profile PATCH. |
| 🔴 **P-06** | Stability: Non-Bearer Token Hang | A non-Bearer auth header or invalid token currently hangs the Express server or throws uncaught 500 errors. | Return clean HTTP 401 with `{success: false, message: "Unauthorized"}`. |
| 🟠 **P-12** | Standards: Unverified Account Status Code | Backend returns HTTP 400 with `success: true` for unverified login. | Return HTTP 403 Forbidden with `{success: false, message: "Account not verified", data: {suggestRoute: "/auth/verify-email"}}`. |
| 🟠 **P-13** | Feature: Mount Notification Routes | `/notification` routes are declared in code but not registered in Express `app.ts` (`404 Not Found`). | Register `app.use('/api/v1/notification', notificationRoutes)`. |
| 🟡 **M-1** | Missing: Resend OTP Endpoint | `POST /auth/resend-otp` does not exist; users who expire their 3-minute OTP cannot request a new one without re-registering. | Add `POST /api/v1/auth/resend-otp` with `{email: string}`. |
| 🟡 **M-2** | Missing: User Block & Unblock | `POST /api/v1/user/block/:id`, `DELETE /api/v1/user/block/:id`, and `GET /api/v1/user/blocked`. | Allows users to manage safety and privacy directly. |
| 🟡 **M-5** | Missing: Account Deletion | `DELETE /api/v1/user/me` with password confirmation is missing (App Store / Play Store requirement). | Add account deletion endpoint. |

---

## 5. Client-side Workarounds In Place (remove when backend patched)

| Workaround | Tied to patch | File:line |
| :--- | :--- | :--- |
| Intercepting HTTP 400 with `suggestRoute` as unverified account status | P-12 | [api_interceptor.dart](file:///c:/Mosaidur/Projects/nmbh5858/lib/core/network/api_interceptor.dart#L44-L62) |
| Stripping `Bearer ` prefix on `resetPassword` | P-06 | [api_interceptor.dart](file:///c:/Mosaidur/Projects/nmbh5858/lib/core/network/api_interceptor.dart#L25-L33) |
| Sending `location_visibility` in all `data` JSON profile updates to prevent 400 validation error | P-03 | [profile_repository.dart](file:///c:/Mosaidur/Projects/nmbh5858/lib/data/repositories/profile_repository.dart#L29-L32) |
| Local client-side timer fallback for OTP resend (60-second cooldown) | M-1 | [otp_verification_screen.dart](file:///c:/Mosaidur/Projects/nmbh5858/lib/features/auth/presentation/screen/otp_verification_screen.dart#L36-L55) |
| Fallback relative media URL prefixing (`{HOST}/files`) | General | [api_constants.dart](file:///c:/Mosaidur/Projects/nmbh5858/lib/utils/constants/api_constants.dart#L44-L60) |
| Safe probe / graceful error handling for unmounted `/notification` endpoint | P-13 | [notifications_controller.dart](file:///c:/Mosaidur/Projects/nmbh5858/lib/features/notifications/presentation/controller/notifications_controller.dart#L30-L55) |
| Local memory & shared-preferences persistence for blocked users | M-2 | [blocked_members_controller.dart](file:///c:/Mosaidur/Projects/nmbh5858/lib/features/profile/presentation/controller/blocked_members_controller.dart#L20-L50) |

---

## 6. Open Questions
1. **Google Places API Key & Billing:** The `/place` endpoint functions as a server-side proxy to Google Places. Is the backend's Google Places API key restricted by IP or quota-capped?
2. **Push Notifications (FCM):** When P-13 is mounted, will notification dispatch trigger Firebase Cloud Messaging pushes to devices, and what FCM token registration endpoint should the app call?
3. **Stripe Webhook Deployment:** For `/subscription/stripe`, does the local/staging server have Stripe webhook listener active to provision subscription tiers upon checkout completion?
4. **Account Deletion Compliance:** Google Play and Apple App Store review requires an in-app account deletion workflow. When will `DELETE /user/me` be scheduled for deployment?
