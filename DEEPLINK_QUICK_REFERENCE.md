# 🚀 Android Deep Linking - Quick Reference

## The Problem
When users share SOS alerts via links like:
```
https://sovangels.com/map_screen?q=40.7128,-74.0060&userId=123&sosId=456
```
The links would open in the browser instead of the app.

## The Root Cause
1. ❌ Deep linking was disabled in AndroidManifest.xml
2. ❌ Intent filters were malformed
3. ❌ App wasn't listening for deep links
4. ❌ assetlinks.json wasn't in the app bundle

## The Solution
Four changes made to fix deep linking:

### Change 1: Enable Deep Linking
**File:** `android/app/src/main/AndroidManifest.xml`
```xml
<meta-data android:name="flutter_deeplinking_enabled" android:value="true" />
```

### Change 2: Fix Intent Filters
**File:** `android/app/src/main/AndroidManifest.xml`
```xml
<!-- Launcher -->
<intent-filter>
    <action android:name="android.intent.action.MAIN"/>
    <category android:name="android.intent.category.LAUNCHER"/>
</intent-filter>

<!-- Deep Link Handler -->
<intent-filter android:autoVerify="true">
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="https" android:host="sovangels.com" />
</intent-filter>
```

### Change 3: Add Deep Link Listener
**File:** `lib/main.dart`
```dart
import 'package:app_links/app_links.dart';

class _MyAppState extends State<MyApp> {
  late AppLinks appLinks;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  void _initDeepLinks() {
    appLinks = AppLinks();
    appLinks.uriLinkStream.listen((uri) {
      log('🔗 Deep link: $uri');
      _handleDeepLink(uri);
    });
  }

  void _handleDeepLink(Uri uri) {
    if (uri.path.contains('map_screen')) {
      final q = uri.queryParameters['q'];
      final userId = uri.queryParameters['userId'];
      final sosId = uri.queryParameters['sosId'];
      
      String routePath = '/map_screen?q=$q&userId=$userId&sosId=$sosId';
      AppRoutes.router.go(routePath);
    }
  }
}
```

### Change 4: Add assetlinks.json
**File:** `android/app/src/main/assets/.well-known/assetlinks.json`
```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "com.app.sovangles",
      "sha256_cert_fingerprints": [
        "BF:29:B9:89:6B:BF:FD:91:77:C8:BC:DD:60:AF:88:F1:DF:F5:66:A3:C8:16:83:8D:C5:D0:25:3B:50:7F:83:30",
        "36:62:82:79:67:89:89:41:99:75:F6:C7:40:9F:A4:15:97:9E:9C:75:F4:58:DA:AE:82:73:B1:B3:D5:88:3E:84",
        "56:41:7D:45:C9:49:BF:5B:C2:A7:FD:B7:F2:C5:27:C0:2D:03:A4:27:13:DA:93:1B:F1:FC:04:BC:7C:23:5C:39"
      ]
    }
  }
]
```

---

## How It Works

```
User clicks link
    ↓
Android OS receives link
    ↓
Checks assetlinks.json at https://sovangels.com/.well-known/assetlinks.json
    ↓
Verifies SHA256 fingerprints match
    ↓
Launches app (or delivers to running app)
    ↓
_initDeepLinks() listener receives URI
    ↓
_handleDeepLink() parses parameters
    ↓
GoRouter.go() navigates to /map_screen
    ↓
MapScreen displays location with userId & sosId
```

---

## Before vs After

| Scenario | Before | After |
|----------|--------|-------|
| Click SOS link | Opens in browser ❌ | Opens in app ✅ |
| App not running | Browser only ❌ | App launches ✅ |
| App already open | Link ignored ❌ | Routes to map ✅ |
| Share via WhatsApp | Browser link ❌ | Direct app open ✅ |

---

## Testing

### Test Deep Link (Cold Start)
```bash
adb shell am start -a android.intent.action.VIEW \
  -d "https://sovangels.com/map_screen?q=40.7128,-74.0060&userId=user123&sosId=sos456"
```

### View Logs
```bash
adb logcat | grep "Deep link"
```

### Expected Output
```
🔗 Deep link received: https://sovangels.com/map_screen?...
Processing deep link: https://sovangels.com/map_screen?...
Query params - q: 40.7128,-74.0060, userId: user123, sosId: sos456
Navigating to: /map_screen?q=40.7128,-74.0060&userId=user123&sosId=sos456
```

---

## Critical Requirement

**⚠️ MUST DO:** Backend team must deploy assetlinks.json

Your backend/web team needs to:
1. Place file at: `https://sovangels.com/.well-known/assetlinks.json`
2. Set CORS headers: `Access-Control-Allow-Origin: *`
3. Verify with: `curl https://sovangels.com/.well-known/assetlinks.json`

**Without this, deep linking will NOT work!**

---

## Troubleshooting

| Problem | Solution |
|---------|----------|
| Link opens in browser | Check assetlinks.json is accessible at `https://sovangels.com/.well-known/assetlinks.json` |
| App opens but wrong screen | Check logs: `adb logcat \| grep "Deep link"` |
| "Could not verify link" error | Verify SHA256 fingerprints match your signing key |
| No response | Fresh reinstall: `adb uninstall com.app.sovangles && flutter run` |

---

## Files Changed

```
✅ android/app/src/main/AndroidManifest.xml
   - flutter_deeplinking_enabled: false → true
   - Fixed intent filters

✅ lib/main.dart
   - Added: import 'package:app_links/app_links.dart'
   - Added: _initDeepLinks() method
   - Added: _handleDeepLink() method

✅ android/app/src/main/assets/.well-known/assetlinks.json
   - Created new file

📄 lib/utils/routes/app_routes.dart
   - No changes (already configured correctly)
```

---

## Next Steps

1. **Rebuild:** `flutter clean && flutter pub get && flutter run`
2. **Deploy:** Upload new APK to Play Store
3. **Backend:** Deploy assetlinks.json at `https://sovangels.com/.well-known/assetlinks.json`
4. **Test:** Use adb command above to test
5. **Verify:** Check logs and test SOS sharing

---

## Status

| Item | Status |
|------|--------|
| Code Changes | ✅ Complete |
| Android Config | ✅ Complete |
| Deep Link Handler | ✅ Complete |
| Route Configuration | ✅ Complete (no changes needed) |
| Testing | ⏳ Pending (your team) |
| Backend Deploy | ⏳ Pending (backend team) |
| Production Release | ⏳ Pending |

---

**Ready to test!** 🚀

