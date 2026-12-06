# MASTER BACKEND FIX & API ALIGNMENT PROMPT
**Target Codebase:** `seluna-app-backend`  
**Stack:** Node.js · Express 4 · TypeScript · Mongoose 8 (MongoDB) · Zod 3 · Multer · Socket.IO  
**Base URL:** `https://shariful5003.binarybards.online/api/v1` (or local port `5002`)  
**Client:** Flutter Mobile Application (Travel Seluna App)  
**Task Directive:** Execute all 17 backend fixes, mount missing endpoints, eliminate HTTP 500 crashes, align data schemas, and generate the `BACKEND_FIXES_COMPLETION_REPORT.md` specification.  

---

## 📌 INSTRUCTIONS FOR THE BACKEND AI AGENT / ENGINEER

> **Role:** You are the Lead Backend Systems Architect and Security Engineer for the Seluna platform.  
> **Mission:** The Flutter mobile application audit has identified 17 critical issues, unmounted routes, server crash bugs, and schema mismatches in the Express/TypeScript repository. You must implement the exact fixes described below, run verification checks, and output a structured `BACKEND_FIXES_COMPLETION_REPORT.md` file.  
> **Non-Negotiable Rules:**  
> 1. Do NOT break existing functional endpoints (`GET /place/photo`, `POST /auth/forget-password`, `GET /disclaimer`).  
> 2. Ensure all list responses follow the standard envelope: `{ "success": true, "message": "...", "pagination": { "total": N, "limit": N, "page": N, "totalPage": N }, "data": [...] }`.  
> 3. Standard error responses must always return `{ "success": false, "message": "...", "errorMessages": [{ "path": "...", "message": "..." }] }`.  
> 4. Catch all JWT errors and invalid authorization headers gracefully (return HTTP 401; NEVER crash with 500 and NEVER hang the socket).  

---

## 1. EXHAUSTIVE FIX INSTRUCTIONS (17 DEFECTS)

### 🔴 Phase 1: Critical Server Crashes & Auth Bugs (P0 - Immediate)

#### Fix 1: Catch `JsonWebTokenError` and Return HTTP 401 (Do Not Throw 500)
* **File:** `src/app/middlewares/auth.ts`
* **Problem:** When an invalid or expired JWT is passed, `jwtHelper.verifyToken` throws `JsonWebTokenError: jwt malformed` or `invalid signature`. `globalErrorHandler` catches this and defaults to HTTP 500.
* **Implementation:**
  ```typescript
  // src/app/middlewares/auth.ts
  import httpStatus from 'http-status';
  import ApiError from '../../errors/ApiError';
  import { jwtHelper } from '../../helpers/jwtHelper';
  import config from '../../config';
  import { Secret } from 'jsonwebtoken';

  export const auth = (...requiredRoles: string[]) => {
    return async (req: Request, res: Response, next: NextFunction) => {
      try {
        const token = req.headers.authorization;
        if (!token) {
          throw new ApiError(httpStatus.UNAUTHORIZED, 'You are not authorized');
        }

        if (!token.startsWith('Bearer ')) {
          throw new ApiError(
            httpStatus.UNAUTHORIZED,
            'Authorization header must follow format: Bearer <token>'
          );
        }

        const accessToken = token.split(' ')[1];
        let verifiedUser: any;
        try {
          verifiedUser = jwtHelper.verifyToken(
            accessToken,
            config.jwt.jwt_secret as Secret
          );
        } catch (jwtErr: any) {
          if (jwtErr.name === 'TokenExpiredError') {
            throw new ApiError(httpStatus.UNAUTHORIZED, 'Session Expired');
          }
          throw new ApiError(httpStatus.UNAUTHORIZED, 'Invalid or malformed token');
        }

        req.user = verifiedUser;

        if (requiredRoles.length && !requiredRoles.includes(verifiedUser.role)) {
          throw new ApiError(httpStatus.FORBIDDEN, 'You do not have permission to access this resource');
        }

        next();
      } catch (error) {
        next(error);
      }
    };
  };
  ```

---

#### Fix 2: Prevent Infinite Socket Hang on Non-`Bearer` Headers
* **File:** `src/app/middlewares/auth.ts`
* **Problem:** If a header is sent without `Bearer `, the previous logic skipped `if (token.startsWith('Bearer '))` without an `else` branch, leaving the request hanging until timeout.
* **Implementation:** Add the explicit check shown in **Fix 1** above. If `!token.startsWith('Bearer ')`, immediately throw `ApiError(httpStatus.UNAUTHORIZED, 'Authorization header must follow format: Bearer <token>')`.

