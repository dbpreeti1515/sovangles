# 📋 Android Deep Linking - Pre-Deployment Checklist

## Code Changes ✅

- [x] **AndroidManifest.xml updated**
  - [x] `flutter_deeplinking_enabled` set to `true`
  - [x] Intent filters cleaned up and separated
  - [x] HTTPS intent filter with `android:autoVerify="true"` added
  - [x] No conflicting scheme declarations

- [x] **lib/main.dart updated**
  - [x] `app_links` package imported
  - [x] `_initDeepLinks()` method implemented
  - [x] `_handleDeepLink()` method implemented
  - [x] Deep link listener initialized in `initState()`

- [x] **assetlinks.json created**
  - [x] File location: `android/app/src/main/assets/.well-known/assetlinks.json`
  - [x] Correct JSON structure
  - [x] Package name matches: `com.app.sovangles`
  - [x] All 3 SHA256 fingerprints included

- [x] **GoRouter configuration**
  - [x] Already handles query parameters for `/map_screen`
  - [x] No changes needed

---

## Pre-Release Verification

### Backend Team: assetlinks.json Deployment

- [ ] **File is accessible**
  ```bash
  curl https://sovangels.com/.well-known/assetlinks.json
  ```
  Should return valid JSON without errors

- [ ] **CORS headers are set**
  ```bash
  curl -I https://sovangels.com/.well-known/assetlinks.json
  ```
  Should show:
  ```
  Access-Control-Allow-Origin: *
  Content-Type: application/json
  ```

- [ ] **File is in correct location**
  - Path: `https://sovangels.com/.well-known/assetlinks.json`
  - NOT: `https://sovangels.com/assetlinks.json`

- [ ] **JSON is valid**
  - Check with online JSON validator
  - Verify no trailing commas
  - Verify colons in SHA256 fingerprints are escaped

### Mobile Team: App Configuration

- [ ] **Signing certificate fingerprints verified**
  ```bash
  keytool -list -v -keystore android/app/upload-keystore.jks | grep -A 1 "SHA256:"
  ```
  - Copy the SHA256 output
  - Verify it matches ONE of the three in assetlinks.json

- [ ] **APK/Build configured correctly**
  ```bash
  # For release build
  flutter build apk --release
  
  # Or for bundled release
  flutter build appbundle --release
  ```

- [ ] **Fresh installation tested**
  ```bash
  # Uninstall previous version
  adb uninstall com.app.sovangles
  
  # Install fresh
  adb install path/to/app-release.apk
  ```

---

## Testing Checklist

### Test 1: Cold Start Deep Link
```bash
adb shell am start -a android.intent.action.VIEW \
  -d "https://sovangels.com/map_screen?q=40.7128,-74.0060&userId=user123&sosId=sos456"
```
- [ ] App launches automatically
- [ ] MapScreen shows location 40.7128, -74.0060
- [ ] userId and sosId are passed correctly
- [ ] No crash or error

**Expected Log Output:**
```
🔗 Deep link received: https://sovangels.com/map_screen?q=40.7128,-74.0060&userId=user123&sosId=sos456
Processing deep link: https://sovangels.com/map_screen?...
Query params - q: 40.7128,-74.0060, userId: user123, sosId: sos456
Navigating to: /map_screen?q=40.7128,-74.0060&userId=user123&sosId=sos456
```

### Test 2: Hot Start Deep Link (App Running)
- [ ] Open app normally
- [ ] From another device, open browser and go to: `https://sovangels.com/map_screen?q=40.7128,-74.0060&userId=user123&sosId=sos456`
- [ ] Tap "Open with Sovangels" when prompted
- [ ] App navigates to MapScreen (no restart)
- [ ] Location displays correctly

### Test 3: Real SOS Flow
- [ ] Trigger SOS alert
- [ ] Capture/copy the shared link
- [ ] Open link on another device
- [ ] App opens with correct location
- [ ] SOS information displays

### Test 4: Various Query Combinations
- [ ] With all parameters: `?q=40.7128,-74.0060&userId=user123&sosId=sos456`
- [ ] With location only: `?q=40.7128,-74.0060`
- [ ] With userId only: `?userId=user123`
- [ ] With sosId only: `?sosId=sos456`

Each should handle gracefully without crashes.

### Test 5: Edge Cases
- [ ] Invalid latitude/longitude: `?q=invalid,coords` → Should show error or default
- [ ] Missing parameter: `?q=40.7128` → Should handle missing longitude
- [ ] Special characters in userId: `?userId=user%20123` → Should decode properly
- [ ] Very long sosId: Should not break navigation

