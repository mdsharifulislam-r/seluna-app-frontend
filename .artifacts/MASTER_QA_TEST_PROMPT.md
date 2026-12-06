# MASTER QA AUTOMATION & TEST EXECUTION PROMPT
**Framework:** Flutter (GetX / Dio) · **Platform:** Android & iOS · **Backend:** Express / TypeScript / MongoDB  
**Author:** Antigravity DeepMind Agent · **Version:** 2.0 (Post-Session Fix)  
**Target Output Artifact:** `TEST_EXECUTION_RESULTS.md`

---

## 📌 INSTRUCTIONS FOR THE QA TESTER / AGENT

> **Role:** You are a Principal Mobile QA Automation Engineer and Security Auditor.  
> **Goal:** Execute a structured, end-to-end black-box and white-box test of the entire Seluna Flutter application against the backend integration contract.  
> **Input Artifacts:**  
> - `lib/` codebase tree (Controllers, Repositories, Models, Screens)  
> - `BACKEND_INTEGRATION_SPEC.md`  
> - `DEVICE_TESTING_AND_ISSUES_REPORT.md`  
>
> **Execution Rule:**  
> 1. Do NOT test authentication entry from scratch on every run. Assume the pre-conditions below are active.  
> 2. Organize testing hierarchy strictly: **Feature ➔ Page ➔ Function / User Action ➔ API Call**.  
> 3. Record all API status codes, request payloads, response bodies, and error stacks so the backend team can debug instantly.  
> 4. Calculate an exact **Test Score (0–100%)**, count **Total Pages (Passed/Failed)**, and list **Working vs. Broken APIs**.  
> 5. Output the result into a clean, standalone markdown file: `TEST_EXECUTION_RESULTS.md`.

---

## 0. PRE-CONDITIONS & SESSION PERSISTENCE (VERIFIED)

```yaml
Pre-conditions:
  User State: Registered, OTP-Verified, and Authenticated
  Email: device_tester_live@seluna.com
  Role: USER
  Status: active
  Session Persistence: ENABLED (TokenManager + SharedPreferences)
  JWT Lifetime: 350 Days (lives until manual logout or expiry)
  App Cold Restart Behavior: Auto-navigates to MainBottomNavScreen (Home)
  Base API URL: http://127.0.0.1:5002/api/v1 (USB ADB Reverse) or http://10.10.26.164:5002/api/v1
```

---

## 1. FULL CODEBASE INVENTORY (PAGES, FUNCTIONS & APIS)

The application consists of **8 Core Features**, **47 Pages/Screens**, **115 Key Functions**, and **34 Distinct API Endpoints**.

### Feature 1: Authentication & Onboarding
* **Controllers:** `AuthController`, `SplashController`, `OnboardingController`
* **Repository:** `AuthRepository`
* **Screens (11):**
  1. `SplashScreen` (`/`)
  2. `OnboardingScreen` (`/onboarding`)
  3. `AuthWelcomeScreen` (`/auth/welcome`)
  4. `LoginScreen` (`/auth/login`)
  5. `RegisterScreen` (`/auth/register`)
  6. `ForgotPasswordScreen` (`/auth/forgot-password`)
  7. `OtpVerificationScreen` (`/auth/otp-verification`)
  8. `ResetPasswordScreen` (`/auth/reset-password`)
  9. `ProfileSetupNameScreen` (`/auth/onboarding/name`)
  10. `ProfileSetupPhotosScreen` (`/auth/onboarding/photos`)
  11. `ProfileSetupInterestsScreen` (`/auth/onboarding/interests`)
* **Functions & APIs (18):**
  - `SplashController._bootstrap()`: Checks `TokenManager.isAuthenticated`, routes to Home or Welcome.
  - `AuthController.submitLogin()` ➔ `POST /auth/login` (body: `{email, password}`)
  - `AuthController.submitRegister()` ➔ `POST /user` (body: `{email, password, name, location}`)
  - `AuthController.verifyOtp()` ➔ `POST /auth/verify-email` (body: `{email, oneTimeCode}`)
  - `AuthController.resendOtp()` ➔ `POST /auth/forget-password` (body: `{email}`)
  - `AuthController.submitForgotPassword()` ➔ `POST /auth/forget-password`
  - `AuthController.submitResetPassword()` ➔ `POST /auth/reset-password` (raw header `Authorization: <token>`)
  - `AuthController.submitOnboarding()` ➔ `POST /user/complete-onboarding/:id` (multipart: `name`, `interests[]`, `travel_styles[]`, `gallery`)
  - `AuthController.pickImage()`, `removeImage(index)`
  - Form validators: `Validators.email`, `Validators.password`, `Validators.required`

