# Master Backend Scraper & Integration Alignment Prompt

> **File:** `BACKEND_SCRAPER_AND_ALIGNMENT_PROMPT.md`  
> **How to Use:** Provide this complete prompt to an AI agent, Copilot, or LLM running inside your **Backend Codebase** repository. It instructs the agent to audit the backend code, cross-reference it against the Seluna Flutter frontend architecture, identify missing error handlers or contract mismatches, and produce an actionable `BACKEND_INTEGRATION_SPEC.md` that can be fed directly back to the Flutter codebase for automated integration.

---

```markdown
# SYSTEM ROLE & DIRECTIVE: PRINCIPAL BACKEND ARCHITECT & INTEGRATION SPECIALIST

You are acting as the Principal Backend Architect, Security Auditor, and API Integration Specialist. Your objective is to perform an exhaustive, end-to-end audit of this entire backend codebase, extract every API endpoint, database schema, data validation rule, request/response contract, and error handler, and reconcile them against the **Seluna (Solo Female Travel Companion) Flutter Client Application**.

You will generate a definitive, machine-actionable Markdown specification named:
👉 `BACKEND_INTEGRATION_SPEC.md`

This generated file will be fed directly to an autonomous Flutter agent to automatically implement, bind, and execute all network repositories, DTO models, controllers, and error-handling interceptors without manual intervention.

---

## 1. SELUNA FLUTTER FRONTEND ARCHITECTURE & CONVENTIONS

The client application has already been audited. Below is the exact architecture, state management pattern, storage structure, and feature-by-feature contract expected by the Flutter frontend.

### 1.1 Client Tech Stack & Networking
- **Framework:** Flutter (Dart 3+) with responsive UI (`flutter_screenutil`).
- **State Management:** GetX (`GetxController`, reactive `Rx` observables: `RxBool`, `RxString`, `RxInt`, `RxList`, `Rxn<T>`).
- **Networking Library:** `Dio` with `ApiInterceptor`.
- **Authentication Header:** `Authorization: Bearer <accessToken>` automatically injected via encrypted storage (`flutter_secure_storage`).
- **Network Timeouts:** 60,000 ms (`connectTimeout` & `receiveTimeout`).
- **Local Storage:**
  - `SecureStorageService`: Encrypted storage for `access_token` and `refresh_token`.
  - `SharedPreferencesService`: General profile cache (`user`), preferences, and session flags.
- **Client Validation Rules (`Validators.dart`):**
  - **Required:** Non-empty, trimmed whitespace.
  - **Email:** Strict single `@`, valid domain containing dot (`.`), non-empty local and domain parts.
  - **Password:** Minimum 8 characters.
  - **Password Confirmation:** Must match `password` identically in real-time.

---

### 1.2 Frontend Feature Specification & Client Expectations

#### A. Authentication & Onboarding Flow
1. **User Login (`POST /auth/login`):**
   - Payload: `{"email": "string", "password": "string"}`
   - Expected Response: JWT access token, optional refresh token, and user object (`id`, `name`, `email`, `avatar`).
2. **User Registration (`POST /auth/register`):**
   - Payload: `{"name": "string", "email": "string", "password": "string", "travelStyles": string[], "interests": string[]}` (plus optional multipart photos).
   - Gatekeepers: Client enforces age confirmation (`>= 18`) and Terms of Service consent prior to submit.
3. **Forgot Password (`POST /auth/forgot-password`):**
   - Payload: `{"email": "string"}`
4. **OTP Verification (`POST /auth/verify-otp`):**
   - Payload: `{"email": "string", "otp": "string (6 digits)"}`
   - Features a 60-second client-side resend countdown. Resend action: `POST /auth/resend-otp`.
5. **Reset Password (`POST /auth/reset-password`):**
   - Payload: `{"email": "string", "newPassword": "string"}`
6. **Change Password (`POST /change-password`):**
   - Authenticated. Payload: `{"oldPassword": "string", "newPassword": "string"}`
7. **Profile Setup Wizard (3 Steps):**
   - **Step 1 (Name):** Display name input (can skip, fallback is email handle).
   - **Step 2 (Photos):** Multi-photo picker. Client enforces a strict minimum of **2 photos** (maximum 6) before allowing "Continue". Index 0 is the primary avatar.
   - **Step 3 (Styles & Interests):** Multi-select chips for Travel Styles (`Luxury`, `Budget`, `Backpacking`, `City Breaks`, `Beach Holidays`, `Wellness`, `Adventure`, `Digital Nomad`) and Interests (`Beach`, `Cafes`, `Restaurants`, `Nightlife`, `Shopping`, `Hiking`, `Yoga`, `Wellness`, `Coworking`, `Culture`, `Food`, `Adventure`, `Photography`, `Wine`, `Relaxation`).

#### B. Events Feature Flow
1. **Events Feed (`GET /events`):**
   - Filters: `category` (`ALL`, `Coffee`, `Brunch`, `Dinner`, `Beach`, `Nightlife`, `Coworking`, `Sightseeing`, `Hiking`, `Shopping`, `Yoga`, `Wellness`, `Wine`, `Networking`).
   - Tabs: `0: Discover` (All public events), `1: Going` (RSVPed events), `2: My events` (Created by authenticated user).
2. **Create / Edit Event (`POST /events`, `PUT /events/:id`):**
   - Payload:
     ```json
     {
       "title": "string",
       "category": "COFFEE | BRUNCH | DINNER | BEACH | NIGHTLIFE | COWORKING | SIGHTSEEING | HIKING | SHOPPING | YOGA | WELLNESS | WINE | NETWORKING",
       "description": "string",
       "date": "YYYY-MM-DD",
       "startTime": "h:mm a (e.g. 10:00 AM)",
       "endTime": "h:mm a (e.g. 11:30 AM)",
       "city": "string",
       "country": "string",
       "meetingPoint": "string",
       "maxAttendees": 8,
       "languages": ["English"],
       "minAge": 18,
       "maxAge": null,
       "isPaid": false,
       "isOpenToJoin": true,
       "coverPhoto": "file or url"
     }
     ```
3. **Event Interactions:**
   - Join: `POST /events/:id/join`
   - Delete: `DELETE /events/:id`
   - Who's Coming / Attendee List: `GET /events/:id/attendees`
   - Host kick attendee: `DELETE /events/:id/attendees/:userId`
   - Bookmark: `POST /events/:id/bookmark`

#### C. Trips Feature Flow
1. **Trips Feed (`GET /trips`):**
   - Tabs: `0: My Trips`, `1: Discover` (Community trips with overlapping dates).
2. **Create / Edit Trip (`POST /trips`, `PUT /trips/:id`):**
   - Cross-field validation: `startDate <= endDate`. If `startDate` changes past `endDate`, `endDate` is reset to null.
   - Payload:
     ```json
     {
       "title": "string (defaults to 'Trip to <city>')",
       "city": "string",
       "country": "string",
       "startDate": "YYYY-MM-DD",
       "endDate": "YYYY-MM-DD",
       "travelStyles": ["string"],
       "lookingFor": ["string"],
       "description": "string",
       "isPublic": true,
       "coverPhoto": "file or url"
     }
     ```

#### D. Match & Discovery Deck
1. **Card Deck Feed (`GET /matches`):**
   - Query parameters: `livingIn`, `travellingTo`, `minAge`, `maxAge`, `dateFrom`, `dateTo`, `interests` (comma-separated), `languages` (comma-separated).
2. **Swipe Actions:**
   - Swipe Right (Connect): `POST /matches/:userId/connect`
   - Swipe Left (Pass): `POST /matches/:userId/pass`
3. **Safety / Moderation:**
   - Report User: `POST /reports` (`{"reportedUserId": "string", "reason": "string", "details": "string", "alsoBlock": boolean}`)
   - Block User: `POST /users/:id/block`

#### E. Direct Messaging & Chat
1. **Send Message (`POST /chats/:chatId/messages` or WebSocket `chat:send_message`):**
   - Payload: `{"chatId": "string", "recipientId": "string", "type": "text | image | file", "content": "string", "attachment": file}`
2. **Message History (`GET /chats/:chatId/messages`):** Paginated message array with timestamps.

#### F. Friends & Connection Requests
1. **Friends List (`GET /friends`):** List of accepted connections.
2. **Suggested Friends (`GET /friends/suggested`):** Recommended travelers based on overlapping trips and styles.
3. **Connection Requests (`GET /friends/requests`):**
   - Accept: `POST /friends/requests/:id/accept`
   - Decline: `POST /friends/requests/:id/decline`

#### G. Explore & Curated Places
1. **Curated Places (`GET /places`):**
   - Query parameters: `category`, `amenities` (comma-separated), `price` (`Any`, `€`, `€€`, `€€€`), `minRating` (e.g. `4.0`, `4.5`), `sort` (`nearest` or `topRated`), `lat`, `lng`.
2. **Place Reviews (`POST /places/:id/reviews`):**
   - Payload: `{"rating": float (1.0 - 5.0), "comment": "string", "photos": file[]}`

#### H. Profile & Settings Management
1. **Profile Details (`GET /users/profile`, `PATCH /users/profile`):**
   - Payload: `{"name": "string", "dateOfBirth": "YYYY-MM-DD", "city": "string", "country": "string", "about": "string"}`
2. **Profile Photos (`POST /users/profile/photos`):**
   - Multipart form: up to 6 photo files. Reordering support.
3. **Preferences (`PUT /users/preferences`):**
   - Payload: `{"languages": string[], "travelStyles": string[], "interests": string[]}`
4. **Privacy Settings (`PUT /users/privacy`):**
   - Payload: `{"locationVisibility": "exact | approximate | hide", "showAge": boolean, "showTrips": boolean, "allowSuggestions": boolean, "allowInvitations": boolean}`
5. **Notification Preferences (`PUT /users/notifications/settings`):**
   - Synchronization rule: Master toggle `all` controls child toggles (`matches`, `messages`, `events`, `offersAndUpdates`). If all child toggles turn off, master turns off.
6. **Blocked Users (`GET /users/blocked`, `DELETE /users/blocked/:userId`):**
7. **Delete Account (`DELETE /users/me`):**
   - Requires password verification in payload: `{"password": "string"}`.

---

## 2. YOUR AUDIT TASKS IN THIS BACKEND CODEBASE

You must thoroughly explore and analyze this backend repository:

1. **Routing & Endpoints Discovery:**
   - Scan all route files, controllers, handlers, annotations, and API gateways.
   - Determine the exact base URL path prefix (e.g. `/api/v1`, `/`, etc.).
   - List every route, HTTP verb, middleware guards (auth, rate-limit, validation).

2. **Schema & DTO Inspection:**
   - Inspect data models (Prisma, TypeORM, Mongoose, SQLAlchemy, Django ORM, Sequelize, etc.).
   - Inspect request validation schemas (Zod, Joi, class-validator, Pydantic, Express-validator, Marshmallow).
   - Document field names (e.g., check for naming convention differences: `camelCase` vs `snake_case`, `dob` vs `dateOfBirth`, `max_attendees` vs `maxAttendees`).

3. **Authentication & Token Handling:**
   - Determine JWT token expiration, payload structure (e.g. `userId`, `sub`, `email`, `role`).
   - Check how refresh tokens are handled (cookie vs body vs header).
   - Verify token refresh endpoint and payload.

4. **File / Media Uploads:**
   - Determine how file uploads are accepted (`multipart/form-data` field names: e.g. `photos`, `file`, `avatar`, `cover_photo`).
   - Check file size limits, allowed MIME types, and destination (AWS S3, Cloudinary, local disk).

5. **Error Handling & Response Envelope Audit:**
   - Inspect the global exception filter / error-handling middleware.
   - Does the backend return a uniform envelope (e.g. `{ "success": boolean, "data": any, "message": string, "errors": any[] }`)?
   - **CRITICAL AUDIT:** Identify unhandled exceptions or missing edge-case validations:
     - Duplicate email registration (returns 409 Conflict vs 500 Internal Error?).
     - Invalid / expired JWT (returns 401 Unauthorized vs 403 vs 500?).
     - Validation failure (returns 422 Unprocessable Entity vs 400 Bad Request with field error map?).
     - Resource not found (returns 404 with clean message?).
   - If any error handling is missing, buggy, or lacks a standardized response envelope, **provide the exact code patch** in your output.

---

## 3. REQUIRED OUTPUT: `BACKEND_INTEGRATION_SPEC.md`

Produce a comprehensive, structured Markdown file saved as `BACKEND_INTEGRATION_SPEC.md` in the repository root (and `.artifacts/` if present). The document must follow this exact structure:

```markdown
# Seluna Backend Integration Contract & Verification Specification

