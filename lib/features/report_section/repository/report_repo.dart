import 'package:image_picker/image_picker.dart';
import 'package:sovangels/data/data%20sources/remote/network_api_service.dart';
import 'package:sovangels/utils/constants/app_urls.dart';
import 'package:sovangels/utils/constants/enums.dart';

class ReportRepo {
  final DioNetworkApiServices services = DioNetworkApiServices();

  Future<MapSD> addReport(MapSS body, Map<String, List<XFile>>? files) async {
    return await services.sendHttpRequest(
      url: AppUrls.addIncidentReport,
      method: DioMethod.post,
      body: body,
      files: files,
      includeHeaders: true,
    );
  }
}
