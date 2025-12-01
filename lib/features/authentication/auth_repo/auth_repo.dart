import 'package:sovangels/data/data%20sources/remote/network_api_service.dart';
import 'package:sovangels/utils/constants/app_urls.dart';

import '../../../utils/constants/enums.dart';

class AuthRepo {
  final services = DioNetworkApiServices(baseUrl: AppUrls.baseUrl);

  // use methods like this
  Future<MapSD> signUp(MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.signUp,
        method: DioMethod.post,
        body: body,
        useToken: false,
      );
    } catch (e) {
      rethrow;
    }
  }
}
