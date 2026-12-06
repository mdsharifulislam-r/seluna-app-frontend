# FLUTTER ALIGNMENT & RE-INTEGRATION MASTER PROMPT
**Target Workspace:** `c:\Mosaidur\Projects\nmbh5858`  
**Client Framework:** Flutter (GetX / Dio) · **Platform:** Android & iOS  
**Backend Reference:** `BACKEND_FIXES_COMPLETION_REPORT.md`  
**Base URL:** `https://shariful5003.binarybards.online/api/v1`  
**Author / Ingestion Agent:** Antigravity DeepMind Agent  

---

## 📌 INSTRUCTIONS FOR ANTIGRAVITY (FLUTTER AGENT)

> **Role:** You are the Lead Mobile Systems Engineer for the Seluna Flutter application.  
> **Trigger:** The backend team has completed all 17 backend fixes, mounted missing endpoints, and supplied the `BACKEND_FIXES_COMPLETION_REPORT.md` document.  
> **Goal:** Ingest the backend report, update all affected Flutter controllers, repositories, and models, verify end-to-end functionality against `https://shariful5003.binarybards.online/api/v1`, and deliver a final verification report with a **100/100 QA score**.  

---

## 1. SEQUENTIAL RE-INTEGRATION TASKS FOR FLUTTER

### Task 1: Wire Notification Settings
* **Files:** `lib/features/profile/data/repository/profile_repository.dart`, `notification_settings_controller.dart`, `notification_settings_screen.dart`
* **Action:** Connect `saveSettings()` to `PATCH /user/notification-settings` with `{ push_notifications, email_notifications, match_alerts, trip_updates }`. Verify persistence and remove mock/fallback flags.

### Task 2: Wire Trip Updating
* **Files:** `lib/features/trips/data/repository/trip_repository.dart`, `edit_trip_controller.dart`, `trip_details_screen.dart`
* **Action:** Connect edit trip submission to `PATCH /trip/:id` with multipart updates. Confirm response is parsed into `TripModel`.

### Task 3: Wire Account Deletion
* **Files:** `lib/features/profile/presentation/controller/delete_account_controller.dart`, `delete_account_screen.dart`
* **Action:** Connect `submitDeleteAccount()` to `DELETE /user/profile`. Upon successful response, invoke `ProfileController.logout()` to purge `TokenManager` and `SharedPreferences` and navigate to `AppRoutes.authWelcome`.

### Task 4: Wire Resend OTP
* **Files:** `lib/features/auth/data/repository/auth_repository.dart`, `auth_controller.dart`, `otp_verification_screen.dart`
* **Action:** Point `resendOtp()` to `POST /auth/resend-otp` with `{ email }`. Maintain active 60s countdown timer.

### Task 5: Handle HTTP 403 Unverified Account
* **Files:** `lib/core/network/api_interceptor.dart`, `auth_controller.dart`
* **Action:** Update `ApiInterceptor` to catch `statusCode == 403 && body['code'] == 'ACCOUNT_NOT_VERIFIED'`, extracting `email` and auto-navigating to `AppRoutes.otpVerification`.

### Task 6: Wire Mutual Match Celebration
* **Files:** `lib/features/match/presentation/controller/match_controller.dart`, `match_screen.dart`
* **Action:** When `POST /user/match-action/:id` returns `{ "data": { "is_match": true, "chat_id": "..." } }`, trigger `CommonDialog.showMatch(...)` celebration popup with options to "Chat Now" or "Keep Swiping".

### Task 7: Wire Event Leave
* **Files:** `lib/features/events/data/repository/event_repository.dart`, `event_details_controller.dart`
* **Action:** Connect "Leave Event" button to `POST /event/leave/:id`. Decrement attendee count and update `isJoined = false`.

### Task 8: Wire Friends & Blocked Members Lists
* **Files:** `lib/features/friends/presentation/screen/friends_screen.dart`, `blocked_members_screen.dart`
* **Action:** Connect to `GET /user/friends` and `GET /user/blocked-members`. Render live avatars and unblock actions.

---

## 2. VERIFICATION & TEST CRITERIA

After applying the re-integration updates:
1. Run `flutter analyze lib` to verify `0 compilation errors`.
2. Run `flutter test` and confirm all 19 unit & widget tests pass (`19/19`).
3. Run `dart .artifacts/qa_api_runner.dart` against `https://shariful5003.binarybards.online/api/v1` and confirm **all 34 API endpoints return operational HTTP 200/201/204 status codes**.
4. Test live on device (`OnePlus 7 Pro`):
   - Cold reboot persists session.
   - Settings save and persist remotely.
   - Trip edits update in real time.
5. Generate `FINAL_INTEGRATION_VERIFICATION.md` demonstrating a **100/100 score**.

