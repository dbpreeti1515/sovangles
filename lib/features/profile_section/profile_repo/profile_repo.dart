import 'package:image_picker/image_picker.dart';
import 'package:sovangels/data/data%20sources/local/user_prefrence.dart';
import 'package:sovangels/data/data%20sources/remote/network_api_service.dart';
import 'package:sovangels/utils/constants/app_urls.dart';
import 'package:sovangels/utils/constants/enums.dart';

class ProfileRepo {
  final DioNetworkApiServices services = DioNetworkApiServices();
  final UserPreferences prefs = UserPreferences();
  // Update Profile details
  Future<MapSD> updateProfile(MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.updateProfile,
        method: DioMethod.patch,
        body: body,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Update Profile Picture
  Future<MapSD> updateProfilePicture(XFile profilePicture) async {
    try {
      return await services.sendHttpRequest(
        url: AppUrls.updateProfilePicture,
        method: DioMethod.put,
        files: {
          'profilePicture': [profilePicture],
        },
        includeHeaders: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Update Password
  Future<MapSD> updatePassword(MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.updatePassword,
        method: DioMethod.put,
        body: body,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Verify Update Phone Number
  Future<MapSD> verifyNewPhoneNumber(MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.verifyNewPhoneNumber,
        method: DioMethod.post,
        body: body,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // for get emergency contact
  Future<MapSD> getEmergencyContact() async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.getEmergencyContact,
        method: DioMethod.get,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // for add emergency contact
  Future<MapSD> addEmergencyContact(MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.addEmergencyContact,
        method: DioMethod.post,
        body: body,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // for edit emergency contact
  Future<MapSD> editEmergencyContact(String id, MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: "${AppUrls.updateEmergencyContact}/$id",
        method: DioMethod.put,
        body: body,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // for delete emergency contact
  Future<MapSD> deleteEmergencyContact(String id) async {
    try {
      return await services.sendHttpRequest0(
        url: "${AppUrls.deleteEmergencyContact}/$id",
        method: DioMethod.delete,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // for help and support
  Future<MapSD> helpAndSupport(MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.helpAndSupport,
        method: DioMethod.post,
        body: body,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // for get notification settings
  Future<MapSD> getNotificationSettings() async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.getNotificationSettings,
        method: DioMethod.get,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // for update notification settings
  Future<MapSD> updateNotificationSettings(MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.updateNotificationSettings,
        method: DioMethod.put,
        body: body,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // for get privacy policy
  Future<MapSD> getPrivacyPolicy() async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.getPrivacyPolicy,
        method: DioMethod.get,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // for get term and condition
  Future<MapSD> getTermAndCondition() async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.getTermAndCondition,
        method: DioMethod.get,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // for delete account
  Future<MapSD> deleteAccount() async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.deleteAccount,
        method: DioMethod.delete,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // for logout
  Future<MapSD> logout(MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.logout,
        method: DioMethod.post,
        useToken: true,
        body: body,
      );
    } catch (e) {
      rethrow;
    }
  }

  // For Get Veriff Web View
  Future<MapSD> startVeriffSession() async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.startVeriffSession,
        method: DioMethod.post,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // For Get Veriff Web View
  Future<MapSD> updateStatus() async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.updateVeriffStatus,
        method: DioMethod.get,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // For Get Veriff Web View
  Future<MapSD> getMyReports({required int page, required int limit}) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.getMyReports,
        method: DioMethod.get,
        queryParams: {
          "page": page,
          "limit": limit,
        },
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  // For Delete Report
  Future<MapSD> deleteMyReport(String id) async {
    try {
      return await services.sendHttpRequest0(
        url: "${AppUrls.getMyReports}/$id",
        method: DioMethod.delete,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }
}
