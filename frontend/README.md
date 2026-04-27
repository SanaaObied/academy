# Academy Frontend

Flutter front-end for the Academy app.

This app can run in two modes:

- **Mock mode**: uses local in-app mock data.
- **Backend mode**: calls the HTTP API in `../backend`.

## Included Features

- Mock sign in flow
- Courses list with search
- Course detail with lessons
- Enroll and offline download toggles
- Schedule tab for upcoming sessions
- Profile tab with learning stats

## Project Structure

- `lib/src/data/academy_api.dart`: shared API contract
- `lib/src/data/mock_academy_api.dart`: local fallback data source
- `lib/src/data/remote_academy_api.dart`: HTTP client for the backend
- `lib/src/state/academy_controller.dart`: app state and business logic
- `lib/src/ui/`: login, home, and course detail screens

## Run the backend

```powershell
cd C:\Users\lenovo\AndroidStudioProjects\academy\academy_flutter\backend
dart pub get
dart run bin\server.dart
```

## Run the frontend

Mock mode:

```powershell
cd C:\Users\lenovo\AndroidStudioProjects\academy\academy_flutter\frontend
flutter pub get
flutter run
```

Backend mode on Android emulator:

```powershell
cd C:\Users\lenovo\AndroidStudioProjects\academy\academy_flutter\frontend
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

If you see a DDS / service protocol error, try this recovery flow:

```powershell
flutter doctor --android-licenses
flutter clean
flutter pub get
flutter run --disable-dds
```

If you are using an emulator or phone and the issue continues, also try:

```powershell
adb kill-server
adb start-server
flutter devices
flutter run -d <device_id> --disable-dds
```

## Build APK

```powershell
cd C:\Users\lenovo\AndroidStudioProjects\academy\academy_flutter\frontend
flutter build apk --release
```

APK output path:
`build\app\outputs\flutter-apk\app-release.apk`
