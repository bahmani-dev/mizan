# Mizan – Phase 3 (distance) + Phase 7 (notifications, widgets) setup

Everything below is configuration that cannot be shipped as code. Do it once, in this order.
**None of the native code (Kotlin/Swift) or Firebase wiring has been compiled or run by the author – test on real devices.**

## 0. Commands
```powershell
cd E:\projects\mizan\mizan
Expand-Archive -Force "$HOME\Downloads\mizan_phase3_7.zip" -DestinationPath .
flutter pub get
flutter test
```
Package id assumed: `com.mizan.mizan` (the result of `flutter create . --org com.mizan --project-name mizan`).
If yours differs, move the Kotlin files to the matching folder, fix their `package` line and the
`qualifiedAndroidName` in `lib/features/widgets/data/widget_sync_service.dart`.

## 1. Android
**`android/app/build.gradle(.kts)`** (Kotlin DSL shown)
```kotlin
android {
    compileSdk = 35                       // required by flutter_local_notifications 19
    defaultConfig { minSdk = 24 }         // ARCore + Firebase
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }
    kotlinOptions { jvmTarget = "11" }
}
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("com.google.ar:core:1.46.0")   // newer is fine
}
plugins { id("com.google.gms.google-services") }  // add to the existing plugins block
```
**`android/settings.gradle.kts`** → in `plugins { }` add
`id("com.google.gms.google-services") version "4.4.2" apply false`.
Put `google-services.json` (Firebase console → Android app `com.mizan.mizan`) in `android/app/`.

**`android/app/src/main/AndroidManifest.xml`**
```xml
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-feature android:name="android.hardware.camera" android:required="false"/>
<uses-feature android:name="android.hardware.camera.ar" android:required="false"/>
<application ...>
  <meta-data android:name="com.google.ar.core" android:value="optional"/>

  <!-- flutter_local_notifications: scheduled + after-reboot delivery -->
  <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
  <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
      <action android:name="android.intent.action.BOOT_COMPLETED"/>
      <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
    </intent-filter>
  </receiver>

  <!-- Home-screen widget -->
  <receiver android:name=".MizanWidgetProvider" android:exported="true">
    <intent-filter><action android:name="android.appwidget.action.APPWIDGET_UPDATE"/></intent-filter>
    <meta-data android:name="android.appwidget.provider" android:resource="@xml/mizan_widget_info"/>
  </receiver>
</application>
```
`MainActivity.kt` in the zip registers the measurement plugin. If your MainActivity already has changes, keep them and only add the `flutterEngine.plugins.add(MeasurementPlugin())` line.

## 2. iOS (needs a Mac + Xcode)
1. Deployment target **15.0** (Firebase iOS SDK 12 requires it; ARKit scene depth needs 14+): Xcode → Runner → General, and `platform :ios, '15.0'` in `ios/Podfile`.
2. Add the Swift files in `ios/Runner/` to the **Runner** target (drag into Xcode, "Add to targets: Runner").
3. `Info.plist`: `NSCameraUsageDescription` = "Mizan uses the camera to estimate distances. Images never leave your phone."
4. `AppDelegate.swift` – add inside `didFinishLaunchingWithOptions`, after `GeneratedPluginRegistrant.register(with: self)`:
```swift
if let registrar = self.registrar(forPlugin: "MeasurementPlugin") { MeasurementPlugin.register(with: registrar) }
```
(Newer Flutter templates with implicit engine: register in `didInitializeImplicitFlutterEngine` using the engine's registrar instead.)
5. Capabilities (Runner → Signing & Capabilities): **Push Notifications**, **Background Modes → Remote notifications**, **App Groups** (`group.com.mizan.mizan`).
6. `GoogleService-Info.plist` (Firebase console → iOS app) into `ios/Runner/` via Xcode. In Firebase console → Project settings → Cloud Messaging, upload your **APNs auth key**.
7. **Widget:** File → New → Target → *Widget Extension* named `MizanWidget` (untick Live Activity/Configuration Intent). Replace its Swift file with `ios/MizanWidget/MizanWidget.swift`. Add the same **App Group** to the widget target.

## 3. Firebase
Create the project, register both apps, enable Cloud Messaging. The app calls `Firebase.initializeApp()` with the native config files (no `firebase_options.dart` needed). If Firebase is missing/broken the app keeps working: push is disabled, local daily reminders still run, and the settings screen says so.

## 4. Notifications – what is built
* **Daily reminders are local** (user's time, quiet hours, works offline). The text is a snapshot of the latest cached prices, rebuilt every time the app starts or settings change; delivery is *inexact* (no exact-alarm permission) and the OS may delay it.
* **FCM topics** `rates_<lang>` / `gold_<lang>` (en, fa, ps) follow the user's switches, topics of interest and language. Foreground messages are shown through local notifications and respect quiet hours.
* **Quiet hours cannot suppress a push the OS shows by itself** while the app is closed. Use *data-only* messages (`title`, `body`, `route` in `data`) if you need that; the background handler then applies quiet hours.
* `server/functions/` is an **optional** scheduled Cloud Function (09:00 Asia/Kabul) that publishes to those topics. If you deploy it, build with `--dart-define=LOCAL_DAILY=false` to avoid duplicate daily notifications.
* Tapping a notification only opens `/`, `/exchange` or `/gold` (allow-list).

## 5. Gold key (from Phase 5)
`flutter run --dart-define=GOLD_API_KEY=...` for development; for release use the proxy in `server/gold-proxy-worker.js`.

## 6. Distance – what is built and what is not
Built: capability detection, automatic method choice, ARCore raw depth + confidence, ARKit smoothed scene depth, native intrinsics with depth-vs-image scaling, median/outlier/temporal filtering, quality + confidence + hints, known-object pinhole mode with depth cross-check, Camera2-based geometry fallback for phones without ARCore, camera released on pause/leave.

**Not built (be aware):**
* **Multiple-object mode** – needs an object-detection model (your SRS section 22 lists it as undecided). The button is disabled and says why. Tell me ML Kit / MediaPipe / YOLO and I will add it.
* **Depth Anything V2 / AI depth** – deliberately absent: it is relative depth and the SRS forbids presenting it as metric.
* **Checkerboard calibration** – development-only per the SRS; not exposed to users.
* Android phones without ARCore get *approximate* calibration (sensor size + focal length); the UI says "approximate" and confidence is capped low.

### Validation protocol (SRS 19.7) – you must run this
For each device class, measure a flat target at 0.5, 1, 2, 3, 5, 10 m with a laser meter, in bright/dim light and on matte/glossy surfaces, 5 readings each.
`Error % = |measured − actual| / actual × 100`. Record the table; do **not** publish an accuracy claim until you have it.
Expected-to-be-poor: beyond ~5 m (ARCore/LiDAR depth) – the app flags these as "too far".

## 7. Widgets
One combined "Mizan" widget (rates + 22K/21K gold + update time) on Android and iOS. It shows the data the app last stored (updated whenever the dashboard refreshes) and opens the app when tapped. Not built: per-tool shortcut widgets and deep links from the widget to a specific screen.
