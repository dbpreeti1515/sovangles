import 'package:sovangels/data/data%20sources/remote/network_api_service.dart';
import 'package:sovangels/utils/constants/app_urls.dart';
import 'package:sovangels/utils/constants/enums.dart';

class AuthRepo {
  final services = DioNetworkApiServices();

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

  Future<MapSD> verifyOtp(MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.verifyOtp,
        method: DioMethod.post,
        body: body,
        useToken: false,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<MapSD> login(MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.login,
        method: DioMethod.post,
        body: body,
        useToken: false,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<MapSD> resendOtp(MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.resendOtp,
        method: DioMethod.post,
        body: body,
        useToken: false,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<MapSD> forgotPassword(MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.forgotPassword,
        method: DioMethod.post,
        body: body,
        useToken: false,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<MapSD> verifyNewNumber(MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.verifyNewPhoneNumber,
        method: DioMethod.post,
        body: body,
        useToken: false,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<MapSD> verifyForgotPasswordOtp(MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.verifyForgotPasswordOtp,
        method: DioMethod.post,
        body: body,
        useToken: false,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<MapSD> createPassword(MapSD body) async {
    try {
      return await services.sendHttpRequest0(
        url: AppUrls.createPassword,
        method: DioMethod.post,
        body: body,
        useToken: false,
      );
    } catch (e) {
      rethrow;
    }
  }
}
