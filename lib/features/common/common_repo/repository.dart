import 'package:sovangels/data/data%20sources/remote/network_api_service.dart';
import 'package:sovangels/utils/constants/app_urls.dart';
import 'package:sovangels/utils/constants/enums.dart';

class CommonRepo {
  final DioNetworkApiServices services = DioNetworkApiServices();

  Future<MapSD> getIncidentTypes() async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.getIncidentTypes,
        method: DioMethod.get,
        useToken: true,
      );
    } catch (e) {
      rethrow;
    }
  }
}
