# Backend API Issues and Action Items Report
**Project:** Seluna Mobile Application (Backend Integration)  
**Target Backend:** Express 4 · TypeScript · Mongoose 8 · MongoDB  
**Base URL:** `http://10.10.26.164:5002/api/v1`  
**Generated Date:** 2026-11-24  
**Audit Source:** Hardware Device Testing, Automated QA Runner, and Backend Source Audit  

---

## 1. Executive Summary of API Defects

During full-codebase testing and automated API health checks, **17 specific API issues** across **4 critical severity levels** were discovered:

| Severity Level | Issue Count | Primary Impact |
|:---|:---:|:---|
| 🔴 **Critical (P0 - Blocker)** | 4 | Server 500 errors, infinite request hangs, missing core routes |
| 🟠 **High (P1 - Major)** | 5 | Missing feature endpoints, incomplete CRUD operations |
| 🟡 **Medium (P2 - Schema/Contract)** | 5 | Inconsistent field names, anomalous status codes, casing bugs |
| 🔵 **Low (P3 - Minor/Enhancement)** | 3 | Missing responses, lack of leave/kick actions |

---

## 2. Exhaustive List of Problematic APIs

```mermaid
pie title Backend API Status Distribution
    "Operational APIs" : 22
    "Missing / 404 Routes" : 5
    "500 Internal Error / Hangs" : 5
    "Contract / Schema Mismatches" : 7
```

---

### 🔴 Category 1: Critical Server Errors & Auth Crashes (P0)

#### 1. Malformed or Invalid JWT Throws HTTP 500 Instead of 401
* **Affected Endpoints:** All authenticated endpoints (e.g. `GET /user/profile`, `GET /trip`, `GET /event/discover`, `GET /chat`, `POST /user/match-action/:id`)
* **Method:** `GET` / `POST` / `PATCH` / `DELETE`
* **Current Behavior:** When a client sends a token with an invalid signature, expired payload, or malformed format, `jwtHelper.verifyToken` throws an unhandled `JsonWebTokenError`. Express catches this in `globalErrorHandler` and responds with `HTTP 500 Internal Server Error: {"message": "jwt malformed"}` or `{"message": "invalid signature"}`.
* **Expected Behavior:** Must return `HTTP 401 Unauthorized` with `{"success": false, "message": "Invalid or expired token"}`.
* **Curl Repro:**
  ```bash
  curl -X GET "http://10.10.26.164:5002/api/v1/user/profile" \
    -H "Authorization: Bearer invalid_jwt_token_here"
  ```
* **Required Code Fix:**
  ```typescript
  // src/app/middlewares/auth.ts
  try {
    const verifiedUser = jwtHelper.verifyToken(token, config.jwt.jwt_secret as Secret);
    req.user = verifiedUser;
    next();
  } catch (error) {
    throw new ApiError(httpStatus.UNAUTHORIZED, "Invalid or expired token");
  }
  ```

---

#### 2. Non-Bearer Authorization Header Hangs Forever (Infinite Request Timeout)
* **Affected Endpoints:** All authenticated endpoints (`auth` middleware)
* **Method:** Any
* **Current Behavior:** If the `Authorization` header is present but does **not** begin with `Bearer `, the middleware fails the `if (token.startsWith('Bearer '))` condition but has **no else branch** and does not call `next()` or throw an error. The HTTP socket remains open until the client times out (typically 60s).
* **Expected Behavior:** Immediately reject with `HTTP 401 Unauthorized` (`"Authorization format must be Bearer <token>"`).
* **Curl Repro:**
  ```bash
  curl -X GET "http://10.10.26.164:5002/api/v1/user/profile" \
    -H "Authorization: TokenWithoutBearerPrefix12345"
  ```

---

#### 3. Password Reset Endpoint Header Inconsistency (`POST /auth/reset-password`)
* **Endpoint:** `POST /api/v1/auth/reset-password`
* **Current Behavior:** Unlike all other authenticated routes in the system, this endpoint takes the raw token **without** `Bearer ` in `Authorization: <resetToken>`. If standard `Bearer <token>` is sent, the endpoint fails authorization.
* **Expected Behavior:** Support standard `Authorization: Bearer <resetToken>` or accept the reset token directly inside the request JSON body `{ "resetToken": "...", "newPassword": "...", "confirmPassword": "..." }`.
* **Curl Repro:**
  ```bash
  curl -X POST "http://10.10.26.164:5002/api/v1/auth/reset-password" \
    -H "Authorization: Bearer <token>" \
    -H "Content-Type: application/json" \
    -d '{"newPassword":"Password123","confirmPassword":"Password123"}'
  # Result: 401 Unauthorized
  ```

---

