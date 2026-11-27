# campus_notify

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# Week 6 AI Challenge & Reflection

## AI Prompt Used
Flutter Campus Notification App.
Stack: firebase_messaging, flutter_local_notifications,
flutter_secure_storage, go_router, Riverpod.
Generate a PushService with:
- requestPermission + getToken + onTokenRefresh (send to POST /devices)
- onMessage (show a local notification manually)
- onMessageOpenedApp + getInitialMessage (navigate to data.route)
- subscribe/unsubscribe topic campus-announcement
- top-level background handler with @pragma('vm:entry-point')
Mark which parts DIFFER for Android 13+ vs iOS,
and which parts must never touch BuildContext.

## Manual Verification & Fixes Applied
1. **Top-level background handler:** Kept `firebaseMessagingBackgroundHandler` outside any class with `@pragma('vm:entry-point')` and avoided any `BuildContext` or Riverpod `ref` access inside the background isolate.
2. **Token refresh sync:** Wired `FirebaseMessaging.instance.onTokenRefresh` directly to the backend sync callback (`POST /devices`) instead of only printing to console logs.
3. **Security hygiene:** Stored access/refresh tokens exclusively in `flutter_secure_storage` and displayed only a truncated 12-character preview (`token.substring(0, 12)...`) on the Home screen and in report screenshots.
4. **Routing & testing refactor:** Extracted `AppRoutes` into `lib/routes.dart` and `routeFromMessage` into a pure function so deep linking and unit tests share one source of truth.

## Three-State Notification Test Matrix

| State | Expected Behavior | How Tested | Result |
| :--- | :--- | :--- | :--- |
| **Foreground** | Local banner appears via `flutter_local_notifications`; tap routes to `/announcement/3` | App open on screen, sent combined notification + data payload from Firebase Console | Verified |
| **Background** | System notification banner appears; tap triggers `onMessageOpenedApp` and opens `/announcement/3` | Pressed Home button, sent payload, tapped notification banner | Verified |
| **Terminated** | App launches from killed state and routes to `/announcement/3` via `getInitialMessage()` | Swiped app closed from recents, sent payload, tapped notification banner | Verified |

## Reflection
1. **Why must refresh tokens never live in SharedPreferences? What is the risk if one leaks?**
   `SharedPreferences` stores data as unencrypted plaintext XML/plist files on the device. If a device is rooted/jailbroken, backed up insecurely, or compromised by another malicious process, a leaked long-lived refresh token allows an attacker to mint fresh access tokens and impersonate the user indefinitely until server-side revocation.
2. **What breaks if `onTokenRefresh` is ignored for a whole semester?**
   FCM registration tokens rotate when a user clears app data, reinstalls the app, restores a device, or undergoes Firebase token rotation. Without `onTokenRefresh` updating `POST /devices`, the backend keeps sending notifications to an outdated or `NotRegistered` token, silently breaking personal push notifications for that user.
3. **When do you use a topic vs a device token? Give one campus message example for each.**
   Use a **topic** for public or group broadcasts where many subscribers receive the same message (e.g., `campus-announcement` for *"Midterm exam schedule published for all Informatics students"*). Use a **device token** for private, user-specific messages (e.g., *"Your semester tuition invoice #2026-09 is ready"* or *"Your Mobile Programming final grade has been posted"*).
4. **Which part of the AI draft did you reject or fix, and why?**
   Rejected printing full FCM/auth tokens in debug logs and rejected placing `BuildContext` navigation inside the background message handler; replaced them with truncated token previews (`first 12 chars + ...`) and pure-data route parsing (`routeFromMessage`) handled on notification click in the main UI isolate.

   ![alt text](image.png)