---

#### Fix 3: Support Standard `Bearer` Prefix on Password Reset
* **File:** `src/app/modules/auth/auth.route.ts` & `src/app/modules/auth/auth.service.ts`
* **Problem:** `POST /api/v1/auth/reset-password` was inspecting `req.headers.authorization` expecting the raw token without `Bearer`. If a standard `Bearer <token>` header was sent, it failed.
* **Implementation:**
  ```typescript
  // In auth.service.ts -> resetPasswordToDB
  let token = req.headers.authorization;
  if (!token) {
    throw new ApiError(httpStatus.UNAUTHORIZED, 'Reset token is required');
  }
  if (token.startsWith('Bearer ')) {
    token = token.split(' ')[1];
  }
  // Also support { resetToken: "..." } in req.body as optional fallback
  if (!token && req.body.resetToken) {
    token = req.body.resetToken;
  }
  ```

---

#### Fix 4: Lowercase Email on Registration Pre-check (`E11000` 500 Crash Fix)
* **File:** `src/app/modules/user/user.service.ts` & `src/app/modules/user/user.validation.ts`
* **Problem:** `POST /api/v1/user` checks email with `User.findOne({ email })` using exact case, but Mongoose has `{ lowercase: true }`. Registering with uppercase triggers an unhandled `E11000 duplicate key error` (HTTP 500).
* **Implementation:**
  ```typescript
  // In user.service.ts -> createUserToDB
  const normalizedEmail = payload.email.toLowerCase().trim();
  const isExistUser = await User.findOne({ email: normalizedEmail });
  if (isExistUser) {
    throw new ApiError(httpStatus.CONFLICT, 'Email already exists');
  }
  payload.email = normalizedEmail;
  ```

---

### 🟠 Phase 2: Missing Routes & Unmounted Modules (P1)

#### Fix 5: Implement and Mount `PATCH /api/v1/user/notification-settings`
* **Files:**
  - `src/app/modules/user/user.route.ts`
  - `src/app/modules/user/user.controller.ts`
  - `src/app/modules/user/user.service.ts`
  - `src/app/modules/user/user.model.ts`
* **Mongoose Schema Addition (`user.model.ts`):**
  ```typescript
  notification_settings: {
    push_notifications: { type: Boolean, default: true },
    email_notifications: { type: Boolean, default: true },
    match_alerts: { type: Boolean, default: true },
    trip_updates: { type: Boolean, default: true },
  }
  ```
* **Route Mount (`user.route.ts`):**
  ```typescript
  router.patch(
    '/notification-settings',
    auth(USER_ROLE.USER),
    UserController.updateNotificationSettings
  );
  ```
* **Service Implementation (`user.service.ts`):**
  ```typescript
  const updateNotificationSettingsToDB = async (userId: string, payload: any) => {
    const updated = await User.findByIdAndUpdate(
      userId,
      { $set: { notification_settings: payload } },
      { new: true, runValidators: true }
    ).select('notification_settings');
    return updated?.notification_settings;
  };
  ```

---

#### Fix 6: Implement and Mount `PATCH /api/v1/trip/:id`
* **Files:** `src/app/modules/trip/trip.route.ts`, `trip.controller.ts`, `trip.service.ts`
* **Problem:** Mobile app dispatches `PATCH /trip/:id` when the user edits trip title, dates, or max joiners, which returns 404.
* **Route Mount (`trip.route.ts`):**
  ```typescript
  router.patch(
    '/:id',
    auth(USER_ROLE.USER),
    upload.fields([
      { name: 'cover_image', maxCount: 1 },
      { name: 'gallery', maxCount: 10 },
    ]),
    TripController.updateTrip
  );
  ```
* **Service Implementation (`trip.service.ts`):**
  ```typescript
  const updateTripToDB = async (tripId: string, userId: string, payload: any, files: any) => {
    const trip = await Trip.findById(tripId);
    if (!trip) throw new ApiError(httpStatus.NOT_FOUND, 'Trip not found');
    if (trip.user.toString() !== userId) {
      throw new ApiError(httpStatus.FORBIDDEN, 'You cannot edit another user trip');
    }
    if (files?.cover_image) {
      payload.cover_image = `/image/${files.cover_image[0].filename}`;
    }
    const updated = await Trip.findByIdAndUpdate(tripId, { $set: payload }, { new: true });
    return updated;
  };
  ```