### Feature 2: Home Feed & Places
* **Controllers:** `HomeController`, `SeeAllController`, `DestinationDetailsController`
* **Repository:** `PlaceRepository`, `ProfileRepository`
* **Screens (4):**
  1. `HomeScreen` (BottomNav Tab 0)
  2. `SeeAllScreen` (`/home/see-all`)
  3. `DestinationDetailsScreen` (`/home/destination-details`)
  4. `PlaceDetailsScreen`
* **Functions & APIs (12):**
  - `HomeController.fetchHomeData()`
  - `PlaceRepository.getRecommendedPlaces()` ➔ `GET /user/recommended-places` (paginated)
  - `PlaceRepository.getTrendingDestinations()` ➔ `GET /user/trending-destinations` (paginated)
  - `PlaceRepository.getPopularEvents()` ➔ `GET /user/popular-events` (paginated)
  - `ProfileRepository.getRecentTravelers()` ➔ `GET /user/recent-travelers` (paginated)
  - `PlaceRepository.getPlaceDetails(id)` ➔ `GET /place/:id`
  - `ApiConstants.resolveMediaUrl()`: Resolves relative static paths (`/files/...`) and Google Photo references (`/api/v1/place/photo?name=...`)

### Feature 3: Match Deck & Social Connections
* **Controllers:** `MatchController`, `FriendsController`
* **Repository:** `MatchRepository`
* **Screens (4):**
  1. `MatchScreen` (BottomNav Tab 1)
  2. `MatchDetailsScreen` (`/match/details`)
  3. `FriendsScreen` (`/friends`)
  4. `ConnectionRequestsScreen` (`/friends/connection-requests`)
* **Functions & APIs (14):**
  - `MatchController.fetchMatchUsers()` ➔ `GET /user/match-users` (query: `minAge`, `maxAge`, `interests`, `languages`)
  - `MatchController.connectUser(userId)` ➔ `POST /user/match-action/:id` (body: `{"type": "Connect"}`)
  - `MatchController.passUser(userId)` ➔ `POST /user/match-action/:id` (body: `{"type": "Pass"}`)
  - `MatchRepository.getConnectionRequests()` ➔ `GET /user/connection-requests`
  - `MatchRepository.respondConnectionRequest(requestId, status)` ➔ `PATCH /user/connection-requests/:id` (body: `{"status": "accepted|rejected"}`)
  - `MatchController.applyFilters(...)`
  - Card swipe gesture handler & animation controller

### Feature 4: Trips Itinerary & Discover
* **Controllers:** `TripsController`, `CreateTripController`, `TripDetailsController`
* **Repository:** `TripRepository`
* **Screens (5):**
  1. `TripsScreen` (BottomNav Tab 2: My Trips / Discover / Matches)
  2. `TripDetailsScreen` (`/trip/details`)
  3. `CreateTripScreen` (`/trip/create`)
  4. `EditTripScreen` (`/trip/edit`)
  5. `TripCreatedScreen` (`/trip/created-success`)
* **Functions & APIs (16):**
  - `TripsController.fetchMyTrips()` ➔ `GET /trip`
  - `TripsController.fetchDiscoverTrips()` ➔ `GET /trip/discover`
  - `TripRepository.getTripDetails(id)` ➔ `GET /trip/:id`
  - `CreateTripController.submitCreateTrip()` ➔ `POST /trip` (multipart: `cover_image`, `gallery[]`, `title`, `traveling_address`, `start_date`, `end_date`, `budget`, `max_joiners`, `is_public`)
  - `TripRepository.updateTrip(id, data)` ➔ `PATCH /trip/:id`
  - `TripRepository.deleteTrip(id)` ➔ `DELETE /trip/:id`
  - Sub-tab switching: `My Trips` ⟷ `Discover` ⟷ `Trip Matches`

### Feature 5: Events & Meetups
* **Controllers:** `EventsController`, `CreateEventController`, `EventDetailsController`
* **Repository:** `EventRepository`
* **Screens (5):**
  1. `EventsScreen` (BottomNav Tab 3: Discover / Going / My Events)
  2. `EventDetailsScreen` (`/events/details`)
  3. `CreateEventScreen` (`/events/create`)
  4. `EditEventScreen`
  5. `WhosComingScreen` (`/events/whos-coming`)
