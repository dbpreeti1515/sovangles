import 'dart:developer';

import 'storage_utility.dart';

class UserPreferences {
  final AppLocalStorage _storage = AppLocalStorage.instance();

  //------------------------------------ First-Time App Open ------------------------------------//

  // -- Set isFirstTime
  Future<void> setIsFirstTime(bool isFirstTime) async {
    await _storage.writeData('isFirstTime', isFirstTime);
  }

  // -- isFirstTime if Null
  Future<void> setIsFirstTimeIfNull() async {
    await _storage.writeDataIfNull('isFirstTime', true);
  }

  // -- Get isFirstTime
  Future<bool> getIsFirstTime() async {
    return _storage.readData<bool>('isFirstTime') ?? true;
  }

  // -- Set isFirstTime to false after onboarding
  Future<void> setIsFirstTimeFalse() async {
    await _storage.writeData('isFirstTime', false);
  }

  //------------------------------------ Login Status Management ------------------------------------//

  // -- Set login status
  Future<void> setIsLoggedIn(bool isLoggedIn) async {
    await _storage.writeData('isLoggedIn', isLoggedIn);
  }

  // -- Get login status
  Future<bool> getIsLoggedIn() async {
    return _storage.readData<bool>('isLoggedIn') ?? false;
  }

  // -- Remove login status (logout)
  Future<void> removeIsLoggedIn() async {
    await _storage.removeData('isLoggedIn');
    log("Login Status Removed");
  }

  //------------------------------------ Token Management ------------------------------------//

  // -- Set token (auth token)
  Future<void> setToken(String authToken) async {
    await _storage.writeData('x-auth-token', authToken);
    log("--> $authToken Token Saved");
  }

  Future<String?> getUserName() async {
    return _storage.readData<String>('user_name');
  }

  Future<String?> getUserId() async {
    return _storage.readData<String>('user_id');
  }

  // -- Get token (auth token)
  Future<String?> getToken() async {
    return _storage.readData<String>('x-auth-token');
  }

  // -- Remove token (auth token)
  Future<void> removeToken() async {
    await _storage.removeData('x-auth-token');
  }

  // -- log token (auth token)
  Future<void> logToken() async {
    final token = await getToken();
    if (token != null) {
      log("Token: $token");
    }
  }
  //------------------------------------ User ID Management ------------------------------------//

  // -- Set user-id
  Future<void> setUserId(String id) async {
    await _storage.writeData("user_id", id);
  }

  Future<void> setUserName(String name) async {
    await _storage.writeData("user_name", name);
  }

  //------------------------------------ Device Token Management ------------------------------------//

  // // -- set device token
  // Future<void> setDeviceToken(String deviceToken) async {
  //   await _storage.writeData('device_token', deviceToken);
  //   log("--> $deviceToken DeviceToken Saved");
  // }

  // // -- Get device token
  // Future<String?> getDeviceToken() async {
  //   return _storage.readData<String>('device_token');
  // }

  // // -- Remove device token
  // Future<void> removeDeviceToken() async {
  //   await _storage.removeData('device_token');
  // }

  // // -- log device token
  // Future<void> logDeviceToken() async {
  //   final deviceToken = await getDeviceToken();
  //   if (deviceToken != null) {
  //     log("Device Token: $deviceToken");
  //   }
  // }

  //------------------------------------ Header Management ------------------------------------//

  // -- Get header
  Future<Map<String, String>> getHeader1(bool useToken) async {
    final String? token = await getToken();
    return {
      if (useToken) 'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      "Accept": "application/json",
    };
  }

  Future<Map<String, String>> getHeader() async {
    final String? token = await getToken();
    // final String? token = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOiI2ODhjNjY1OGRiNDM1OWEyNzUwMjdkODciLCJlbWFpbCI6ImpvZmFrODUwMzBAZGV2ZGlncy5jb20iLCJpYXQiOjE3NTQwMzE3MzYsImV4cCI6MTc1NjYyMzczNn0.3kKDkBxQAM0-FlNawlIAiz1ZEo_NZa8kuCuScAlFbFM";
    return {
      // if(useToken)
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      "Accept": "application/json",
    };
  }
  //------------------------------------ Clear All Data (Logout) ------------------------------------//

  Future<void> clearAll() async {
    final bool isFirstTime = await getIsFirstTime();
    await _storage.clearAll();
    setIsFirstTime(isFirstTime);
  }

  //------------------------------------ Full User Data Management ------------------------------------//

  /// Stores full user data
  Future<void> setUserData(Map<String, dynamic> userData) async {
    await _storage.writeData('user_data', userData);
  }

  /// Retrieves full user data
  Future<Map<String, dynamic>?> getUserData() async {
    return _storage.readData<Map<String, dynamic>>('user_data');
  }

  /// Removes full user data
  Future<void> removeUserData() async {
    await _storage.removeData('user_data');
  }

  //------------------------------------ Notification Management ------------------------------------//

  // -- Set user managed notifications flag
  Future<void> setUserManagedNotifications(bool value) async {
    await _storage.writeData('user_managed_notifications', value);
    log("User Managed Notifications: $value");
  }

  // -- Get user managed notifications flag
  Future<bool> getUserManagedNotifications() async {
    return _storage.readData<bool>('user_managed_notifications') ?? false;
  }

  // -- Remove user managed notifications flag
  Future<void> removeUserManagedNotifications() async {
    await _storage.removeData('user_managed_notifications');
    log("User Managed Notifications Removed");
  }
}
