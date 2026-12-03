# Mengបកប្រែរឿង — Stage 1 Foundation

Starter project for a Flutter Android app + FastAPI backend.

## Included
- Flutter app shell with Home, Projects, Settings navigation
- Video picker (selects a video from the device)
- Backend connection settings and `/health` check
- FastAPI health endpoint and a basic upload endpoint
- GitHub Actions workflow to build an ARM64 release APK

## Requirements
- Flutter stable, Java 17, Android SDK
- Python 3.10+ for the backend
- Android device: Android 7.0+ recommended (minSdk 24)

## Run Flutter app
```bash
cd flutter_app
flutter create --platforms=android --org com.mengdub --project-name meng_bokprae_roeung .
# Keep the existing lib/, pubspec.yaml and assets/ files.
flutter pub get
flutter run
```

If `flutter create` asks to overwrite files, do not overwrite `lib/` or `pubspec.yaml`.
It is safer to run `flutter create` in an empty temporary directory, then copy its
`android/` folder into `flutter_app/`.

## Run FastAPI backend
```bash
cd backend
python -m venv .venv
# Windows:
.venv\Scripts\activate
# macOS/Linux:
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```
Open `http://127.0.0.1:8000/health`.

For a physical Android phone, `127.0.0.1` points to the phone itself, not your PC.
Set the app backend URL to your PC's LAN IP, e.g. `http://192.168.1.20:8000`.
Both devices must be on the same network. For production, use HTTPS.

## GitHub Actions
Copy `.github/workflows/build-apk.yml` into the repository's `.github/workflows/`.
Push to `main` or `master`, or run it manually from Actions. Download the APK
from the workflow run's Artifacts section.

## Stage 1 boundary
This is the foundation only. Transcription, translation, TTS, voice cloning,
subtitle rendering, audio mixing and final video export are not implemented yet.
They will be added in later stages. Do not put API keys in source code or commit them.
