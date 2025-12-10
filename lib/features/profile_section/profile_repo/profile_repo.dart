import 'package:image_picker/image_picker.dart';
import 'package:sovangels/data/data%20sources/remote/network_api_service.dart';
import 'package:sovangels/utils/constants/app_urls.dart';
import 'package:sovangels/utils/constants/enums.dart';

class ProfileRepo {
  final DioNetworkApiServices services = DioNetworkApiServices();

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
        files: {'profilePicture': profilePicture},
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
}
