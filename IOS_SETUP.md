# iOS Setup Instructions

## Required Permissions

Add the following to `ios/Runner/Info.plist`:

```xml
<key>NSPhoneNumberFormattingException</key>
<string>The app needs access to make phone calls</string>
<key>NSContactsUsageDescription</key>
<string>The app needs access to your contacts</string>
<key>NSCalendarsUsageDescription</key>
<string>The app needs access to your calendar</string>
```

## Capabilities

In Xcode:
1. Select Runner project
2. Select Runner target
3. Go to Signing & Capabilities
4. Add "CallKit" capability (if available)

## CocoaPods

Make sure your `ios/Podfile` has:

```ruby
platform :ios, '12.0'

post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
  end
end
```

## Build Settings

Ensure the following in Xcode:
- Minimum Deployment Target: iOS 12.0 or higher
- Swift Language Version: 5.0 or higher

## Phone State Listener

The `phone_state` package on iOS uses CallKit framework which requires:
- iOS 10.0 or higher
- Proper entitlements configured

## Testing

To test call functionality:
1. Run the app on a physical iOS device
2. Grant permissions when prompted
3. Try making a call from the app

## Troubleshooting

If calls are not working:
1. Check that permissions are granted in Settings > Call Lessener
2. Ensure the device has cellular service
3. Check Console.app for any error messages
4. Verify CallKit entitlements are properly configured
