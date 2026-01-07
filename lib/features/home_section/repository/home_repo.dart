import 'package:sovangels/data/data%20sources/remote/network_api_service.dart';
import 'package:sovangels/utils/constants/app_urls.dart';

import '../../../utils/constants/enums.dart';

class HomeRepo {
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

  Future<MapSD> getEncodedPolyline(String encodedPolyline) async {
    try {
      final response = await services.sendHttpRequest0(
        url: AppUrls.getReportRoutes,
        method: DioMethod.get,
        queryParams: {'encodedPolyline': encodedPolyline},
        useToken: true,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<MapSD> getReportNearby() async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.getReportNearby,
        method: DioMethod.get,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<MapSD> getReportDetails(List<String> ids) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.getReportDetails,
        body: {'reports': ids}, // Send as array
        method: DioMethod.post,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<MapSD> sendEmergencyAlert() async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.sendEmergencyAlert,
        method: DioMethod.post,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<MapSD> cancelEmergencyAlert() async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.cancelEmergencyAlert,
        method: DioMethod.post,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<MapSD> getEmergencyAlertStatus() async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.getEmergencyAlertStatus,
        method: DioMethod.get,
        useToken: true,
        showToastOnError: false,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<MapSD> nearbyAlerts() async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.nearbyAlerts,
        method: DioMethod.get,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Like or dislike a report (support can be "like" or "dislike").
  Future<MapSD> reportSupport(String reportId, String support) async {
    try {
      return await services.sendHttpRequest(
        url: AppUrls.reportSupport,
        id: reportId,
        method: DioMethod.get,
        queryParams: <String, String>{'support': support},
        includeHeaders: true,
      );
    } catch (e) {
      rethrow;
    }
  }
}