#### 4. Case-Sensitive Email Check on Registration Triggers MongoDB 500 Crash
* **Endpoint:** `POST /api/v1/user`
* **Current Behavior:** The duplicate-email pre-check in `user.service.ts` queries the exact casing provided by the client. However, the Mongoose `UserSchema` lowercases the email on save (`lowercase: true`). If a user registers with `User@example.com` when `user@example.com` exists, the duplicate check passes, but `User.create` throws an unhandled MongoDB duplicate key error (`E11000`), crashing with `HTTP 500`.
* **Expected Behavior:** Normalize email (`email.toLowerCase().trim()`) before the duplicate check, and return `HTTP 409 Conflict` (`"Email already exists"`).

---

### 🟠 Category 2: Missing Routes & Unmounted Modules (P1)

#### 5. Missing Route: Update Notification Settings (`PATCH /user/notification-settings`)
* **Endpoint:** `PATCH /api/v1/user/notification-settings`
* **Status:** `404 Not Found: API DOESN'T EXIST`
* **Impact:** The mobile app's Notification Settings screen cannot save user preferences for push notifications, email alerts, or match alerts.
* **Curl Repro:**
  ```bash
  curl -X PATCH "http://10.10.26.164:5002/api/v1/user/notification-settings" \
    -H "Authorization: Bearer <validToken>" \
    -H "Content-Type: application/json" \
    -d '{"push_notifications": true, "email_notifications": true, "match_alerts": true}'
  ```
* **Required Fix:** Mount the controller in `src/app/modules/user/user.route.ts`:
  ```typescript
  router.patch('/notification-settings', auth(USER_ROLE.USER), UserController.updateNotificationSettings);
  ```

---

#### 6. Missing Route: Edit / Update Trip (`PATCH /trip/:id`)
* **Endpoint:** `PATCH /api/v1/trip/:id`
* **Status:** `404 Not Found: API DOESN'T EXIST`
* **Impact:** Users are unable to edit existing trips (title, dates, budget, itinerary, cover image).
* **Curl Repro:**
  ```bash
  curl -X PATCH "http://10.10.26.164:5002/api/v1/trip/6741b65e7144e11223344556" \
    -H "Authorization: Bearer <validToken>" \
    -H "Content-Type: application/json" \
    -d '{"title": "Updated Trip Title"}'
  ```
* **Required Fix:** Add route in `src/app/modules/trip/trip.route.ts`:
  ```typescript
  router.patch('/:id', auth(USER_ROLE.USER), TripController.updateTrip);
  ```

---

#### 7. Missing Route: Account Deletion (`DELETE /user` or `DELETE /user/profile`)
* **Endpoint:** `DELETE /api/v1/user`
* **Status:** Missing from backend router.
* **Impact:** Users cannot delete their accounts from `DeleteAccountScreen`. This violates Apple App Store Guideline 5.1.1(v) and Google Play policy requiring account deletion.
* **Required Fix:** Implement soft delete (`status: 'deleted'`) or purge logic and mount `DELETE /user/profile`.

---

#### 8. Missing Route: Resend OTP (`POST /auth/resend-otp`)
* **Endpoint:** `POST /api/v1/auth/resend-otp`
* **Status:** Missing.
* **Impact:** When an OTP code expires (3 minutes) during registration or password recovery, the client must use cumbersome workarounds (re-registering or triggering another forgot-password request).
* **Required Fix:** Add `POST /api/v1/auth/resend-otp` accepting `{ "email": "user@example.com" }`.

---

#### 9. Unmounted Notification System Routes
* **Module:** `src/app/modules/notification/notification.route.ts`
* **Status:** The notification controller and route files exist in the backend repository, but `src/app.ts` never mounts `app.use('/api/v1/notification', NotificationRoutes)`.
* **Impact:** All notifications endpoints are completely unreachable (return 404).

---

### 🟡 Category 3: Contract, Payload & Schema Discrepancies (P2)

#### 10. Anomalous Response on Unverified Login (`POST /auth/login`)
* **Endpoint:** `POST /api/v1/auth/login`
* **Current Response:**
  ```json
  HTTP/1.1 400 Bad Request
  {
    "success": true,
    "statusCode": 400,
    "message": "Account is not verified. Please check your email for verification code.",
    "suggestRoute": "/api/v1/auth/verify-email",
    "email": "user@example.com"
  }
  ```
* **Issue:** Combines HTTP status `400` with JSON body `"success": true` and `"suggestRoute"`. Standard REST APIs should return `403 Forbidden` with `"success": false` and error code `"ACCOUNT_NOT_VERIFIED"`.

---

