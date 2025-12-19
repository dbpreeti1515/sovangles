import 'package:sovangels/data/data%20sources/remote/network_api_service.dart';
import 'package:sovangels/utils/constants/app_urls.dart';

import '../../../utils/constants/enums.dart';

class UserRepo {
  final DioNetworkApiServices services = DioNetworkApiServices();
  Future<MapSD> getUserProfile() async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.getUserProfile,
        method: DioMethod.get,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<MapSD> getProfileOverview() async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.getProfileOverview,
        method: DioMethod.get,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

Future<MapSD> updateUserCurrentLocation(MapSD body) async {
  try {
    return await services.sendHttpRequest0(
      url: AppUrls.updateUserCurrentLocation,
      method: DioMethod.patch,
      body: body,
      useToken: true,
    );
  } catch (e) {
    rethrow;
  }
}

}
