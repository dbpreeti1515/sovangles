

import 'package:flutter/material.dart';

import '../../../data/data sources/local/user_prefrence.dart';
import '../../../data/data sources/remote/network_api_service.dart';
import '../../../utils/constants/app_urls.dart';
import '../../../utils/constants/enums.dart';

class ChatRequestRepo {
  final services = DioNetworkApiServices();

    Future<MapSD> getSendChatRequest(String status) async {
      final userId =  await UserPreferences().getUserId();
      if (userId == null) {
        throw Exception('User ID not found');
      }
    try {
      final response = await services.sendHttpRequest(
        url: AppUrls.sendChatRequest.replaceFirst(':', userId),
        method: DioMethod.get,
        queryParams: {
          'status': status.toLowerCase(),
        },
      );
      debugPrint('response in getSendChatRequest: $response');
      return response;
    } catch (e) {
      debugPrint('Error in getSendChatRequest: $e');
      //rethrow;
      return {'status': false, 'message': 'Error in getSendChatRequest: $e'};
    }
  }

  Future<MapSD> getChatMessages({
    required String chatId,
  }) async {
    try {
      final response = await services.sendHttpRequest(
        url: AppUrls.chatMessage.replaceFirst('id', chatId),
        method: DioMethod.get,
        includeHeaders: true, // ✅ THIS injects Authorization
        showToastOnError: true,
      );

      return response;
    } catch (e) {
      debugPrint('Error in getChatMessages: $e');
      rethrow;
    }
  }
}