# Academy Monorepo
This repository is split into two folders:
- `frontend/` — Flutter app
- `backend/` — mock HTTP API server
## Run the backend
```powershell
cd C:\Users\lenovo\AndroidStudioProjects\academy\academy_flutter\backend
dart pub get
dart run bin\server.dart
```
## Run the frontend
### Mock mode
```powershell
cd C:\Users\lenovo\AndroidStudioProjects\academy\academy_flutter\frontend
flutter pub get
flutter run
```
### Backend mode on Android emulator
```powershell
cd C:\Users\lenovo\AndroidStudioProjects\academy\academy_flutter\frontend
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```
## Notes
- Use `10.0.2.2` from the Android emulator to reach the host machine.
- For a physical phone, replace it with your PC's local IP address.
- If Flutter shows a DDS/service protocol error, try `--disable-dds`.
