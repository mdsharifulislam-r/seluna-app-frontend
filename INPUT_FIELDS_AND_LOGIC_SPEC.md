# Seluna Travel App - Complete Frontend Input Fields, Behaviors, Inter-dependencies & Business Logic Specification

> **Purpose:** This specification provides an exhaustive, field-by-field audit of all user input mechanisms, UI controls, validation rules, cross-field inter-dependencies, state transitions, and expected backend API contracts throughout the **Seluna** (Solo Female Travel Companion) application. Backend engineers can use this document directly to build and verify API endpoints, data validation schemas (e.g. Zod, Joi, class-validator, Pydantic), and database models.

---

## Table of Contents
1. [Global Architectural & Validation Standards](#1-global-architectural--validation-standards)
2. [Reusable Input Component Specifications](#2-reusable-input-component-specifications)
3. [Authentication & Profile Setup Flow](#3-authentication--profile-setup-flow)
   - 3.1 Login Screen (`/auth/login`)
   - 3.2 Registration Screen (`/auth/register`)
   - 3.3 Forgot Password Screen (`/auth/forgot-password`)
   - 3.4 OTP Verification Screen (`/auth/otp-verification`)
   - 3.5 Reset Password Screen (`/auth/reset-password`)
   - 3.6 Change Password Screen (`/change-password-screen`)
   - 3.7 Onboarding Step 1: Display Name (`/auth/onboarding/name`)
   - 3.8 Onboarding Step 2: Photo Uploads (`/auth/onboarding/photos`)
   - 3.9 Onboarding Step 3: Travel Styles & Interests (`/auth/onboarding/interests`)
4. [Events Feature Flow](#4-events-feature-flow)
   - 4.1 Events Feed & Filters (`/events`)
   - 4.2 Create & Edit Event Multi-Step Wizard (`/events/create`)
   - 4.3 Event Details & Member Interactions (`/events/details`, `/events/whos-coming`)
5. [Trips Feature Flow](#5-trips-feature-flow)
   - 5.1 Trips Feed & Tabs (`/trips`)
   - 5.2 Create Trip Multi-Step Wizard (`/trip/create`)
   - 5.3 Edit Trip Screen (`/trip/edit`)
   - 5.4 Trip Details Inline Modal Edit (`/trip/details`)
6. [Match & Discovery Flow](#6-match--discovery-flow)
   - 6.1 Swipe Card Deck Interactions (`/match`)
   - 6.2 Match Filter Modal (`MatchFilterBottomSheet`)
   - 6.3 User Reporting & Blocking (`MatchReportBottomSheet` & Block Dialog)
7. [Direct Messaging & Chat Feature](#7-direct-messaging--chat-feature)
   - 7.1 Chat Message Composition & Attachments (`/chat`)
8. [Friends & Connection Requests Flow](#8-friends--connection-requests-flow)
   - 8.1 Friends & Suggested List (`/friends`)
   - 8.2 Connection Requests Management (`/friends/connection-requests`)
   - 8.3 Friend Details Screen (`/friends/details`)
9. [Explore & Curated Places Flow](#9-explore--curated-places-flow)
   - 9.1 Explore Place Listing & Sorting (`/explore/list`)
   - 9.2 Explore Filter Modal (`ExploreFilterBottomSheet`)
   - 9.3 Place Details & Community Actions (`/explore/details`)
10. [Profile & Account Settings Management](#10-profile--account-settings-management)
    - 10.1 Edit Personal Profile Details (`/profile/edit`)
    - 10.2 Edit Profile Photos (`/profile/edit-photos`)
    - 10.3 Edit Travel Preferences (`/profile/edit-preferences`)
    - 10.4 Edit Privacy & Visibility Settings (`/profile/privacy`)
    - 10.5 Notification Settings (`/profile/notification-settings`)
    - 10.6 Blocked Members Management (`/profile/blocked-members`)
    - 10.7 Delete Account Screen (`/profile/delete-account`)
    - 10.8 App Level Settings (`/settings`)
11. [Master Backend API Mapping Matrix](#11-master-backend-api-mapping-matrix)

---

## 1. Global Architectural & Validation Standards

### 1.1 Networking & Security Conventions
- **Base Client:** Dio with `ApiInterceptor` attaching `Authorization: Bearer <accessToken>` when a token exists in `SecureStorageService`.
- **Timeouts:** 60 seconds (`connectTimeout` & `receiveTimeout`).
- **Data Exchange:**
  - Standard JSON requests: `Content-Type: application/json`
  - Media/File Uploads: `multipart/form-data`
- **State Management:** GetX Controllers (`BaseController` extending `GetxController`) utilizing reactive observables (`RxBool`, `RxString`, `RxInt`, `RxList`, `Rxn<T>`).
- **Local Persistence:**
  - `SharedPreferencesService`: General user state, app configs, temporary preferences, mock user model (`user`).
  - `SecureStorageService`: Encrypted storage for `access_token` and `refresh_token`.

### 1.2 Core Built-in Validation Rules (`Validators.dart`)
1. **Required:**
   - Null or whitespace trimmed empty check (`value.trim().isEmpty`).
   - Default error: `"$field is required"`.
2. **Email Address (`Validators.email`):**
   - Must not be empty.
   - Must contain exactly 1 `@` symbol (`parts.length == 2`).
   - Username portion must not be empty.
   - Domain portion must contain at least 1 `.` (period), and must not start or end with `.`.
   - Error: `"Enter a valid email address"`.
3. **Password (`Validators.password`):**
   - Must not be empty.
   - Minimum length: **8 characters** (`value.length >= 8`).
   - Error: `"Password must be at least 8 characters"`.
4. **Password Confirmation:**
   - Evaluated on the client: `confirmPassword == password`.
   - Error: `"Passwords do not match"` or `"Password Doesn't match"`.

---

## 2. Reusable Input Component Specifications

| Component Name | Dart File | Key Input Properties | UI / Behavioral Features |
| :--- | :--- | :--- | :--- |
| **`CommonTextField`** | `lib/component/text_field/common_text_field.dart` | `controller`, `label`, `hint`, `validator`, `obscureText`, `keyboardType`, `textInputAction`, `maxLines`, `readOnly`, `inputFormatters`, `showPasswordToggle`, `autoValidateMode` | Automated password eye toggle (`obscureText: true`), custom prefix/suffix widgets, auto-validation mode (`AutovalidateMode.onUserInteraction`), custom border radius (16.0 default), dynamic font scaling via `flutter_screenutil`. |
| **`CommonPhoneTextField`** | `lib/component/text_field/common_phone_text_field.dart` | `controller`, `initialCountryCode` ('BD' default), `onChanged`, `onCountryChanged`, `validator` | Uses `intl_phone_field`. Outputs full E.164 formatted telephone number via `phone.completeNumber`. Searchable country picker dialog embedded. |
| **`CommonDropdown<T>`** | `lib/component/layout/common_dropdown.dart` | `items`, `value`, `onChanged`, `itemBuilder`, `validator`, `label`, `hint` | Form field dropdown wrapped with theme styles, down arrow indicator, error outlines. |
| **`CommonDatePicker`** | `lib/component/pickers/common_date_picker.dart` | `initialDate`, `minimumDate`, `maximumDate`, `title`, `confirmText`, `cancelText` | iOS-style Cupertino wheel date picker in a modal bottom sheet. Returns `Future<DateTime?>`. Formats typically as `yyyy-MM-dd` or `MMM d, yyyy`. |
| **`CommonTimePicker`** | `lib/component/pickers/common_time_picker.dart` | `initialTime`, `minuteInterval` (1 default), `title` | Cupertino 12-hour AM/PM time picker bottom sheet. Returns `Future<TimeOfDay?>`. Formatted as `h:mm a`. |
| **`CommonCountryPicker`** | `lib/component/pickers/common_country_picker.dart` | `selectedCountryCode`, `title`, `searchHint` | Searchable bottom sheet listing ISO country codes, flags, names, and dial codes. Popular countries pinned to horizontal chips (`BD`, `US`, `GB`, `IN`, `CA`, `AU`, `AE`). Returns `CountryModel(name, code, dialCode, flagEmoji)`. |
| **`CommonImagePicker`** | `lib/component/pickers/common_image_picker.dart` | `title`, `cameraLabel`, `galleryLabel` | Bottom sheet offering dual selection: Camera (`ImageSource.camera`) or Gallery (`ImageSource.gallery`). Returns `Future<XFile?>`. |
| **`CommonSwitch`** | `lib/component/switch/common_switch.dart` | `value`, `onChanged`, `activeColor`, `inactiveColor` | Custom animated toggle switch used in settings, privacy toggles, and event wizard. |
| **`CommonRadio<T>`** | `lib/component/layout/common_radio.dart` | `value`, `groupValue`, `onChanged`, `title` | Radio button with circular indicator. |
| **`CommonSearchBar`** | `lib/component/search_bar/common_search_bar.dart` | `controller`, `hintText`, `onChanged`, `onSubmitted`, `onClear` | Search bar with search prefix icon, clear button suffix, and debounced or submitted callback. |
| **`CommonRatingBar`** | `lib/component/rating_bar/common_rating_bar.dart` | `initialRating`, `maxRating` (5), `onRatingChanged` | Interactive 5-star rating selector for place and service reviews. |

---

## 3. Authentication & Profile Setup Flow

### 3.1 Login Screen
- **Route:** `/auth/login` (`AppRoutes.login`)
- **Controller:** `AuthController` (`AuthController.submitLogin`)
- **Form Key:** `loginFormKey`

#### Input Fields Table
| Field Label | Variable / Controller | Component | Data Type | Required? | Validation Rules | Behavior & UX |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Email** | `controller.emailController` | `CommonTextField` | String (email) | **Yes** | `Validators.email`: non-empty, contains 1 `@`, valid host dot domain. | Lowercase, email keyboard type (`TextInputType.emailAddress`), mail prefix icon. |
| **Password** | `controller.passwordController` | `CommonTextField` | String | **Yes** | `Validators.password`: non-empty, `>= 8` characters. | `obscureText: true`, password toggle icon suffix, lock prefix icon. |

#### Inter-dependencies & Business Logic
1. **Form Validation Trigger:** Tapping "Sign In" evaluates `loginFormKey.currentState.validate()`. If either Email or Password fails, inline error text displays and execution halts.
2. **Loading State:** `isLoading.value` disables duplicate taps and renders a loading spinner inside `CommonButton`.
3. **Payload / Backend Contract:**
   - **Method & Route:** `POST /auth/login` (via `AuthRepository.login`)
   - **Request Body:**
     ```json
     {
       "email": "user@example.com",
       "password": "Password123"
     }
     ```
   - **Response Handling:** Expects JWT token & user profile (`id`, `name`, `email`, `token`). Frontend writes user info to `SharedPreferences` and routes to `AppRoutes.mainBottomNavScreen`.
4. **Navigation Links:**
   - "Forgot Password?" -> Navigates to `/auth/forgot-password`.
   - "Continue with Google" -> OAuth Social login hook.
   - "Create one" -> Navigates to `/auth/register`.

---

### 3.2 Registration Screen
- **Route:** `/auth/register` (`AppRoutes.register`)
- **Controller:** `AuthController`
- **Form Key:** `registerFormKey`

#### Input Fields Table
| Field Label | Variable / Controller | Component | Data Type | Required? | Validation Rules | Behavior & UX |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Email** | `controller.emailController` | `CommonTextField` | String (email) | **Yes** | `Validators.email`: valid format, non-empty. | Prefix email icon, email keyboard. |
| **Password** | `controller.passwordController` | `CommonTextField` | String | **Yes** | `Validators.password`: length `>= 8` chars. | `obscureText: true`, password toggle suffix. |
| **Confirm Password** | `controller.confirmNewPasswordTEController` | `CommonTextField` | String | **Yes** | Must match `controller.passwordController.text`. Error: `"Passwords do not match"`. | `obscureText: true`, password toggle suffix. |
| **Age Confirmation** | `_isAgeConfirmed` | Circular Checkbox | Boolean | **Yes** | Must be checked (`true`). Error: `"Please agree to all terms and age confirmation."` | Custom circular toggle. Required age `>= 18`. |
| **Terms Agreement** | `_isTermsAgreed` | Circular Checkbox | Boolean | **Yes** | Must be checked (`true`). Error: `"Please agree to all terms and age confirmation."` | Required to accept Terms of Service & Privacy Policy. |

#### Inter-dependencies & Business Logic
1. **Password Match Validation:** `confirmNewPasswordTEController` validator reads `passwordController.text` in real-time. If user types passwords that differ, validation fails.
2. **Consent Gating:** Submit button `_submit()` blocks transition if `!_isAgeConfirmed || !_isTermsAgreed`, displaying `CommonSnackbar.showError`.
3. **Next Step:** Navigates to `/auth/otp-verification` with route argument `{'from': 'register'}` to verify email OTP before onboarding.

---

### 3.3 Forgot Password Screen
- **Route:** `/auth/forgot-password` (`AppRoutes.forgotPassword`)
- **Controller:** `AuthController`
- **Form Key:** `forgotPasswordFormKey`

#### Input Fields Table
| Field Label | Variable / Controller | Component | Data Type | Required? | Validation Rules | Behavior & UX |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Email** | `controller.emailController` | `CommonTextField` | String (email) | **Yes** | `Validators.email`: valid email format. | Shows email icon, auto-validates on user interaction. |

#### Inter-dependencies & Business Logic
1. `submitForgotPassword()` checks `forgotPasswordFormKey.currentState.validate()`.
2. Navigates to `/auth/otp-verification` with argument `{'from': 'forgot_password'}`.
3. **Backend Contract:**
   - **Method & Route:** `POST /auth/forgot-password`
   - **Request Body:** `{"email": "user@example.com"}`

---

### 3.4 OTP Verification Screen
- **Route:** `/auth/otp-verification` (`AppRoutes.otpVerification`)
- **Controller:** `AuthController`
- **Form Key:** `otpFormKey`

#### Input Fields Table
| Field Label | Variable / Controller | Component | Data Type | Required? | Validation Rules | Behavior & UX |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **6-Digit PIN** | `controller.otpController` | `Pinput` | String (6 digits) | **Yes** | `Validators.required(value, field: 'Code')`, length must be 6. | Numeric keyboard (`TextInputType.number`), haptic feedback on entry, gold focused border. |

#### Inter-dependencies & Business Logic
1. **60-Second Resend Countdown:** On screen init, a 60-second periodic timer begins. While `_secondsRemaining > 0`, the UI displays `Resend code in 0:XX`. When timer reaches 0, the text switches to an active "Resend code" button.
2. **Resend Code Action:** `_resendCode()` restarts the 60s countdown and triggers `POST /auth/resend-otp`.
3. **Flow Routing Branch:**
   - If argument `from == 'register'` -> Navigates to `/auth/onboarding/name` (Profile Setup Step 1).
   - If argument `from == 'forgot_password'` -> Navigates to `/auth/reset-password`.
4. **Backend Contract:**
   - **Method & Route:** `POST /auth/verify-otp`
   - **Request Body:** `{"email": "user@example.com", "otp": "123456"}`

---

### 3.5 Reset Password Screen
- **Route:** `/auth/reset-password` (`AppRoutes.resetPassword`)
- **Controller:** `AuthController`
- **Form Key:** `resetPasswordFormKey`

#### Input Fields Table
| Field Label | Variable / Controller | Component | Data Type | Required? | Validation Rules | Behavior & UX |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **New Password** | `controller.newPasswordTEController` | `CommonTextField` | String | **Yes** | `Validators.password` (`>= 8` chars). | Obscured, lock prefix icon. |
| **Confirm Password** | `controller.confirmNewPasswordTEController` | `CommonTextField` | String | **Yes** | Must match `newPasswordTEController.text`. Error: `"Passwords do not match"`. | Obscured, lock prefix icon. |

#### Inter-dependencies & Business Logic
1. Validates both fields; checks equality.
2. On success, displays `Password reset successfully` snackbar, clears controllers, and routes to `/auth/login`.
3. **Backend Contract:**
   - **Method & Route:** `POST /auth/reset-password`
   - **Request Body:** `{"email": "user@example.com", "newPassword": "NewPassword123"}`

---

### 3.6 Change Password Screen
- **Route:** `/change-password-screen` (`AppRoutes.changePassword`)
- **Controller:** `AuthController`
- **Form Key:** `changePasswordFormKey`

#### Input Fields Table
| Field Label | Variable / Controller | Component | Data Type | Required? | Validation Rules | Behavior & UX |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Current Password** | `controller.currentPasswordTEController` | `CommonTextField` | String | **Yes** | `Validators.required` non-empty. | Obscured. |
| **New Password** | `controller.newPasswordTEController` | `CommonTextField` | String | **Yes** | `Validators.password` (`>= 8` chars). | Obscured. |
| **Confirm New Password** | `controller.confirmNewPasswordTEController` | `CommonTextField` | String | **Yes** | Must match `newPasswordTEController.text`. Error: `"Password Doesn't match"`. | Obscured. |

#### Inter-dependencies & Business Logic
1. Validates form; asserts `newPasswordTEController.text == confirmNewPasswordTEController.text`.
2. **Backend Contract:**
   - **Method & Route:** `POST /change-password` (defined in `ApiEndpoint.changePassword`)
   - **Headers:** `Authorization: Bearer <token>`
   - **Request Body:**
     ```json
     {
       "oldPassword": "CurrentPassword123",
       "newPassword": "NewPassword456"
     }
     ```
3. Clears controllers and calls `Get.back()` on success.

---

### 3.7 Profile Setup - Step 1: Display Name
- **Route:** `/auth/onboarding/name` (`AppRoutes.onboardingName`)
- **Controller:** `AuthController`
- **Indicator:** `1 / 3`

#### Input Fields Table
| Field Label | Variable / Controller | Component | Data Type | Required? | Validation Rules | Behavior & UX |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Display Name** | `controller.nameController` | `CommonTextField` | String | **Yes** (if continuing) / **No** (if skipping) | `Validators.required(value, field: 'Display name')` on "Continue". | Prefix user icon. Hint: "Enter your name". |

#### Inter-dependencies & Business Logic
1. **Continue:** Validates name input is non-empty. Navigates to `/auth/onboarding/photos`.
2. **Skip:** Clears `nameController` and directly routes to `/auth/onboarding/photos`. Later fallback uses the prefix of the email address (e.g. `jane` from `jane@example.com`).

---

### 3.8 Profile Setup - Step 2: Photo Uploads
- **Route:** `/auth/onboarding/photos` (`AppRoutes.onboardingPhotos`)
- **Controller:** `AuthController`
- **Indicator:** `2 / 3`

#### Input Fields Table
| Field Label | Variable / Controller | Component | Data Type | Required? | Validation Rules | Behavior & UX |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Profile Photos** | `controller.selectedImages` | Grid of Dashed Pickers & Previews | `List<File>` | **Yes (Min 2)** / Max 6 | Must contain at least **2 photos** if pressing Continue. Error: `"Please upload at least 2 photos to continue."` | Picked via `ImagePicker.pickImage(ImageSource.gallery)`. Index 0 gets a gold Star icon (Primary Avatar). Delete 'X' button on each image. |

#### Inter-dependencies & Business Logic
1. **Photo Slot Limit:** Grid displays 6 slots. Slots `< count` display photos; slot `== count` displays an active "Add photo" dashed card; slots `> count` are disabled placeholders.
2. **Continue Button:** Checks `controller.selectedImages.length >= 2`. If valid, routes to `/auth/onboarding/interests`.
3. **Skip Button:** Bypasses validation and advances to `/auth/onboarding/interests`.

---

### 3.9 Profile Setup - Step 3: Travel Styles & Interests
- **Route:** `/auth/onboarding/interests` (`AppRoutes.onboardingInterests`)
- **Controller:** `AuthController`
- **Indicator:** `3 / 3`

#### Input Fields Table
| Category | Variable | Component | Data Type | Required? | Allowed Values / Options | Behavior & UX |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Travel Style** | `_selectedTravelStyles` | Multi-select Chips | `List<String>` | Optional | `Luxury`, `Budget`, `Backpacking`, `City Breaks`, `Beach Holidays`, `Wellness`, `Adventure`, `Digital Nomad` | Tap to toggle selection. Selected chips turn solid gold (`0xFFAC7E5D`). |
| **Interests** | `_selectedInterests` | Multi-select Chips | `List<String>` | Optional | `Beach`, `Cafes`, `Restaurants`, `Nightlife`, `Shopping`, `Hiking`, `Yoga`, `Wellness`, `Coworking`, `Culture`, `Food`, `Adventure`, `Photography`, `Wine`, `Relaxation` | Tap to toggle selection. Selected chips turn solid gold. |

#### Inter-dependencies & Business Logic
1. Tapping **Continue** or **Skip for now** invokes `AuthController.submitRegister()`.
2. **Backend Contract:**
   - **Method & Route:** `POST /auth/register` (multipart or JSON with photo references)
   - **Request Payload:**
     ```json
     {
       "name": "Jane Doe",
       "email": "jane@example.com",
       "password": "Password123",
       "travelStyles": ["Backpacking", "Digital Nomad"],
       "interests": ["Cafes", "Yoga", "Hiking"]
     }
     ```
   - *Plus binary photos if submitted as multipart.*
3. Saves authenticated session to storage and navigates to `AppRoutes.mainBottomNavScreen`.

---

## 4. Events Feature Flow

### 4.1 Events Feed & Filters
- **Route:** Main bottom navigation tab (Index 1)
- **Controller:** `EventsController`

#### Input Controls Table
| Control | Variable | Component | Data Type | Default | Options / Behavior |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Main Tab** | `selectedMainTab` | `CommonTabBar` | `int` | `0` | `0: Discover` (All events), `1: Going` (Joined events), `2: My events` (Created by current user). |
| **Category Filter** | `selectedCategory` | Horizontal Chips | `String` | `'ALL'` | `'ALL'`, `'Coffee'`, `'Brunch'`, `'Dinner'`, `'Beach'`, `'Nightlife'`, `'Coworking'`, `'Sightseeing'`, `'Hiking'`, `'Shopping'`, `'Yoga'`, `'Wellness'`, `'Wine'`, `'Networking'`. |
| **Bookmark** | `event.isBookmarked` | Icon Button | `bool` | `false` | Toggles bookmark state for the event ID (`toggleBookmark(id)`). |

---

### 4.2 Create & Edit Event Multi-Step Wizard
- **Route:** `/events/create` (`AppRoutes.createEvent`)
- **Controller:** `CreateEventController`
- **Indicator:** `Step X of 3`
- **Modes:** Create (`isEditMode = false`) or Edit (`isEditMode = true`, populates existing `EventModel`).

#### Step 1: Event Details
| Field Label | Variable / Controller | Component | Data Type | Required? | Validation / Formatting |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Title** | `controller.titleController` / `title` | `CommonTextField` | String | **Yes** | Non-empty string. Hint: `'Nyhavn morning coffee'`. |
| **Category** | `controller.selectedCategory` | Wrap of Chips | String (Enum) | **Yes** | Single select: `'COFFEE'`, `'BRUNCH'`, `'DINNER'`, `'BEACH'`, `'NIGHTLIFE'`, `'COWORKING'`, `'SIGHTSEEING'`, `'HIKING'`, `'SHOPPING'`, `'YOGA'`, `'WELLNESS'`, `'WINE'`, `'NETWORKING'`. |
| **About** | `controller.aboutController` / `about` | `CommonTextField` | String | **Yes** | Multiline text area (`maxLines: 5`). Description of activities and meetup goals. |

#### Step 2: When and Where
| Field Label | Variable / Controller | Component | Data Type | Required? | Validation / Formatting |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Date** | `controller.dateController` / `date` | `CommonTextField` + `CommonDatePicker` | String / Date | **Yes** | Read-only text field; opens Cupertino date picker. Formatted as API date `yyyy-MM-dd`. `minimumDate: today`. |
| **Starts** | `controller.startTimeController` / `startTime` | `CommonTextField` + `CommonTimePicker` | String / Time | **Yes** | Read-only; opens Cupertino time picker. Formatted as `h:mm a` (e.g. `10:00 AM`). |
| **Ends** | `controller.endTimeController` / `endTime` | `CommonTextField` + `CommonTimePicker` | String / Time | **Yes** | Read-only; opens Cupertino time picker. Formatted as `h:mm a` (e.g. `11:30 AM`). |
| **City** | `controller.cityController` / `city` | `CommonTextField` | String | **Yes** | Text input. Defaults to `'Copenhagen'`. |
| **Country** | `controller.countryController` / `country` | `CommonTextField` + `CommonCountryPicker` | String | **Yes** | Read-only; opens `CommonCountryPicker`. Defaults to `'Denmark'`. |
| **Meeting Point** | `controller.meetingPointController` / `meetingPoint` | `CommonTextField` | String | **Yes** | Venue or street address (e.g. `'Nyhavn harbour, by the yellow houses'`). |
| **How many can join** | `controller.maxJoinController` / `maxJoin` | `CommonTextField` | Integer | **Yes** | Numeric keyboard (`TextInputType.number`). Defaults to `'8'`. Max capacity limit. |

#### Step 3: Preferences & Safety
| Field Label | Variable / Controller | Component | Data Type | Required? | Validation / Formatting |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Cover Photo** | `controller.coverPhoto` | Photo Container + Remove button | String (URL/Path) | Optional | Banner image for the event. Has a default unsplash fallback. |
| **Languages** | `controller.selectedLanguages` | Multi-select Chips | `List<String>` | **Yes (Min 1)** | Defaults to `['English']`. Options: English, Danish, Swedish, Norwegian, German, Dutch, Spanish, French, Italian, Polish, Arabic, Portuguese, Hindi, Mandarin, Japanese, Korean, Russian, Turkish, Greek, Other. |
| **Min Age** | `controller.minAgeController` / `minAge` | `CommonTextField` | String / int | Optional | Defaults to `'18'`. |
| **Max Age** | `controller.maxAgeController` / `maxAge` | `CommonTextField` | String / int | Optional | Defaults to `'Any'`. |
| **Paid Tickets** | `controller.isPaid` | `CommonSwitch` | Boolean | **Yes** | Defaults to `false`. Toggle if event requires purchasing tickets/paying entry. |
| **Open to Join** | `controller.isOpenToJoin` | `CommonSwitch` | Boolean | **Yes** | Defaults to `true`. Toggle if anyone can RSVP directly or if approval is required. |

#### Step Wizard Navigation Logic
1. `nextStep()`: Increments `currentStep` from 1 -> 2 -> 3.
2. `previousStep()`: Decrements `currentStep` from 3 -> 2 -> 1. On Step 1, "Cancel" calls `Get.back()`.
3. `publish()`: On Step 3, button title is "Publish" (or "Update" in edit mode).
4. **Backend Contract:**
   - **Create:** `POST /events`
   - **Update:** `PUT /events/:id`
   - **Request Payload:**
     ```json
     {
       "title": "Nyhavn morning coffee",
       "category": "COFFEE",
       "description": "Slow Saturday coffee on the canal...",
       "date": "2026-08-23",
       "startTime": "10:00 AM",
       "endTime": "11:30 AM",
       "city": "Copenhagen",
       "country": "Denmark",
       "meetingPoint": "Nyhavn harbour, by the yellow houses",
       "maxAttendees": 8,
       "imageUrl": "https://...",
       "languages": ["English", "Danish"],
       "minAge": 18,
       "maxAge": null,
       "isPaid": false,
       "isOpenToJoin": true
     }
     ```

---

### 4.3 Event Details & Member Interactions
- **Route:** `/events/details` (`AppRoutes.eventDetails`)
- **Attendee Route:** `/events/whos-coming` (`AppRoutes.whosComing`)

#### User Interactions & Action Triggers
1. **Join Event Button:** Displayed when `!event.isMyEvent`. Triggers `POST /events/:id/join`.
2. **Directions Button:** Opens Google Maps navigation with destination `event.fullAddress ?? event.location`.
3. **Owner Menu (Three Dots):**
   - **Edit Event:** Navigates to `/events/create` passing `event` as route argument.
   - **Delete Event:** Calls `EventsController.deleteEvent(id)` -> triggers `DELETE /events/:id` and returns to event list.
4. **Who's Coming Screen (`WhosComingScreen`):**
   - Lists attendee count vs max limit (`GOING (X OF MAX Y)`).
   - Chat button on attendee row: opens `/chat` with attendee profile.
   - Delete/Remove button on attendee row: Host can kick attendee from event (`DELETE /events/:id/attendees/:userId`).

---

## 5. Trips Feature Flow

### 5.1 Trips Feed & Navigation
- **Route:** Main bottom navigation tab (Index 2)
- **Controller:** `TripsController`

#### Controls & Tabs
- `selectedIndex`:
  - `0`: "My Trips" (Trips created by user).
  - `1`: "Discover" (Community trips with overlapping dates).
- "Create Trip" FAB / Action: Navigates to `/trip/create`.

---

### 5.2 Create Trip Multi-Step Wizard
- **Route:** `/trip/create` (`AppRoutes.createTrip`)
- **Controller:** `CreateTripController`
- **Total Steps:** 4 steps (`currentStep` 1 to 4)

#### Step 1: Where & When
| Field Label | Variable / Controller | Component | Data Type | Required? | Validation Rules & Behavior |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **City** | `controller.cityController` / `rxCity` | `CommonTextField` | String | **Yes** | `Validators.required(value, field: 'City')`. Target destination city. |
| **Country** | `controller.countryController` / `rxCountry` | `CommonDropdown<String>` | String | **Yes** | Dropdown options: Portugal, Spain, France, Italy, Germany, United Kingdom, United States, Canada, Australia, Japan. Validator: non-empty. |
| **Start Date** | `controller.startDateController` / `startDate` | `CommonTextField` + `CommonDatePicker` | Date (`yyyy-MM-dd`) | **Yes** | Read-only input. Minimum date is today (`DateTime.now()`). |
| **End Date** | `controller.endDateController` / `endDate` | `CommonTextField` + `CommonDatePicker` | Date (`yyyy-MM-dd`) | **Yes** | Read-only input. Minimum date is `startDate`. **Cross-field logic:** If `startDate` is changed to a date *after* `endDate`, `endDate` is automatically reset to `null` and its text field cleared. |

#### Step 2: Travel Style
| Field Label | Variable | Component | Data Type | Required? | Options & Behavior |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Travel Style** | `controller.selectedTravelStyles` | Wrap of Chips | `List<String>` | **Yes (Min 1)** | Options: Luxury, Budget, Backpacking, City Break, Beach, Wellness, Adventure, Cultural, Digital Nomad. `isStepValid` verifies `selectedTravelStyles.isNotEmpty`. |

#### Step 3: What Are You Looking For?
| Field Label | Variable | Component | Data Type | Required? | Options & Behavior |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Looking For** | `controller.selectedLookingFor` | Wrap of Chips | `List<String>` | **Yes (Min 1)** | Options: Coffee, Brunch, Dinner, Beach, Nightlife, Coworking, Sightseeing, Hiking, Shopping, Museums, Yoga, Culture, Travel Friend. `isStepValid` verifies `selectedLookingFor.isNotEmpty`. |

#### Step 4: Almost Done
| Field Label | Variable / Controller | Component | Data Type | Required? | Validation Rules & Behavior |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Trip Name** | `controller.tripNameController` | `CommonTextField` | String | Optional | If left empty, auto-generates name: `"Trip to ${cityController.text}"`. |
| **Description** | `controller.descriptionController` | `CommonTextField` | String | Optional | Multiline notes about planned activities and traveler preferences. |
| **Cover Photo** | `controller.coverPhoto` | Image Selector | File | Optional | Picked via `ImagePicker.pickImage(ImageSource.gallery)`. Fallback to unsplash destination stock photo. |
| **Public Trip Toggle**| `controller.isPublic` | `Switch` | Boolean | **Yes** | Defaults to `true` ("Public trip"). If false, labeled "Private trip". |

#### Wizard Submission & Contract
- Tapping "Create Trip" builds the trip object, prepends it to `TripsController.myTrips`, and redirects to `/trip/created-success` with argument `cityController.text`.
- **Backend Contract:**
  - **Method & Route:** `POST /trips`
  - **Request Payload:**
    ```json
    {
      "title": "Lisbon Summer Getaway",
      "city": "Lisbon",
      "country": "Portugal",
      "startDate": "2026-08-10",
      "endDate": "2026-08-17",
      "travelStyles": ["City Break"],
      "lookingFor": ["Dinner", "Sightseeing", "Culture"],
      "description": "Ready for historic streets and seafood!",
      "isPublic": true,
      "coverPhoto": "file_or_url"
    }
    ```

---

### 5.3 Edit Trip Screen
- **Route:** `/trip/edit` (`AppRoutes.editTrip`)
- **Controller:** `TripsController`

#### Input Fields Table
| Field Label | Variable / Controller | Component | Data Type | Required? | Behavior |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Trip Name** | `_titleController` | `CommonTextField` | String | **Yes** | Pre-populated with current title. |
| **City** | `_cityController` | `CommonTextField` | String | **Yes** | Required city destination. |
| **Country** | `_countryController` | Country Selector Modal | String | **Yes** | Modal sheet selection of 15 countries. |
| **Start Date** | `_startDateController` | `showDatePicker` | Date (`MMM d, yyyy`) | **Yes** | Date picker formatted string. |
| **End Date** | `_endDateController` | `showDatePicker` | Date (`MMM d, yyyy`) | **Yes** | Date picker formatted string. |
| **Travel Style** | `_selectedTravelStyle` | Modal Picker | String | **Yes** | Options: wellness, adventure, city break, romantic, urban, backpacking, luxury. |
| **Looking For** | `_selectedTags` | Wrap of Chips | `List<String>` | Optional | Multi-select among 13 tags. |
| **Description** | `_descController` | `CommonTextField` (4 lines) | String | Optional | Detailed trip overview. |
| **Cover Photo** | `_coverImage` | Image Container + Delete / Add | String / File | Optional | URL or local file path with delete toggle. |
| **Public Trip** | `_isPublic` | `Switch` | Boolean | **Yes** | Toggle public visibility. |

#### Backend Contract
- **Method & Route:** `PUT /trips/:id`

---

### 5.4 Trip Details Inline Modal Edit
- **Trigger:** Bottom sheet `_showEditBottomSheet` inside `TripDetailsScreen`

#### Input Fields Table
| Field Label | Controller | Component | Data Type | Behavior |
| :--- | :--- | :--- | :--- | :--- |
| **Trip Title** | `titleController` | `CommonTextField` | String | Edits active trip title inline. |
| **Travel Dates** | `datesController` | `CommonTextField` | String | Edits dates range string (e.g. `'Aug 10 – 17, 2026'`). |
| **Description** | `descController` | `CommonTextField` (4 lines) | String | Edits trip description inline. |

---

## 6. Match & Discovery Flow

### 6.1 Swipe Card Deck Interactions
- **Route:** Main bottom navigation tab (Index 0)
- **Controller:** `MatchController`

#### Inputs & Gestures
1. **Drag & Pan Gestures (`_onPanUpdate`, `_onPanEnd`):**
   - **Swipe Right (`dx > 120.w`):** Triggers `swipeRight()` -> Connects with member. Backend: `POST /matches/:userId/connect`.
   - **Swipe Left (`dx < -120.w`):** Triggers `swipeLeft()` -> Passes on member. Backend: `POST /matches/:userId/pass`.
   - **Below threshold:** Physics-based spring simulation bounces card back to center.
2. **Button Tap Equivalents:**
   - Red 'X' Button: triggers pass swipe left.
   - Gold User+ Button: triggers connect swipe right.
3. **Empty Deck State:** When all profiles are exhausted, displays "No More Connections" with a "Refresh" button (`refreshProfiles()`).

---

### 6.2 Match Filter Modal
- **Component:** `MatchFilterBottomSheet`
- **Controller:** `MatchController`

#### Input Fields Table
| Section | Field Label | Variable | Component | Data Type | Validation / Behavior |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Location & Destination** | Living In | `filterLivingIn` | `CommonTextField` | String | Residence filter (e.g. "London"). |
| | Travelling To | `filterTravellingTo` | `CommonTextField` | String | Target destination filter (e.g. "Bali"). |
| **Age Range** | Min Age | `filterMinAge` | `CommonTextField` | Integer | Numeric input. |
| | Max Age | `filterMaxAge` | `CommonTextField` | Integer | Numeric input. Range evaluated: `minAge <= age <= maxAge`. |
| **Travel Dates** | From | `filterDateFrom` | `CommonTextField` | String (Date) | Date range starting bound. |
| | To | `filterDateTo` | `CommonTextField` | String (Date) | Date range ending bound. |
| **Interests** | Interests | `selectedInterests` | Multi-select Chips | `List<String>` | Options: Beach, Cafes, Restaurants, Nightlife, Shopping, Hiking, Yoga, Wellness. |
| **Languages** | Languages | `selectedLanguages` | Multi-select Chips | `List<String>` | Options: English, Danish, Swedish, Norwegian, German, Dutch, Spanish, French. |

#### Modal Actions & Backend Query
- **Reset:** `resetFilters()` clears all variables back to empty strings / empty lists.
- **Show Results:** `applyFilters()` closes sheet.
- **Backend Query Contract:**
  - `GET /matches?livingIn=...&travellingTo=...&minAge=20&maxAge=30&dateFrom=2026-08-01&dateTo=2026-08-31&interests=Beach,Yoga&languages=English`

---

### 6.3 User Reporting & Blocking
- **Components:** `MatchReportBottomSheet`, `confirmBlockUser` dialog
- **Controllers:** `MatchController`, `MessageController`

#### Input Fields Table (Report Form)
| Field Label | Variable | Component | Data Type | Required? | Options / Behavior |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Report Reason** | `selectedReportReason` | Radio Cards | String (Enum) | **Yes** | Single select: `Fake profile or impersonation`, `Harassment or abusive behavior`, `Inappropriate photos or bio`, `Commercial spam or advertising`, `Safety or security concern`, `Other`. |
| **Additional Context** | `reportContextText` | `CommonTextField` | String | Optional | Multiline text area (`maxLines: 3`). Hint: `"Add any details that will help us investigate (optional)"`. |
| **Also Block Member** | `alsoBlock` | Checkbox | Boolean | Optional | Defaults to `false`. If checked, concurrently adds user to blocked list. |

#### Backend Contract
- **Report Endpoint:**
  - **Method & Route:** `POST /reports`
  - **Payload:**
    ```json
    {
      "reportedUserId": "user_123",
      "reason": "Harassment or abusive behavior",
      "details": "Sent inappropriate messages in chat",
      "alsoBlock": true
    }
    ```
- **Block Endpoint:**
  - **Method & Route:** `POST /users/:id/block`

---

## 7. Direct Messaging & Chat Feature

### 7.1 Chat Message Composition & Attachments
- **Route:** `/chat` (`AppRoutes.chat`)
- **Controller:** `MessageController`

#### Input Controls Table
| Control | Variable | Component | Data Type | Behavior & Triggers |
| :--- | :--- | :--- | :--- | :--- |
| **Text Message Input** | `messageController` | `CommonTextField` | String | Text box with rounded border (22.0 radius). Submitting keyboard or tapping Send calls `sendMessage()`. |
| **Emoji Trigger** | N/A | Icon Button | Trigger | Opens keyboard emoji palette. |
| **Image Attachment** | `pickedImage` | Image Icon | `File` | Opens gallery picker `pickImage(ImageSource.gallery)`. Renders image preview banner above input with remove button. |
| **Attachment Menu (+)** | N/A | Plus Icon Button | Modal Menu | Opens picker modal: Camera (`ImageSource.camera`), Gallery (`ImageSource.gallery`), Document (`FilePicker.platform.pickFiles`). |
| **Document Attachment**| `pickedFile` | Document Picker | `PlatformFile` | Stores document name, size in KB, and path. |
| **Send Message** | `sendMessage()` | Gradient Circular Button | Action | If text, image, or document is present, creates message item with current timestamp `h:mm a`, clears controller and attachments, and posts to message stream. |

#### Backend Message Payload Contract
- **HTTP / WebSocket:** `chat:send_message` or `POST /chats/:chatId/messages`
- **Multipart / JSON Payload:**
  ```json
  {
    "chatId": "chat_456",
    "recipientId": "user_789",
    "type": "text", 
    "content": "Hey! Are you still planning for Bali?",
    "attachmentUrl": null
  }
  ```
  *(For attachments: `type: "image"` or `type: "file"`, with file binary).*

---

## 8. Friends & Connection Requests Flow

### 8.1 Friends & Suggested List
- **Route:** `/friends` (`AppRoutes.friends`)
- **Controller:** `FriendsController`

#### Actions & Inputs
1. **Connection Requests Banner:** Renders badge with count (`connectionRequestCount`). Tapping navigates to `/friends/connection-requests`.
2. **Connect Button (Suggested Friends):** Gradient User+ icon on each suggested row calls `connectSuggested(index)` -> moves member into `friends` list and sends connection request (`POST /friends/request`).
3. **Friend Row Tap:** Navigates to `/friends/details` passing friend data and `relationType`.

---

### 8.2 Connection Requests Management
- **Route:** `/friends/connection-requests` (`AppRoutes.connectionRequests`)
- **Controller:** `FriendsController`

#### Actions
1. **Accept Request (`acceptRequest(index)`):** Moves user to `friends` list. Backend: `POST /friends/requests/:id/accept`.
2. **Decline Request (`declineRequest(index)`):** Removes request from list. Backend: `POST /friends/requests/:id/decline`.

---

### 8.3 Friend Details Screen
- **Route:** `/friends/details` (`AppRoutes.friendDetails`)

#### Dynamic Bottom Actions Based on Relationship
- **If `relationType == FriendRelationType.request`:** Dual buttons: "Connect" (Accept) & "Decline".
- **If `relationType == FriendRelationType.suggested`:** Single "Connect" button.
- **If `relationType == FriendRelationType.friend`:** "Send message" button -> navigates directly to `/chat` with arguments `{'name': name, 'avatar': avatar}`.

---

## 9. Explore & Curated Places Flow

### 9.1 Explore Place Listing & Sorting
- **Route:** `/explore/list` (`AppRoutes.exploreList`)
- **Controller:** `ExploreListController`

#### Controls
1. **Quick Sort Chips (`currentFilter`):**
   - **Nearest (`ExploreFilter.nearest`):** Default geospatial proximity order.
   - **Top Rated (`ExploreFilter.topRated`):** Client sorts list descending by `rating` (`places.sort((a,b) => b.rating.compareTo(a.rating))`).
2. **Bookmark Button:** Toggles `isBookmarked` boolean on place card.
3. **Filter Icon Button:** Opens `ExploreFilterBottomSheet`.

---

### 9.2 Explore Filter Modal
- **Component:** `ExploreFilterBottomSheet`
- **Controller:** `ExploreListController`

#### Input Fields Table
| Field Label | Variable | Component | Data Type | Default | Options |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Amenities** | `selectedAmenities` | Multi-select Chips | `List<String>` | `[]` | Free Wi-Fi, Work-friendly, Outdoor seating, Sea view, Vegan options, Solo-friendly, Wheelchair accessible, Pet-friendly. |
| **Price** | `selectedPrice` | Dropdown Bottom Sheet | String | `'Any'` | `'Any'`, `'€'`, `'€€'`, `'€€€'`. |
| **Rating** | `selectedRating` | Dropdown Bottom Sheet | String | `'Any'` | `'Any'`, `'4.0+'`, `'4.5+'`. |

#### Backend Query Contract
- `GET /places?category=cafes&amenities=Free Wi-Fi,Work-friendly&price=€€&minRating=4.0`

---

### 9.3 Place Details & Community Actions
- **Route:** `/explore/details` (`AppRoutes.exploreDetails`)

#### Actions & Future Hooks
1. **Directions Button:** Launches map route coordinates.
2. **Bookmark Toggle:** Adds place to saved places.
3. **Write a Review Hook:** UI link (`AppString.writeAReview`) for user submission:
   - Rating: Double (1.0 to 5.0) via `CommonRatingBar`.
   - Comment: String.
   - Review Photos: `List<File>`.
   - Backend Target: `POST /places/:id/reviews`.
4. **Report Incorrect Information Hook:** Triggers report dialogue.

---

## 10. Profile & Account Settings Management

### 10.1 Edit Personal Profile Details
- **Route:** `/profile/edit` (`AppRoutes.editProfile`)
- **Controller:** `ProfileController`
- **Form Key:** `formKey`

#### Input Fields Table
| Field Label | Variable / Controller | Component | Data Type | Required? | Validation & Persistence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Profile Name** | `nameController` | `CommonTextField` | String | **Yes** | Validates non-empty. Saved to `UserModel.name` in `StorageKeys.user`. |
| **Date of birth** | `dobController` / `dob` | `CommonTextField` + `showDatePicker` | Date (`MMM d, yyyy`) | Optional | Initial: `1996-10-14`. First: `1950`, Last: `2015`. Persisted key: `profile_dob`. |
| **Current city** | `cityController` / `city` | `CommonTextField` | String | Optional | Text field. Persisted key: `profile_city`. Defaults to `'Dhaka'`. |
| **Country** | `countryController` / `country` | `CommonCountryPicker` | String | Optional | Searchable country selector. Persisted key: `profile_country`. Defaults to `'Bangladesh'`. |
| **About** | `aboutController` / `about` | `CommonTextField` (4 lines) | String | Optional | Multiline bio. Persisted key: `profile_about`. |

#### Submission Contract
- `saveProfile()` validates form, writes all keys to `SharedPreferences`, displays success snackbar, and calls `Get.back()`.
- **Backend Contract:**
  - **Method & Route:** `PATCH /users/profile` (or `PUT /auth/profile`)
  - **Headers:** `Authorization: Bearer <token>`
  - **Request Body:**
    ```json
    {
      "name": "MD EBRAHIM NAZMUL",
      "dateOfBirth": "1996-10-14",
      "city": "Dhaka",
      "country": "Bangladesh",
      "about": "Passionate solo traveler and photographer."
    }
    ```

---

### 10.2 Edit Profile Photos
- **Route:** `/profile/edit-photos` (`AppRoutes.editPhotos`)
- **Controller:** `ProfileController`

#### Input Fields Table
| Field Label | Variable | Component | Data Type | Limits | Behavior |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Profile Photos** | `controller.photos` | Reorderable/Deletable Photo Grid | `List<String>` (URLs or paths) | Max 6 photos | Each card has a delete 'X' button (`removePhoto(index)`). If `< 6`, dashed "Add Photo" card opens `CommonImagePicker` (Camera or Gallery). Max limit check prevents adding `> 6`. |

#### Submission Contract
- `savePhotos()` saves comma-separated paths to `profile_photos` in storage.
- **Backend Contract:**
  - **Method & Route:** `POST /users/profile/photos` (multipart form with `photos[]` array or reordered array of photo IDs/URLs).

---

### 10.3 Edit Travel Preferences
- **Route:** `/profile/edit-preferences` (`AppRoutes.editPreferences`)
- **Controller:** `EditePreferencesController`

#### Input Fields Table
| Category | Variable | Component | Data Type | Options |
| :--- | :--- | :--- | :--- | :--- |
| **Languages** | `selectedLanguages` | Multi-select Chips | `List<String>` | English, Danish, Swedish, Norwegian, German, Dutch, Spanish, French, Italian, Polish, Arabic, Portuguese, Hindi, Mandarin, Japanese, Korean, Russian, Turkish, Greek, Other. |
| **Travel Styles**| `selectedTravelStyles` | Multi-select Chips | `List<String>` | Luxury, Budget, Backpacking, City Break, Beach, Wellness, Adventure, Cultural, Digital Nomad. |
| **Interests** | `selectedInterests` | Multi-select Chips | `List<String>` | Beach, Cafes, Restaurants, Nightlife, Shopping, Hiking, Yoga, Wellness, Coworking, Culture, Food, Adventure, Photography, Wine, Relaxation. |

#### Submission Contract
- `savePreferences()` stores comma-delimited strings to `preferences_languages`, `preferences_travel_styles`, and `preferences_interests`.
- **Backend Contract:**
  - **Method & Route:** `PUT /users/preferences`
  - **Payload:**
    ```json
    {
      "languages": ["English", "Danish"],
      "travelStyles": ["Wellness", "Adventure"],
      "interests": ["Cafes", "Yoga", "Culture"]
    }
    ```

---

### 10.4 Edit Privacy & Visibility Settings
- **Route:** `/profile/privacy` (`AppRoutes.editPrivacy`)
- **Controller:** `EditPrivacyController`

#### Input Fields Table
| Setting Label | Variable | Component | Data Type | Allowed Values / Defaults |
| :--- | :--- | :--- | :--- | :--- |
| **Location Visibility** | `locationVisibility` | Custom Radio Cards | String (Enum) | `'exact'` (Show exact city), `'approximate'` (Show approximate location ~50km, default), `'hide'` (Hide current location). |
| **Show My Age** | `showAge` | `CommonSwitch` | Boolean | `true` (default): Displays user age on public profile. |
| **Show Upcoming Trips**| `showTrips` | `CommonSwitch` | Boolean | `true` (default): Allows community members to see planned itineraries. |
| **Allow Match Suggestions** | `allowSuggestions` | `CommonSwitch` | Boolean | `true` (default): Receives automated companion match suggestions. |
| **Allow Event Invitations** | `allowInvitations` | `CommonSwitch` | Boolean | `true` (default): Other members can invite you to events. |

#### Submission Contract
- `savePrivacySettings()` writes all values to local storage keys (`privacy_location_visibility`, `privacy_show_age`, etc.).
- **Backend Contract:**
  - **Method & Route:** `PUT /users/privacy`
  - **Payload:**
    ```json
    {
      "locationVisibility": "approximate",
      "showAge": true,
      "showTrips": true,
      "allowSuggestions": true,
      "allowInvitations": true
    }
    ```

---

### 10.5 Notification Settings
- **Route:** `/profile/notification-settings` (`AppRoutes.notificationSettings`)
- **Controller:** `NotificationSettingsController`

#### Input Controls & Inter-dependency Matrix
| Setting Label | Variable | Component | Data Type | Default | Inter-dependency Logic |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **All Notifications** | `allNotifications` | `CommonSwitch` | Boolean | `true` | **Master Switch:** Toggling `allNotifications` automatically sets `matches`, `messages`, `events`, and `offersUpdates` to the same boolean value. |
| **Matches** | `matches` | `CommonSwitch` | Boolean | `true` | New connections & deck matches. Toggling evaluates `_checkAllNotificationsState()`. |
| **Messages** | `messages` | `CommonSwitch` | Boolean | `true` | Direct chat messages. Toggling evaluates `_checkAllNotificationsState()`. |
| **Events** | `events` | `CommonSwitch` | Boolean | `true` | Invites, updates & reminders. Toggling evaluates `_checkAllNotificationsState()`. |
| **Offers & Updates** | `offersUpdates` | `CommonSwitch` | Boolean | `true` | Deals, saved place tips & app updates. Toggling evaluates `_checkAllNotificationsState()`. |

#### Two-Way Synchronization Rule
- **Parent -> Child:** When `allNotifications` is toggled to `false`, all child switches turn `false`. When toggled to `true`, all child switches turn `true`.
- **Child -> Parent (`_checkAllNotificationsState`):** If *any* child switch is `true`, `allNotifications` becomes `true`. If *all* 4 child switches are turned `false`, `allNotifications` automatically flips to `false`.

#### Backend Contract
- **Method & Route:** `PUT /users/notifications/settings`
- **Payload:**
  ```json
  {
    "all": true,
    "matches": true,
    "messages": true,
    "events": true,
    "offersAndUpdates": true
  }
  ```

---

### 10.6 Blocked Members Management
- **Route:** `/profile/blocked-members` (`AppRoutes.blockedMembers`)
- **Controller:** `BlockedMembersController`

#### Actions
- List of blocked member tiles (`name`, `location`, `avatar`).
- **Unblock Action:** Tapping "Unblock" calls `unblockMember(index)` -> removes member from list and alerts user.
- **Backend Contract:** `DELETE /users/blocked/:userId` or `POST /users/:userId/unblock`.

---

### 10.7 Delete Account Screen
- **Route:** `/profile/delete-account` (`AppRoutes.deleteAccount`)
- **Controller:** `DeleteAccountController`
- **Form Key:** `formKey`

#### Input Fields Table
| Field Label | Variable / Controller | Component | Data Type | Required? | Validation Rules & Behavior |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Password** | `passwordController` | `CommonTextField` | String | **Yes** | `Validators.password` (`>= 8` chars). Obscured text field. User must enter current password to confirm permanent deletion. |

#### Submission & Termination Logic
1. `deleteAccount()` validates password field.
2. Activates `isLoading` progress indicator.
3. Clears local storage session (`_storage.clearUser()`), displays confirmation, and redirects user out to `/auth/login` with `Get.offAllNamed`.
4. **Backend Contract:**
   - **Method & Route:** `DELETE /users/me` (or `DELETE /auth/account`)
   - **Headers:** `Authorization: Bearer <token>`
   - **Request Body:**
     ```json
     {
       "password": "UserCurrentPassword123"
     }
     ```

---

### 10.8 App Level Settings
- **Route:** `/settings` (`AppRoutes.settings`)
- **Controller:** `SettingsController`

#### Controls
| Setting Label | Variable | Component | Data Type | Options |
| :--- | :--- | :--- | :--- | :--- |
| **Theme Mode** | `themeMode` | `SegmentedButton<ThemeMode>` | Enum | `ThemeMode.system`, `ThemeMode.light`, `ThemeMode.dark`. Stored under key `theme_mode`. |

---

## 11. Master Backend API Mapping Matrix

| Feature / Action | HTTP Method | Endpoint Path | Content Type | Required Payload Keys | Frontend Controller & Form Key |
| :--- | :---: | :--- | :---: | :--- | :--- |
| **User Login** | `POST` | `/auth/login` | `JSON` | `email`, `password` | `AuthController` (`loginFormKey`) |
| **User Register** | `POST` | `/auth/register` | `JSON / Multipart` | `name`, `email`, `password`, `travelStyles[]`, `interests[]`, `photos[]` | `AuthController` (`registerFormKey`) |
| **Forgot Password** | `POST` | `/auth/forgot-password` | `JSON` | `email` | `AuthController` (`forgotPasswordFormKey`) |
| **Verify OTP** | `POST` | `/auth/verify-otp` | `JSON` | `email`, `otp` | `AuthController` (`otpFormKey`) |
| **Reset Password** | `POST` | `/auth/reset-password` | `JSON` | `email`, `newPassword` | `AuthController` (`resetPasswordFormKey`) |
| **Change Password** | `POST` | `/change-password` | `JSON` | `oldPassword`, `newPassword` | `AuthController` (`changePasswordFormKey`) |
| **Update Profile** | `PATCH` | `/auth/profile` | `JSON` | `name`, `dob`, `city`, `country`, `about` | `ProfileController` (`formKey`) |
| **Update Photos** | `POST` | `/users/profile/photos` | `Multipart` | `photos[]` (max 6) | `ProfileController` |
| **Update Preferences**| `PUT` | `/users/preferences` | `JSON` | `languages[]`, `travelStyles[]`, `interests[]` | `EditePreferencesController` |
| **Update Privacy** | `PUT` | `/users/privacy` | `JSON` | `locationVisibility`, `showAge`, `showTrips`, `allowSuggestions`, `allowInvitations` | `EditPrivacyController` |
| **Update Notifications**| `PUT` | `/users/notifications/settings` | `JSON` | `all`, `matches`, `messages`, `events`, `offersAndUpdates` | `NotificationSettingsController` |
| **Delete Account** | `DELETE`| `/users/me` | `JSON` | `password` | `DeleteAccountController` (`formKey`) |
| **Fetch Deck Matches**| `GET` | `/matches` | N/A | Query: `livingIn`, `travellingTo`, `minAge`, `maxAge`, `dateFrom`, `dateTo`, `interests`, `languages` | `MatchController` |
| **Connect User** | `POST` | `/matches/:userId/connect` | `JSON` | N/A | `MatchController` (Swipe Right) |
| **Pass User** | `POST` | `/matches/:userId/pass` | `JSON` | N/A | `MatchController` (Swipe Left) |
| **Report User / Content**| `POST`| `/reports` | `JSON` | `reportedUserId`, `reason`, `details`, `alsoBlock` | `MatchController` / `MessageController` |
| **Block User** | `POST` | `/users/:id/block` | `JSON` | N/A | `MatchController` / `MessageController` |
| **Unblock User** | `DELETE`| `/users/blocked/:userId` | `JSON` | N/A | `BlockedMembersController` |
| **Create Event** | `POST` | `/events` | `JSON / Multipart` | `title`, `category`, `description`, `date`, `startTime`, `endTime`, `city`, `country`, `meetingPoint`, `maxAttendees`, `languages[]`, `minAge`, `maxAge`, `isPaid`, `isOpenToJoin`, `coverPhoto` | `CreateEventController` |
| **Update Event** | `PUT` | `/events/:id` | `JSON / Multipart` | Same as Create Event | `CreateEventController` |
| **Delete Event** | `DELETE`| `/events/:id` | N/A | N/A | `EventsController` |
| **Join Event** | `POST` | `/events/:id/join` | `JSON` | N/A | `EventDetailsScreen` |
| **Kick Event Attendee**| `DELETE`| `/events/:id/attendees/:userId` | `JSON` | N/A | `WhosComingScreen` |
| **Create Trip** | `POST` | `/trips` | `JSON / Multipart` | `city`, `country`, `startDate`, `endDate`, `travelStyles[]`, `lookingFor[]`, `title`, `description`, `isPublic`, `coverPhoto` | `CreateTripController` (`formKey`) |
| **Update Trip** | `PUT` | `/trips/:id` | `JSON / Multipart` | `title`, `city`, `country`, `startDate`, `endDate`, `travelStyle`, `lookingFor[]`, `description`, `isPublic`, `coverPhoto` | `TripsController` (`EditTripScreen`) |
| **Send Message** | `POST` | `/chats/:chatId/messages` | `Multipart` | `chatId`, `recipientId`, `text`, `image` (optional), `file` (optional) | `MessageController` |
| **Accept Connection** | `POST` | `/friends/requests/:id/accept` | `JSON` | N/A | `FriendsController` |
| **Decline Connection**| `POST` | `/friends/requests/:id/decline`| `JSON` | N/A | `FriendsController` |
| **Filter Places** | `GET` | `/places` | N/A | Query: `category`, `amenities[]`, `price`, `minRating`, `sort` (`nearest` or `topRated`) | `ExploreListController` |
| **Submit Place Review**| `POST` | `/places/:id/reviews` | `Multipart` | `rating` (1.0-5.0), `comment`, `photos[]` | `ExploreDetailsScreen` |

---
*Document generated from the complete Seluna Flutter codebase.*
