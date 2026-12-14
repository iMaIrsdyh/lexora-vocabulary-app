# LEXORA 3018

Lexora is a contextual English vocabulary learning application built with Flutter.
It includes dictionary search, saved vocabulary and personal notes through SQLite,
flashcard practice, persisted appearance settings, and Firebase-ready authentication
entry points.

## Run and build

```shell
flutter pub get
flutter run
flutter test
flutter build apk --release --target-platform android-arm64
```

The arm64 release APK is written to
`build/app/outputs/flutter-apk/app-release.apk`.

## Authentication setup

Add the Android app to a Firebase project using application ID
`dev.appmob.ima.lexora_3018`, enable Email/Password in Authentication, and place
the downloaded `google-services.json` in `android/app/`. The Google Services
Gradle plugin and Firebase initialization are wired in the app; without the
project file, the app remains available in guest mode and authentication is
unavailable.

## Android release signing

Release builds use a release signing configuration only when
`android/key.properties` is present. Keep that file and the keystore out of
version control. It must define `storeFile`, `storePassword`, `keyAlias`, and
`keyPassword`; `storeFile` is relative to the `android/` directory. Without the
file, a release APK is unsigned and is not ready to publish.
