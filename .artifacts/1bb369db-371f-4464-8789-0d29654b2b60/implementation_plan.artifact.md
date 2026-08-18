# Implement Profile Screen Navigation and UI

Implement navigation to the Profile screen from the Home screen app bar and the Drawer, and update the Profile screen UI to match the provided design.

## Proposed Changes

### Routing

#### [MODIFY] [app_routes.dart](file:///E:/flutter_projects/travel_seluna_app/lib/core/routing/app_routes.dart)
- Add `static const String profile = '/profile';`
- Register `ProfileScreen` in the `routes` list.

### Navigation

#### [MODIFY] [home_header.dart](file:///E:/flutter_projects/travel_seluna_app/lib/features/home/presentation/widgets/home_header.dart)
- Wrap the profile avatar with `GestureDetector` to navigate to `AppRoutes.profile`.

#### [MODIFY] [common_drawer.dart](file:///E:/flutter_projects/travel_seluna_app/lib/component/layout/common_drawer.dart)
- Update the profile row `onTap` to navigate to `AppRoutes.profile` instead of `AppRoutes.editProfile`.

### UI Implementation

#### [MODIFY] [profile_screen.dart](file:///E:/flutter_projects/travel_seluna_app/lib/features/profile/presentation/screen/profile_screen.dart)
- Update the UI to match the provided image:
    - Custom App Bar with back button and title.
    - Profile header with image, name, age, and verified badge.
    - Membership status card.
    - Sectioned list items for Personal Info and Settings.
    - Red "Delete account" item.

## Verification Plan

### Manual Verification
- Run the app and navigate to the Home screen.
- Click the profile image in the app bar; it should navigate to the Profile screen.
- Open the drawer and click the profile section; it should navigate to the Profile screen.
- Verify the Profile screen UI matches the design in the provided image.
