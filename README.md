# to_do_list

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Project Overview
A simple Flutter to-do list app that demonstrates task creation, editing, deletion, task prioritization, local caching, and optional Firebase sync.

## Features
- Create, edit and delete tasks
- Task priority levels (low, medium, high)
- Local cache and optional Firebase synchronization
- Email/password authentication (Firebase)
- Theming and user settings

## Requirements
- Flutter (stable) — see https://docs.flutter.dev/get-started/install
- Dart SDK compatible with the Flutter version
- Platform tooling: Android Studio / Xcode for Android/iOS builds

## Setup
1. Install Flutter and required platform tooling.
2. From the project root run:

   flutter pub get

3. Configure Firebase if you want cloud sync: update `firebase_options.dart`, and ensure `android/app/google-services.json` and `ios/GoogleService-Info.plist` are in place.

## Running the app
- Run on a connected device or simulator:

  flutter run

- Build a release APK (Android):

  flutter build apk --release

## Testing
Run unit and widget tests with:

  flutter test

## Contributing
Contributions are welcome. Please open issues or pull requests with clear descriptions of changes or bugfixes.

## License
Add your project license details here.