* **Functions & APIs (15):**
  - `EventsController.fetchDiscoverEvents()` ➔ `GET /event/discover`
  - `EventsController.fetchGoingEvents()` ➔ `GET /event/going`
  - `EventsController.fetchMyEvents()` ➔ `GET /event`
  - `EventRepository.getEventDetails(id)` ➔ `GET /event/:id`
  - `EventRepository.joinEvent(id)` ➔ `POST /event/join/:id`
  - `EventRepository.getEventAttendees(id)` ➔ `GET /event/join-members/:id`
  - `CreateEventController.submitCreateEvent()` ➔ `POST /event` (multipart: `cover_image`, `title`, `location`, `start_date`, `end_date`, `startTime`, `endTime`, `max_joiners`)
  - `EventRepository.deleteEvent(id)` ➔ `DELETE /event/:id`

### Feature 6: Messaging & Chat
* **Controllers:** `MessageController`, `ChatController`
* **Repository:** `ChatRepository`
* **Screens (2):**
  1. `MessageScreen` (BottomNav Tab 4: Matches row & active chats)
  2. `ChatScreen` (`/chat`)
* **Functions & APIs (10):**
  - `MessageController.fetchChatList()` ➔ `GET /chat`
  - `ChatController.openChat(otherUserId)` ➔ `POST /chat/:otherUserId`
  - `ChatController.fetchMessages(chatId)` ➔ `GET /message/:chatId`
  - `ChatController.sendMessage(chatId, text)` ➔ `POST /message` (body: `{chat: chatId, message: text}`)
  - Socket.IO client: Handshake, `join_room`, `send_message`, `receive_message` listener

### Feature 7: Profile, Settings & Account Management
* **Controllers:** `ProfileController`, `NotificationSettingsController`, `BlockedMembersController`, `DeleteAccountController`
* **Repository:** `ProfileRepository`
* **Screens (10):**
  1. `ProfileScreen` (`/profile`)
  2. `EditProfileScreen` (`/profile/edit`)
  3. `EditPhotosScreen` (`/profile/edit-photos`)
  4. `EditPreferencesScreen` (`/profile/edit-preferences`)
  5. `EditPrivacyScreen` (`/profile/privacy`)
  6. `NotificationSettingsScreen` (`/profile/notification-settings`)
  7. `BlockedMembersScreen` (`/profile/blocked-members`)
  8. `ChangePasswordScreen` (`/change-password-screen`)
  9. `HelpSupportScreen` (`/profile/help-support`)
  10. `DeleteAccountScreen` (`/profile/delete-account`)
* **Functions & APIs (22):**
  - `ProfileController.fetchRemoteProfile()` ➔ `GET /user/profile`
  - `ProfileController.updateProfile(data)` ➔ `PATCH /user/profile` (multipart/json-string: `name`, `gender`, `date_of_birth`, `living_address`, `traveling_address`, `bio`, `interests[]`, `languages[]`)
  - `ProfileController.savePhotos()` ➔ `PATCH /user/profile` (multipart files: `image`, `gallery[]`)
  - `NotificationSettingsController.saveSettings()` ➔ `PATCH /user/notification-settings`
  - `AuthController.submitChangePassword()` ➔ `POST /auth/change-password` (body: `{currentPassword, newPassword, confirmPassword}`)
  - `ProfileController.logout()`: Clears `TokenManager` (SecureStorage) and `SharedPreferences`, routes to `AppRoutes.authWelcome`.

### Feature 8: System, Navigation & Legal
* **Controllers:** `MainBottomNavController`, `SystemController`
* **Screens (6):**
  1. `MainBottomNavScreen` (`/main-bottom-nav-screen`)
  2. `CommunityGuidelinesScreen` (`/legal/community-guidelines`)
  3. `TermsConditionsScreen` (`/legal/terms-conditions`)
  4. `PrivacyPolicyScreen` (`/legal/privacy-policy`)
  5. `NoInternetScreen` (`/no-internet`)
  6. `MaintenanceScreen` (`/maintenance`)
* **Functions & APIs (8):**
  - `AuthRepository.getLegal(type)` ➔ `GET /disclaimer?type=Terms|Privacy|Guidelines`
  - Bottom navigation bar tab indexing and lazy loading

---

## 2. BLACK-BOX TEST SUITE (FUNCTIONAL & USER EXPERIENCE)