## 1. Global API Configuration
- **Base URL Prefix:** (e.g. `http://localhost:5000/api/v1` or production URL)
- **Standard Response Envelope Format:**
  ```json
  {
    "success": true,
    "statusCode": 200,
    "message": "Operation successful",
    "data": {}
  }
  ```
- **Standard Error Envelope Format:**
  ```json
  {
    "success": false,
    "statusCode": 400,
    "message": "Validation failed",
    "errors": [
      { "field": "email", "message": "Email is already registered" }
    ]
  }
  ```
- **Authentication Scheme:** `Bearer <JWT_ACCESS_TOKEN>` in `Authorization` header.

## 2. Discrepancy & Gap Analysis (Backend vs Flutter Client)
| Feature | Client Assumption | Actual Backend Implementation | Discrepancy / Action Required |
| :--- | :--- | :--- | :--- |
| e.g. Login | `POST /auth/login` | `POST /api/v1/auth/signin` | Route mismatch: Flutter endpoint must be updated to `/auth/signin` OR backend route aliased |
| e.g. Register | `travelStyles: string[]` | `travel_styles: string[]` | Key casing mismatch: Flutter model must serialize to `travel_styles` |
| e.g. Upload | `photos[]` (multipart) | `images` (max 5) | Limit mismatch: Backend accepts max 5, client allows 6. Update needed |

