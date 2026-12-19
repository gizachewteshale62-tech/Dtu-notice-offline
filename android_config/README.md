# Android Configuration (after `flutter create --platforms=android .`)

Once Flutter SDK is installed on your machine, generate the Android project wrapper matching your installed Flutter/Gradle version:

```powershell
cd C:\Users\PC\Desktop\dtu_notice_offline
flutter create --platforms=android --org edu.dtu --project-name dtu_notice_offline .
```

Then verify these two values so the offline app installs **side by side** with your existing online Android app:

1. In `android/app/build.gradle.kts` (or `android/app/build.gradle`):
   - `namespace = "edu.dtu.notice_translator_offline"`
   - `applicationId = "edu.dtu.notice_translator_offline"`
   - `minSdk = 21` (or `24` if required by your plugins / Phase 2 runtime)

2. In `android/app/src/main/AndroidManifest.xml`:
   - `android:label="DTU Notice Offline"`
   - Optional permissions for camera capture:
     ```xml
     <uses-permission android:name="android.permission.CAMERA" />
     ```
   - Do **not** add `INTERNET` permission unless you later add optional in-app model downloads in Phase 2.