---

#### Fix 7: Implement Account Deletion `DELETE /api/v1/user/profile`
* **Files:** `src/app/modules/user/user.route.ts`, `user.controller.ts`, `user.service.ts`
* **Route:** `router.delete('/profile', auth(USER_ROLE.USER), UserController.deleteMyAccount);`
* **Implementation:** Soft delete user record (`status: 'deleted'`) and invalidate tokens, or hard delete if specified:
  ```typescript
  const deleteMyAccountFromDB = async (userId: string) => {
    const user = await User.findByIdAndUpdate(
      userId,
      { $set: { status: 'deleted', email: `deleted_${Date.now()}_${userId}@seluna.invalid` } },
      { new: true }
    );
    return null;
  };
  ```

---

#### Fix 8: Add `POST /api/v1/auth/resend-otp`
* **Files:** `src/app/modules/auth/auth.route.ts`, `auth.controller.ts`, `auth.service.ts`
* **Route:** `router.post('/resend-otp', validateRequest(AuthValidation.resendOtpZodSchema), AuthController.resendOtp);`
* **Implementation:**
  ```typescript
  const resendOtpToDB = async (email: string) => {
    const normalizedEmail = email.toLowerCase().trim();
    const user = await User.findOne({ email: normalizedEmail });
    if (!user) throw new ApiError(httpStatus.NOT_FOUND, 'User not found with this email');
    
    const oneTimeCode = Math.floor(1000 + Math.random() * 9000); // 4 digits
    const expireAt = new Date(Date.now() + 3 * 60 * 1000); // 3 minutes

    await User.findByIdAndUpdate(user._id, {
      $set: {
        'authentication.oneTimeCode': oneTimeCode,
        'authentication.expireAt': expireAt,
      },
    });

    await emailHelper.sendEmail(
      normalizedEmail,
      'Your Seluna Verification Code',
      `<p>Your verification code is: <b>${oneTimeCode}</b></p>`
    );

    return { email: normalizedEmail };
  };
  ```

---

#### Fix 9: Mount Notification Routes in `src/app.ts`
* **File:** `src/app.ts` (or `src/app/routes/index.ts`)
* **Problem:** `notification.route.ts` exists in the codebase but was never mounted in the Express application.
* **Fix:**
  ```typescript
  import { NotificationRoutes } from './modules/notification/notification.route';
  // Inside moduleRoutes list:
  {
    path: '/notification',
    route: NotificationRoutes,
  }
  ```

---

### 🟡 Phase 3: Contract, Payload & Schema Discrepancies (P2)

#### Fix 10: Standardize Unverified Login to HTTP 403 Forbidden
* **File:** `src/app/modules/auth/auth.service.ts`
* **Problem:** When an unverified user logs in, the backend currently responds with HTTP 400 and `success: true`.
* **Fix:** Change to `HTTP 403 Forbidden` with standard error envelope:
  ```typescript
  if (!isExistUser.verified) {
    return res.status(httpStatus.FORBIDDEN).json({
      success: false,
      statusCode: httpStatus.FORBIDDEN,
      message: 'Account is not verified. Please check your email for verification code.',
      code: 'ACCOUNT_NOT_VERIFIED',
      suggestRoute: '/api/v1/auth/verify-email',
      email: isExistUser.email,
    });
  }
  ```

---

#### Fix 11: Accept String or Number for OTP Verification (`auth.validation.ts`)
* **File:** `src/app/modules/auth/auth.validation.ts`
* **Problem:** Zod schema strictly enforces `z.number()`. If mobile sends string `"1234"`, it fails.
* **Fix:**
  ```typescript
  const verifyEmailZodSchema = z.object({
    body: z.object({
      email: z.string().email(),
      oneTimeCode: z.union([
        z.number(),
        z.string().transform((val) => parseInt(val, 10)),
      ]),
      otp: z.union([
        z.number(),
        z.string().transform((val) => parseInt(val, 10)),
      ]).optional(),
    }).refine((data) => data.oneTimeCode || data.otp, {
      message: 'oneTimeCode or otp is required',
    }),
  });
  ```

---

#### Fix 12: Secure `POST /user/complete-onboarding/:id` & Relax Photo Requirement
* **Files:** `src/app/modules/user/user.route.ts`, `user.controller.ts`
* **Fix:**
  1. Add `auth(USER_ROLE.USER)` to `router.post('/complete-onboarding/:id', ...)`
  2. Verify:
     ```typescript
     if (req.user.id !== req.params.id) {
       throw new ApiError(httpStatus.FORBIDDEN, 'You can only complete onboarding for your own account');
     }
     ```
  3. Ensure `gallery` accepts 1 to 6 photos without rejecting if optional avatars are updated.