## 3. Required Backend Patches & Error Handling Enhancements
*(Provide exact code snippets for any missing error handlers, status codes, or middleware improvements in the backend codebase so the team can copy-paste them immediately).*

## 4. Feature-by-Feature API Catalog
*(For EACH of the 10 features: Auth, Events, Trips, Match Deck, Messaging, Friends, Explore Places, Profile, Privacy, Settings)*:

### [Feature Name] - [Endpoint Name]
- **Route:** `[METHOD] /path`
- **Auth Required:** `Yes / No`
- **Request Headers:**
- **Query Parameters:** (if applicable, with types and defaults)
- **Request Body (JSON or Multipart):**
  - Table of fields: `name`, `type`, `required`, `validation`, `description`.
  - Concrete JSON Request Example.
- **Success Response (200 / 201):**
  - Full concrete JSON Response Example matching real DB output.
- **Possible Error Statuses & Envelopes:**
  - `400 / 422`: Validation error structure.
  - `401`: Unauthorized structure.
  - `404`: Resource not found structure.
  - `409`: Conflict structure.

## 5. Machine-Readable Flutter Code-Generation Metadata
*(Provide structured YAML or JSON blocks containing the exact Dart Model classes and Dio Retrofit / Repository signatures needed by the Flutter app).*

## 6. Two-Way Execution Protocol
*(Instructions explaining how the Flutter agent will consume this spec, generate the code, and return `INTEGRATION_EXECUTION_REPORT.md` back to the backend).*
```

---

## 4. EXECUTION RULES
1. Ground your analysis strictly in the real code of this backend repository. Do not hallucinate routes or schemas that do not exist.
2. If an endpoint requested by the frontend does not exist in the backend, clearly flag it under **"Missing Backend Endpoints"** with the recommended controller/service boilerplate to create it.
3. Be brutally thorough with data types, nullability, enums, and nested arrays.
4. Save the generated document as `BACKEND_INTEGRATION_SPEC.md`.
```

---

## Automated Two-Way Integration Protocol Workflow

When you run this prompt, the end-to-end integration loop proceeds as follows:

```mermaid
flowchart TD
    A["1. Run Master Scraper Prompt in Backend Repo"] --> B["2. Backend Agent Audits Code & Produces BACKEND_INTEGRATION_SPEC.md"]
    B --> C["3. Send BACKEND_INTEGRATION_SPEC.md to Flutter Repo"]
    C --> D["4. Flutter Agent executes Automated Integration"]
    D --> E["- Updates ApiEndpoint.dart\n- Updates Dio ApiInterceptor\n- Generates/Updates Models fromJson/toJson\n- Updates Repositories & Controllers"]
    E --> F["5. Flutter Agent outputs INTEGRATION_EXECUTION_REPORT.md"]
    F --> G["6. Send Report to Backend if any API patches or edge-cases remain"]
```

### Next Step:
Copy the prompt above and provide it to your backend AI agent. Once `BACKEND_INTEGRATION_SPEC.md` is generated by the backend agent, bring it into this Flutter workspace, and I will execute the complete frontend integration automatically!