| Test ID | Feature & Screen | Action / Scenario | Input Data | Expected UI Behavior |
|:---|:---|:---|:---|:---|
| **BB-01** | Splash / Launch | Cold launch with stored token | Token present in SecureStorage | Auto-navigates to Home; no Welcome/Login flicker. |
| **BB-02** | Splash / Launch | Cold launch with expired token | Token `exp` < current time | Purges SecureStorage; navigates to Welcome/Login. |
| **BB-03** | Auth / Register | Missing confirm password | Email & Password filled; Confirm empty | Red error text: `"Confirm Password is required"`. |
| **BB-04** | Auth / Register | Password mismatch | Pass1: `Password123`, Pass2: `Password999` | Red error text: `"Passwords do not match"`. |
| **BB-05** | Auth / Register | Unchecked age checkbox | Tap 18+ checkbox to uncheck | Submit blocked; error snackbar displayed. |
| **BB-06** | Auth / Login | Valid login attempt | `device_tester_live@seluna.com` / `Password123` | Spinner shows ➔ lands on Home Feed. |
| **BB-07** | Onboarding Wizard | Display name entry | Step 1: "Amelia Watson" ➔ Continue | Smoothly slides to Step 2 (Photos). |
| **BB-08** | Home / Feed | Horizontal scroll destination carousel | Drag horizontally across cards | Carousel scrolls without jank; cards render images. |
| **BB-09** | Match / Deck | Tap Connect on top card | Tap heart/connect button | Card animates away; next card slides up. |
| **BB-10** | Match / Deck | Tap Pass on top card | Tap cross/pass button | Card flies off to the left; deck decrements. |
| **BB-11** | Trips / Feed | Toggle sub-tabs | Tap "Discover" then "My Trips" | Tab indicator shifts; list switches seamlessly. |
| **BB-12** | Trips / Create | Missing dates or budget | Submit with empty `budget` | Form validator flags invalid input. |
| **BB-13** | Events / Feed | Toggle "Going" tab | Tap "Going" segment | Lists events user has joined. |
| **BB-14** | Messages / Chat | Send message in chat | Type "Hello there!" ➔ tap Send | Message bubble added instantly; input cleared. |
| **BB-15** | Profile / View | Verify member badge | View profile header | "Seluna Plus Member" and ACTIVE badge visible. |
| **BB-16** | Profile / Logout | Manual logout tap | Tap "Log out" button | Both SecureStorage & Prefs purged; returns to Welcome. |

---

## 3. WHITE-BOX TEST SUITE (INTERNALS, INTERCEPTORS & DATA SHAPES)

| Test ID | Module & Class | Code Path / Condition | Verified Assertion |
|:---|:---|:---|:---|
| **WB-01** | `TokenManager` | `isTokenExpired(token)` with future timestamp | Returns `false`. |
| **WB-02** | `TokenManager` | `isTokenExpired(token)` with past timestamp | Returns `true`. |
| **WB-03** | `TokenManager` | `isAuthenticated` with empty or null string | Returns `false` without throwing exception. |
| **WB-04** | `ApiInterceptor` | Request without `rawAuth` | Injects header `Authorization: Bearer <accessToken>`. |
| **WB-05** | `ApiInterceptor` | Request with `options.extra['rawAuth']` | Injects raw header `Authorization: <resetToken>` (no `Bearer`). |
| **WB-06** | `ApiInterceptor` | Response with `statusCode == 400 && suggestRoute != null` | Rejected as `ApiException(isUnverifiedAccount: true)`. |
| **WB-07** | `ApiInterceptor` | Response with HTTP 401 on authenticated endpoint | Automatically triggers `TokenManager.clear()`. |
| **WB-08** | `ApiConstants` | `resolveMediaUrl("places/ChIJ...photos/...")` | Returns URL containing `/api/v1/place/photo?name=...`. |
| **WB-09** | `ApiConstants` | `resolveMediaUrl("/image/avatar-123.jpg")` | Returns `{HOST}/files/image/avatar-123.jpg`. |
| **WB-10** | `TripModel` | `Trip.fromJson(...)` with `snake_case` keys | Accurately deserializes `start_date`, `max_joiners`, etc. |
| **WB-11** | `EventModel` | `EventModel.fromBackendJson(...)` | Maps `startTime`/`endTime` and sets `isAuthor` if matching `_id`. |
| **WB-12** | `AuthRepository`| `register(...)` payload | Must contain `location: {type: 'Point', coordinates: [0.0, 0.0]}`. |

