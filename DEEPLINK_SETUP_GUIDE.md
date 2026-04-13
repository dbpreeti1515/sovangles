# Android Deep Linking Setup Guide - Sovangels App

## Overview
This document outlines the complete deep linking implementation for the Sovangels app, enabling users to open SOS location links (`https://sovangels.com/map_screen?q=lat,lng&userId=X&sosId=Y`) directly from the app.

---

## Changes Made

### 1. ✅ AndroidManifest.xml - Updated Intent Filters

**File:** `android/app/src/main/AndroidManifest.xml`

**Changes:**
- ✅ Enabled `flutter_deeplinking_enabled` to `true` (was `false`)
- ✅ Cleaned up conflicting intent filters
- ✅ Added proper HTTPS intent filter for `https://sovangels.com` with `android:autoVerify="true"`
- ✅ Kept Veriff callback handler for custom scheme

**Key Configuration:**
```xml
<!-- Deep Linking: HTTPS for map_screen and other routes -->
<intent-filter android:autoVerify="true">
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="https" android:host="sovangels.com" />
</intent-filter>
```

---

### 2. ✅ assetlinks.json - Created in Correct Location

**File:** `android/app/src/main/assets/.well-known/assetlinks.json`

**Created:** Yes, in the correct directory structure
- **Must be served at:** `https://sovangels.com/.well-known/assetlinks.json`
- **Contains:** All 3 SHA256 certificate fingerprints (Release, Debug, PlayStore)
- **Package name:** `com.app.sovangles` (matches AndroidManifest)

**Important:** Make sure your web server hosts this file at the exact location with proper CORS headers:
```
Access-Control-Allow-Origin: *
Content-Type: application/json
```

---

### 3. ✅ main.dart - Added Deep Link Listener

**File:** `lib/main.dart`

**Changes:**
- ✅ Imported `app_links` package
- ✅ Added `_initDeepLinks()` method to listen for incoming deep links
- ✅ Added `_handleDeepLink()` to parse and route deep links to GoRouter
- ✅ Handles cold start and app already running scenarios

**How it works:**
1. When a user clicks a link like `https://sovangels.com/map_screen?q=40.7128,-74.0060&userId=123&sosId=456`
2. Android OS verifies the link using assetlinks.json
3. App intercepts the link and extracts query parameters
4. Deep link handler parses the parameters and routes to `/map_screen` with query params
5. GoRouter navigates to MapScreen with location, userId, and sosId

---

### 4. ✅ GoRouter Configuration (Already in Place)

**File:** `lib/utils/routes/app_routes.dart`

**Status:** Already configured to handle map_screen route with query parameters
```dart
GoRoute(
  path: AppConstants.mapRoute,  // '/map_screen'
  pageBuilder: (context, state) {
    final q = state.uri.queryParameters['q'];
    final userId = state.uri.queryParameters['userId'];
    final sosId = state.uri.queryParameters['sosId'];
    // ... parses latitude/longitude and creates MapScreen
  },
)
```

---

## Testing Instructions

### Test 1: Cold Start Deep Link (Most Important for SOS Sharing)
```bash
# Open a terminal and run this command:
adb shell am start -a android.intent.action.VIEW \
  -d "https://sovangels.com/map_screen?q=40.7128,-74.0060&userId=user123&sosId=sos456"
```

**Expected Result:**
- App launches (if not already open)
- Directly opens MapScreen showing the location (40.7128, -74.0060)
- User information displays userId and sosId

### Test 2: App Already Running (Hot Link)
1. Go to Settings → Notifications → Chrome (or any browser)
2. Open this URL: `https://sovangels.com/map_screen?q=40.7128,-74.0060&userId=user123&sosId=sos456`
3. Tap "Open with Sovangels"

**Expected Result:**
- MapScreen opens with the location
- No app restart needed

### Test 3: Actual SOS Sharing Flow
1. Trigger an SOS alert in the app
2. Share the generated link with another device
3. Tap the link on the receiving device
4. App should open to the map with the SOS location

---

## Verification Checklist

- [ ] **assetlinks.json is served correctly**
  - Test: `curl https://sovangels.com/.well-known/assetlinks.json`
  - Should return valid JSON without errors
  