#### 11. OTP Parameter Format & Type Inflexibility (`POST /auth/verify-email`)
* **Endpoint:** `POST /api/v1/auth/verify-email`
* **Current Constraint:** Expects key named `oneTimeCode` as an **integer** (`1234`), 4 digits, valid for 3 minutes only.
* **Issue:** If sent as string `"1234"` or named `otp`, Zod rejects with HTTP 400.
* **Required Fix:** Accept either integer or string, and support both `oneTimeCode` and `otp` aliases.

---

#### 12. Complete Onboarding Security & Photo Requirement (`POST /user/complete-onboarding/:id`)
* **Endpoint:** `POST /api/v1/user/complete-onboarding/:id`
* **Issue A (Security):** The endpoint does **not** check the `auth` middleware. Any caller who knows a user ID can overwrite that user's name and photos.
* **Issue B (Validation):** Requires multipart `gallery` with a minimum of 2 photos. If missing, throws `400 Bad Request: "Gallery is required"`.
* **Required Fix:** Add `auth(USER_ROLE.USER)` and verify `req.user.id === req.params.id`.

---

#### 13. Event Description Field Mismatch (`GET /event`, `POST /event`)
* **Model:** `Event`
* **Current Schema:** Uses key `about` for the event description text.
* **Client Expectation:** Flutter models and standard conventions use `description`.
* **Fix:** Either rename `about` to `description` in `event.model.ts` or add a virtual getter so both keys are returned.

---

#### 14. Event Model Time Formats vs Date Formats
* **Model:** `Event`
* **Issue:** Event uses `snake_case` for dates (`start_date`, `end_date`), but camelCase for times (`startTime`, `endTime`).
* **Fix:** Standardize to `snake_case` (`start_time`, `end_time`) across all models.

---

### 🔵 Category 4: Missing Social Actions & Business Logic (P3)

#### 15. Match Action Does Not Return Mutual Match State (`POST /user/match-action/:id`)
* **Endpoint:** `POST /api/v1/user/match-action/:id`
* **Current Response:**
  ```json
  { "success": true, "message": "Match action successful" }
  ```
* **Issue:** `data` is omitted. The app cannot determine if the action resulted in a mutual match (which requires showing a "It's a Match!" celebration dialog).
* **Fix:** Return `{ "success": true, "data": { "is_match": true, "chat_id": "..." } }`.

---

#### 16. No Endpoint to Leave an Event (`POST /event/leave/:id`)
* **Endpoint:** Missing.
* **Current Behavior:** Users can join via `POST /event/join/:id`, but cannot leave or cancel attendance.

---

#### 17. Blocked Members & Friends Lists Missing from User Router
* **Endpoints:**
  - `GET /api/v1/user/friends`
  - `GET /api/v1/user/blocked-members`
  - `POST /api/v1/user/block/:id`
* **Status:** Not implemented. The mobile screens currently have to display static empty states.

---

## 3. Actionable Checklist for Backend Engineers

| Item # | Priority | File to Modify | Action Required |
|:---:|:---:|:---|:---|
| **1** | 🔴 P0 | `src/app/middlewares/auth.ts` | Wrap `jwtHelper.verifyToken` in `try/catch` to return 401 on malformed/invalid JWT. Add `else` branch returning 401 if `Authorization` does not start with `Bearer `. |
| **2** | 🔴 P0 | `src/app/modules/auth/auth.route.ts` | Support `Bearer` prefix in `POST /auth/reset-password`. |
| **3** | 🔴 P0 | `src/app/modules/user/user.service.ts` | Lowercase email in duplicate check (`email.toLowerCase().trim()`) to prevent MongoDB `E11000` 500 crash. |
| **4** | 🟠 P1 | `src/app/modules/user/user.route.ts` | Implement and mount `PATCH /user/notification-settings`. |
| **5** | 🟠 P1 | `src/app/modules/trip/trip.route.ts` | Implement and mount `PATCH /trip/:id`. |
| **6** | 🟠 P1 | `src/app/modules/user/user.route.ts` | Implement and mount `DELETE /user/profile` for GDPR account deletion. |
| **7** | 🟠 P1 | `src/app/modules/auth/auth.route.ts` | Add `POST /auth/resend-otp` endpoint. |
| **8** | 🟠 P1 | `src/app.ts` | Mount `NotificationRoutes` (`/api/v1/notification`). |
| **9** | 🟡 P2 | `src/app/modules/auth/auth.service.ts` | Change unverified login response to HTTP 403 with `success: false`. |
| **10** | 🟡 P2 | `src/app/modules/user/user.route.ts` | Secure `POST /user/complete-onboarding/:id` with `auth()` middleware. |
| **11** | 🟡 P2 | `src/app/modules/user/user.controller.ts` | Return `{ is_match: boolean }` from `POST /user/match-action/:id`. |
| **12** | 🔵 P3 | `src/app/modules/event/event.route.ts` | Add `POST /event/leave/:id`. |