---

## 4. TEST EXECUTION PROCEDURE FOR THE QA AGENT

When this prompt is executed, carry out the testing in 3 sequential phases:

### Phase 1: Static Codebase & Test Suite Verification
1. Run `flutter analyze lib` and ensure `0 compilation errors`.
2. Run `flutter test` and confirm all 19 unit & widget tests pass (`19/19`).

### Phase 2: Staged Feature Execution on Device / Test Bed
Execute tests in the following optimal sequence:
1. **App Bootstrap & Session Check:** Verify cold start loads Home directly.
2. **Bottom Navigation Tab 0 (Home Feed):** Test Places, Destinations, and Events feeds.
3. **Bottom Navigation Tab 1 (Match Feed):** Test Match Deck fetching, card swipe, Connect, and Pass.
4. **Bottom Navigation Tab 2 (Trips Feed):** Test My Trips, Discover Trips, and details.
5. **Bottom Navigation Tab 3 (Events Feed):** Test Discover, Going, and Attendee view.
6. **Bottom Navigation Tab 4 (Messages Feed):** Test Recent Matches row and Chat list.
7. **Profile Management:** Test Profile details, Preferences, Photos, and Settings.
8. **Auth Error Handlers & Validations:** Test input checks, mismatch banners, and 401 session expiration handling.

### Phase 3: Network & API Health Capture
For every executed function, capture the network interaction into the API Tracking Table:
- Endpoint URL & HTTP Method
- Query / Body Payload
- HTTP Status Code
- Latency (ms)
- Schema Conformance (Matches spec: YES / NO)
- Error payload / Stack trace if failing

---

## 5. AUTOMATED TEST SCORING RUBRIC (100 POINTS)

Calculate the final score based on the rubric below:

$$\text{Final Score} = S_{\text{func}} + S_{\text{api}} + S_{\text{session}} + S_{\text{ui}}$$

1. **Functional Correctness ($S_{\text{func}}$ - Max 40 Points):**
   - 40 points: All 47 pages and 115 functions perform as expected without crashes.
   - Deduct 2 points for every minor UI defect or unresponsive secondary control.
   - Deduct 8 points for any blocking screen crash.

2. **API Contract & Backend Alignment ($S_{\text{api}}$ - Max 30 Points):**
   - 30 points: All 34 endpoints conform to `BACKEND_INTEGRATION_SPEC.md` (`snake_case`, GeoJSON location, singular resource paths).
   - Deduct 3 points for any endpoint schema mismatch.
   - Deduct 5 points for any broken/unreachable API.

3. **Session & Security Persistence ($S_{\text{session}}$ - Max 15 Points):**
   - 15 points: Cold restart maintains login; JWT expiry checked; token auto-injected; manual logout purges credentials.
   - Deduct 10 points if restart boots user back to login.

4. **UI/UX & Display Robustness ($S_{\text{ui}}$ - Max 15 Points):**
   - 15 points: Zero layout overflows (`RenderFlex`), smooth 60fps animations, keyboard does not occlude buttons.
   - Deduct 3 points per overflow error.

---

## 6. REQUIRED OUTPUT STRUCTURE FOR `TEST_EXECUTION_RESULTS.md`

The generated report must strictly adhere to this structure:

```markdown
# Seluna Mobile App QA Test Execution Results

## 1. Overall QA Score & Status
- **Final QA Score:** [X] / 100 ([Grade: A+/A/B/C])
- **Total Pages Audited:** [47] | Passed: [X] | Failed: [Y]
- **Total Functions Audited:** [115] | Working: [X] | Needs Backend Fix: [Y]
- **Total APIs Verified:** [34] | Operational: [X] | Offline / Mismatch: [Y]

## 2. Executive Summary & Verification Highlights
[Summary of flows executed, session persistence verification, and device behavior]

## 3. Staged Feature Test Results
### Feature 1: Authentication & Onboarding
### Feature 2: Home Feed & Places
### Feature 3: Match Deck & Swiping
### Feature 4: Trips Itinerary
### Feature 5: Events & Meetups
### Feature 6: Messaging & Chat
### Feature 7: Profile & Settings
### Feature 8: System & Legal

## 4. API Tracking & Health Matrix
| # | Feature | Endpoint | Method | Status Code | Latency | Working? | Notes / Error Message |

## 5. Backend Issues & Action Items List
[Exhaustive list of any failing APIs, missing MongoDB fields, or schema mismatches with curl repro commands]
```
