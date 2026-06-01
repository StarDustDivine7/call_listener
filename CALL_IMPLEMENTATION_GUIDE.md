# Call Implementation Guide

## Overview

This guide explains the call listening and call initiation implementation in the Call Lessener app.

## Architecture

### Services

1. **CallListenerService** (`lib/data/services/call_listener_service.dart`)
   - Listens to incoming, ongoing, and ended calls
   - Uses `phone_state` package for cross-platform call state monitoring
   - Emits call state changes through a Stream
   - Handles permissions automatically

2. **CallManagerService** (`lib/data/services/call_manager_service.dart`)
   - Makes direct phone calls using `flutter_phone_direct_caller`
   - Fallback to URL launcher if direct caller fails
   - Sends SMS messages
   - Handles all phone-related permissions

3. **CallLogService** (`lib/data/services/call_log_service.dart`)
   - Manages call log data
   - Integrates with CallListenerService
   - Provides pagination and filtering
   - Maintains call history

## Features Implemented

### Call Listening
- **Incoming Calls**: Detects when a call is incoming
- **Call Started**: Detects when a call is connected
- **Call Ended**: Detects when a call is disconnected
- **Call State Stream**: Real-time updates via Stream

### Call Making
- **Direct Call**: Makes calls using native phone functionality
- **URL Launcher Fallback**: Alternative method if direct call fails
- **SMS Support**: Send SMS messages
- **Permission Handling**: Automatic permission requests

## Usage

### Making a Call

```dart
final callManager = CallManagerService();
final success = await callManager.makeDirectCall('+1234567890');

if (success) {
  print('Call initiated');
} else {
  print('Failed to initiate call');
}
```

### Listening to Call State

```dart
final callListener = CallListenerService();
callListener.callStateStream.listen((state) {
  switch (state.status) {
    case PhoneStateStatus.CALL_INCOMING:
      print('Incoming call: ${state.phoneNumber}');
      break;
    case PhoneStateStatus.CALL_STARTED:
      print('Call started: ${state.phoneNumber}');
      break;
    case PhoneStateStatus.CALL_ENDED:
      print('Call ended: ${state.phoneNumber}');
      break;
    default:
      break;
  }
});
```

### Sending SMS

```dart
final callManager = CallManagerService();
final success = await callManager.sendSMS(
  '+1234567890',
  'Hello, this is a test message'
);
```

## Permissions Required

### Android
- `CALL_PHONE`: Make phone calls
- `READ_CALL_LOG`: Read call history
- `READ_CONTACTS`: Access contacts
- `READ_PHONE_STATE`: Listen to phone state changes
- `INTERNET`: Network access

### iOS
- `NSPhoneNumberFormattingException`: Phone call access
- `NSContactsUsageDescription`: Contacts access
- `NSCalendarsUsageDescription`: Calendar access

## Setup Instructions

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Android Configuration

See `ANDROID_SETUP.md` for detailed Android setup.

### 3. iOS Configuration

See `IOS_SETUP.md` for detailed iOS setup.

### 4. Run the App

```bash
flutter run
```

## Testing

### On Physical Device
1. Grant all permissions when prompted
2. Use the app to make calls
3. Observe call logs updating in real-time

### On Emulator
- Call listening may work
- Actual calls may not work (emulator limitation)
- Use Android Studio's emulator phone controls for testing

## Troubleshooting

### Calls Not Working
1. Check permissions are granted
2. Ensure device has cellular service
3. Check logcat/Console for errors
4. Verify phone number format is correct

### Call Listener Not Working
1. Ensure permissions are granted
2. Check that `CallListenerService` is initialized
3. Verify `phone_state` package is properly installed
4. Check device supports call state monitoring

### Permission Issues
1. Check `AndroidManifest.xml` has all required permissions
2. Verify `Info.plist` has required keys on iOS
3. Ensure app has runtime permissions granted
4. Check `permission_handler` configuration

## API Reference

### CallManagerService

```dart
// Make a direct call
Future<bool> makeDirectCall(String phoneNumber)

// Make a call via URL launcher (fallback)
Future<bool> makeCallViaUrlLauncher(String phoneNumber)

// Send SMS
Future<bool> sendSMS(String phoneNumber, String message)
```

### CallListenerService

```dart
// Get call state stream
Stream<PhoneState> get callStateStream

// Initialize call listener
Future<void> initializeCallListener()

// Dispose resources
void dispose()
```

## Best Practices

1. **Always check permissions** before making calls
2. **Handle errors gracefully** with try-catch blocks
3. **Dispose services** when no longer needed
4. **Test on physical devices** for accurate results
5. **Use fallback methods** in case primary method fails
6. **Validate phone numbers** before making calls
7. **Provide user feedback** for call operations

## Future Enhancements

1. Call recording (requires additional permissions)
2. Call forwarding integration
3. Conference calling support
4. VoIP integration
5. Call analytics and reporting
6. Custom call UI
7. Call scheduling
