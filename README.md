# NexED

AI-powered university management app for students, staff, employees and admins,
built with Flutter for **Android, iOS and web**.

## What's in the app

| Role | Today |
|---|---|
| Admin | Add a single user, and bulk-register users from the server's Excel template |
| Student | Dashboard (sample data for now), Courses, Tasks, Advisor and Profile tabs, log out |
| Staff, Employee | Placeholder home screen with log out |

Sign-in uses the NexED backend (`lib/core/network/api_constants.dart`,
docs at https://nexed-backend-six.vercel.app/api-docs). Access tokens last
15 minutes and are renewed automatically from the 30-day `refresh_token`
cookie (kept by the browser on web, and by the app on Android/iOS). "Remember
me" keeps the user signed in across restarts, in `flutter_secure_storage`.

## Requirements

- Flutter **3.47 or newer** (Dart 3.13+). The UI uses
  [`material_ui`](https://pub.dev/packages/material_ui), which replaced
  `package:flutter/material.dart` in Flutter 3.47.

## Run

```sh
flutter pub get
flutter run              # pick an Android/iOS device or Chrome
flutter test
flutter analyze
```

In debug builds the login screen shows **admin / student / staff** shortcut
buttons that skip sign-in. They are compiled out of release builds.

## Bulk upload

Admins download the server's Excel template from the app (**Download
template**), fill in one row per user (name, email, password, phonenumber,
national_id, address, gender, birth date, role), and upload it. The server
creates the valid accounts and reports each row it rejected, by row number.

## Project layout

```
lib/
  core/       constants, network (Dio client), navigation, storage, validators
  shared/     reusable widgets
  features/
    auth/     login, sign up
    admin/    admin home, Excel bulk upload
    student/  dashboard and tabs
    staff/    staff and employee home
```

## Releasing

**App ID:** `com.nexed.app` (Android `applicationId`, iOS bundle identifier).

**Android signing.** Create an upload key once and keep it out of git:

```sh
keytool -genkey -v -keystore ~/nexed-upload.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias upload
```

Then create `android/key.properties` (already in `.gitignore`):

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=/absolute/path/to/nexed-upload.jks
```

`flutter build appbundle` then signs with that key. Without the file, release
builds fall back to the debug key, which Google Play rejects.

**iOS signing** is set in Xcode (`ios/Runner.xcworkspace`, Runner target,
Signing & Capabilities) with your Apple team.
