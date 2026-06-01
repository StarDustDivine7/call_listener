# Android Setup Instructions

## Required Permissions

Add the following permissions to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.CALL_PHONE" />
<uses-permission android:name="android.permission.READ_CALL_LOG" />
<uses-permission android:name="android.permission.READ_CONTACTS" />
<uses-permission android:name="android.permission.READ_PHONE_STATE" />
<uses-permission android:name="android.permission.INTERNET" />
```

## Gradle Configuration

Make sure your `android/app/build.gradle` has the following:

```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```

## Runtime Permissions

The app uses `permission_handler` package which automatically handles runtime permissions on Android 6.0+.

## Phone State Listener

The `phone_state` package requires:
- Android 5.0 (API 21) or higher
- Proper permissions granted at runtime

## Testing

To test call functionality:
1. Run the app on a physical device (emulator may not support actual calls)
2. Grant all required permissions when prompted
3. Try making a call from the app

## Troubleshooting

If calls are not working:
1. Check that all permissions are granted in Settings > Apps > Call Lessener > Permissions
2. Ensure the device has a valid SIM card
3. Check logcat for any error messages: `flutter logs`