- [ ] **SHA256 fingerprints are correct**
  - Get your release key fingerprint:
    ```bash
    keytool -list -v -keystore android/app/upload-keystore.jks
    ```
  - Verify it matches one of the three in assetlinks.json

- [ ] **AndroidManifest.xml is valid**
  - Check: `flutter_deeplinking_enabled` is `true`
  - Check: HTTPS intent filter with `android:autoVerify="true"` exists

- [ ] **Deep link handler is active**
  - Check: `app_links` package is imported in main.dart
  - Check: `_initDeepLinks()` is called in `initState()`

---

## How to Verify assetlinks.json is Correct

Your backend team should:

1. **Place file at:** `https://sovangels.com/.well-known/assetlinks.json`
2. **Test accessibility:**
   ```bash
   curl -H "Access-Control-Allow-Origin: *" \
     https://sovangels.com/.well-known/assetlinks.json
   ```
3. **Verify JSON format:**
   - Use online JSON validator
   - Check for proper escaping of colons in SHA256 fingerprints

---

## Troubleshooting

### Link Opens in Browser Instead of App
- **Issue:** assetlinks.json not accessible or incorrectly formatted
- **Fix:** 
  - Verify file is at `https://sovangels.com/.well-known/assetlinks.json`
  - Check CORS headers are set
  - Validate JSON format

### App Opens but Wrong Screen
- **Issue:** Deep link handler not routing correctly
- **Fix:**
  - Check logs: `adb logcat | grep "Deep link"`
  - Verify route path is exactly `/map_screen`
  - Check query parameters are being passed

### "Could Not Verify Link" Error
- **Issue:** SHA256 fingerprints don't match app's signing certificate
- **Fix:**
  - Get correct fingerprint: `keytool -list -v -keystore upload-keystore.jks`
  - Update assetlinks.json with correct fingerprints
  - Rebuild and reinstall app

### Deep Link Not Triggering
- **Issue:** App might need fresh install or verification
- **Fix:**
  ```bash
  # Uninstall and reinstall app
  adb uninstall com.app.sovangles
  flutter run
  
  # Then test deep link
  adb shell am start -a android.intent.action.VIEW \
    -d "https://sovangels.com/map_screen?q=40.7128,-74.0060"
  ```

---

## SOS Link Generation

When creating SOS alerts, the app generates links like:
```
https://sovangels.com/map_screen?q=40.7128,-74.0060&userId=user123&sosId=sos456
```

**Parameters:**
- `q` = Latitude,Longitude of SOS location
- `userId` = Current user's ID
- `sosId` = SOS alert ID for tracking

This link is shared via WhatsApp, SMS, etc., and now users can click it to open the app directly.

---

## Additional Notes

- The app uses both `go_router` (for internal routing) and `app_links` (for OS-level deep link interception)
- Deep links work on Android 6.0+ (API 23+)
- iOS deep linking might require similar configuration (not covered in this guide)
- The `android:autoVerify="true"` attribute makes Android automatically verify the digital asset link

---

## Files Modified

1. ✅ `android/app/src/main/AndroidManifest.xml` - Fixed intent filters
2. ✅ `android/app/src/main/assets/.well-known/assetlinks.json` - Created with correct structure
3. ✅ `lib/main.dart` - Added deep link listener
4. ✅ `lib/utils/routes/app_routes.dart` - Already configured (no changes needed)

---

## Next Steps

1. **Backend Team:** Ensure assetlinks.json is served at `https://sovangels.com/.well-known/assetlinks.json`
2. **Test:** Run the testing commands above
3. **Monitor:** Check app logs during deep link testing: `adb logcat | grep "Deep link"`
4. **Deploy:** Update app in Play Store with these changes

---

**Questions?** Review the log output when testing:
```bash
# Watch logs in real-time:
adb logcat | grep -E "(Deep link|🔗|❌|Navigation)"
```

Look for logs like:
- `🔗 Deep link received: https://sovangels.com/map_screen?...`
- `Processing deep link: ...`
- `Navigating to: /map_screen?q=40.7128,-74.0060&userId=...`