---

## Debugging Commands

### View Live Logs
```bash
adb logcat | grep -E "(Deep link|🔗|❌|Navigating|flutter)"
```

### Filter by Deep Link Tags
```bash
adb logcat | grep "Deep link"
```

### Get SHA256 Fingerprint
```bash
keytool -list -v -keystore android/app/upload-keystore.jks
```
Look for: `SHA256: XX:XX:XX:...`

### Verify assetlinks.json
```bash
curl -v https://sovangels.com/.well-known/assetlinks.json | python -m json.tool
```

### Test Deep Link Resolution
```bash
adb shell cmd package query-all-uris https://sovangels.com/map_screen
```

---

## Deployment Steps

### Phase 1: Prepare (Before Release)
- [ ] All code changes implemented
- [ ] Tests pass locally
- [ ] assetlinks.json is accessible online
- [ ] SHA256 fingerprints verified
- [ ] APK/Bundle signed with correct key

### Phase 2: Beta Testing (Internal)
- [ ] Deep links work on internal devices
- [ ] All test cases pass
- [ ] No crashes or errors
- [ ] Logs are clean

### Phase 3: Production Release
- [ ] Update Play Store description if needed
- [ ] Upload APK/Bundle to Play Store
- [ ] Enable deep linking in Play Store settings
- [ ] Test after live release

### Phase 4: Post-Release Verification
- [ ] Test deep links from Play Store version
- [ ] Monitor crash reports for 24 hours
- [ ] Check logs for any deep link errors
- [ ] Announce feature to users

---

## Common Issues & Solutions

### Issue: App Opens in Browser
**Symptoms:** Link opens in Chrome instead of Sovangels
**Cause:** assetlinks.json not accessible or incorrectly formatted
**Solution:**
1. Verify `https://sovangels.com/.well-known/assetlinks.json` is accessible
2. Check JSON is valid (no syntax errors)
3. Verify CORS headers
4. Wait 24 hours for Android to refresh verification

### Issue: "Could Not Verify Link"
**Symptoms:** System dialog says "Could not verify link"
**Cause:** SHA256 fingerprints don't match
**Solution:**
1. Get correct fingerprint: `keytool -list -v -keystore upload-keystore.jks`
2. Update assetlinks.json with correct fingerprint
3. Rebuild and reinstall app

### Issue: Wrong Screen Opens
**Symptoms:** App opens but not to MapScreen
**Cause:** Deep link handler not routing correctly
**Solution:**
1. Check logs: `adb logcat | grep "Deep link"`
2. Verify route path is exactly `/map_screen`
3. Check query parameters are parsed
4. Verify GoRouter configuration

### Issue: No Response on Link Click
**Symptoms:** Nothing happens when clicking link
**Cause:** Deep link listener not initialized
**Solution:**
1. Verify app_links is imported
2. Verify `_initDeepLinks()` is called in initState
3. Check for initialization errors in logs
4. Reinstall app fresh

---

## Rollback Plan

If deep linking causes issues in production:

### Immediate Rollback
1. Revert changes:
   - AndroidManifest.xml (set `flutter_deeplinking_enabled` to `false`)
   - Remove deep link handler from main.dart
2. Rebuild and upload new APK to Play Store
3. Users must manually update to get fix

### Prevent Issue Escalation
1. Monitor crash reports every 1 hour for first 24 hours
2. Check for deep link related errors
3. Have communication ready for users if needed

---

## Sign-Off

- [ ] **Developer:** All code changes implemented and tested
  - Date: ___________
  - Name: ___________

- [ ] **Backend Team:** assetlinks.json deployed and verified
  - Date: ___________
  - Name: ___________

- [ ] **QA Team:** All test cases passed
  - Date: ___________
  - Name: ___________

- [ ] **Product Manager:** Ready for release
  - Date: ___________
  - Name: ___________

---

## Support Contacts

- **Flutter Deep Linking Issues:** [flutter.dev/docs/development/deep-linking](https://flutter.dev/docs/development/deep-linking)
- **Android Deep Linking:** [developer.android.com/training/app-links](https://developer.android.com/training/app-links)
- **app_links Package:** [pub.dev/packages/app_links](https://pub.dev/packages/app_links)

---

**Last Updated:** April 13, 2026
**Status:** Ready for Testing