---

#### Fix 13 & 14: Event Description & Time/Date Harmonization
* **File:** `src/app/modules/event/event.model.ts`
* **Fix:** Add a virtual or duplicate field for `description` mapping to `about`, and support both `startTime`/`endTime` and `start_time`/`end_time`:
  ```typescript
  EventSchema.virtual('description').get(function () {
    return this.about;
  });
  EventSchema.set('toJSON', { virtuals: true });
  EventSchema.set('toObject', { virtuals: true });
  ```

---

### 🔵 Phase 4: Missing Social Actions & Business Logic (P3)

#### Fix 15: Return Mutual Match Confirmation on `POST /user/match-action/:id`
* **File:** `src/app/modules/user/user.service.ts`
* **Fix:** When a user sends `"type": "Connect"`, query whether the target user already connected back:
  ```typescript
  const isMutual = await MatchAction.findOne({
    user: targetUserId,
    target_user: currentUserId,
    type: 'Connect',
  });

  return {
    is_match: Boolean(isMutual),
    chat_id: isMutual ? createdChat._id : null,
  };
  ```

---

#### Fix 16: Implement `POST /api/v1/event/leave/:id`
* **Files:** `src/app/modules/event/event.route.ts`, `event.service.ts`
* **Fix:** Remove user from `JoinEvent` collection and decrement `total_joined`:
  ```typescript
  router.post('/leave/:id', auth(USER_ROLE.USER), EventController.leaveEvent);
  ```

---

#### Fix 17: Implement `GET /api/v1/user/friends` and `GET /api/v1/user/blocked-members`
* **File:** `src/app/modules/user/user.route.ts`
* **Fix:**
  - `GET /api/v1/user/friends`: Queries accepted mutual connections or accepted connection requests.
  - `GET /api/v1/user/blocked-members`: Queries users present in `req.user.blocked_users` array.

---

## 2. VERIFICATION & CURL PROOF COMMANDS

Run the following test commands after applying the patches to verify zero regressions:

```bash
# 1. Verify invalid JWT returns 401 (Not 500)
curl -s -o /dev/null -w "%{http_code}\n" -X GET "http://localhost:5002/api/v1/user/profile" \
  -H "Authorization: Bearer invalid_jwt"
# Expected output: 401

# 2. Verify non-Bearer header returns 401 (Does not hang)
curl -s -o /dev/null -w "%{http_code}\n" -X GET "http://localhost:5002/api/v1/user/profile" \
  -H "Authorization: MalformedHeaderWithoutBearer"
# Expected output: 401

# 3. Verify notification-settings route exists
curl -s -X PATCH "http://localhost:5002/api/v1/user/notification-settings" \
  -H "Content-Type: application/json"
# Expected output: 401 (Unauthorized, meaning route is mounted!)

# 4. Verify trip update route exists
curl -s -X PATCH "http://localhost:5002/api/v1/trip/6741b65e7144e11223344556" \
  -H "Content-Type: application/json"
# Expected output: 401 (Unauthorized, route is mounted!)

# 5. Verify resend-otp route exists
curl -s -X POST "http://localhost:5002/api/v1/auth/resend-otp" \
  -H "Content-Type: application/json" -d '{"email":"test@example.com"}'
# Expected output: 200 or 404 (User not found, but NOT 404 route missing!)
```

---

## 3. MANDATORY DELIVERABLE FOR THE BACKEND AGENT

Once you have implemented, tested, and pushed/deployed the above changes, **you MUST generate a markdown artifact named `BACKEND_FIXES_COMPLETION_REPORT.md`** containing:

1. **Fix Confirmation Matrix:** Status (DONE / VERIFIED) for all 17 issues.
2. **Updated API Route Catalog:** Exact path, HTTP method, headers, request body, and response payload for every new or modified endpoint.
3. **Curl Repro & Response Proof:** Real JSON outputs from the curl checks.
4. **Active Base URL:** Confirmation of the deployed server URL (`https://shariful5003.binarybards.online/api/v1` or port `5002`).
5. **The Flutter Re-Integration Master Prompt:** A copy of the client alignment prompt below so the Flutter developer can hand it directly back to Antigravity.

