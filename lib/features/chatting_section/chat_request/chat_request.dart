import '../../../data/data sources/local/user_prefrence.dart';
import '../../../data/data sources/remote/network_api_service.dart';
import '../../../utils/constants/app_urls.dart';
import '../../../utils/constants/enums.dart';
import '../Model/chatMessagesModel.dart';

class ChatRequestRepo {
  final services = DioNetworkApiServices();

  /// ✅ Fetch chat list (pending / active)
  Future<MapSD> getChatRequest(String status) async {
    final userId = await UserPreferences().getUserId();
    if (userId == null) {
      throw Exception('User ID not found');
    }

    return await services.sendHttpRequest(
      url: AppUrls.sendChatRequest.replaceFirst(':', userId),
      method: DioMethod.get,
      queryParams: {'status': status.toLowerCase()},
    );
  }

  /// ✅ Fetch chat messages
  Future<ChatMessagesModel> getChatMessages(String chatId) async {
   
    final response = await services.sendHttpRequest(
      url: AppUrls.chatMessages.replaceFirst('id', chatId),
      method: DioMethod.get,
    );

    return ChatMessagesModel.fromJson(response);
  }
}
