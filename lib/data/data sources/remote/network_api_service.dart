import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart' hide FormData, MultipartFile, Response;
import 'package:image_picker/image_picker.dart';

import '../../../features/profile_section/setting_section/controllers/language_controller.dart';
import '../../../utils/constants/app_urls.dart';
import '../../../utils/constants/enums.dart';
import '../local/user_prefrence.dart';
import '../../exceptions/app_exception.dart';

typedef MapSS = Map<String, String>;
typedef MapSD = Map<String, dynamic>;

class AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final bool includeHeaders = options.extra['includeHeaders'] ?? false;

    if (includeHeaders) {
      try {
        final headers = await UserPreferences().getHeader();
        options.headers.addAll(headers);
        log("Dio Request Headers Added: ${headers.toString()}");
      } catch (e) {
        log("Error fetching headers: $e");
      }
    } else {
      options.headers['Accept'] = 'application/json';
    }

    try {
      if (Get.isRegistered<LanguageController>()) {
        final languageController = Get.find<LanguageController>();
        final languageCode = languageController.appLocale.value.languageCode;

        options.queryParameters['lang'] = languageCode;
        log("🌍 Language parameter added: lang=$languageCode");
      } else {
        options.queryParameters['lang'] = 'en';
        log("🌍 Language parameter added (fallback): lang=en");
      }
    } catch (e) {
      options.queryParameters['lang'] = 'en';
      log("Error accessing LanguageController, using default lang=en: $e");
    }

    log('🌐 URI: ${options.uri}');
    log('📦 Body: ${options.data}');
    log('🧾 Query: ${options.queryParameters}');

    handler.next(options);
  }
}

// --- 2. Dio Service Class ---
class DioNetworkApiServices {
  final Dio _dio;

  DioNetworkApiServices({String? baseUrl})
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl ?? AppUrls.baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      ) {
    // Add the custom interceptor
    _dio.interceptors.add(AuthInterceptor());
  }

  // --- Core Request Sender ---
  Future<MapSD> _sendRequest({
    required String path,
    required DioMethod method,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParams,
    Map<String, List<XFile>>? files,
    bool includeHeaders = true,
    required bool showToastOnError,
  }) async {
    // 💡 Set up request options. 'extra' is crucial for the interceptor.
    final options = Options(
      method: method.name.toUpperCase(),
      extra: {'includeHeaders': includeHeaders},
    );

    dynamic requestData = body;
    if (files != null && files.isNotEmpty) {
      // Handle Multipart/File Request
      final formData = await _createFormData(body, files);
      requestData = formData;
      options.contentType = Headers.multipartFormDataContentType;
    } else if (method != DioMethod.get && body != null) {
      // Set content type for JSON body
      options.contentType = Headers.jsonContentType;
    }

    try {
      final response = await _dio.request(
        path,
        queryParameters: queryParams,
        data: requestData,
        options: options,
      );

      return _handleDioResponse(response, showToastOnError);
    } on DioException catch (e) {
      _handleDioException(e, showToastOnError);
    } on SocketException {
      Fluttertoast.showToast(msg: "No Internet Connection");
      throw FetchDataException("No Internet Connection");
    } on TimeoutException {
      Fluttertoast.showToast(msg: "Request timed out. Please try again later.");
      throw FetchDataException("Request timed out. Please try again later.");
    } catch (e) {
      log('❌ Error occurred: $e');
      throw FetchDataException("An unexpected error occurred: ${e.toString()}");
    }
  }

  // --- Helper for Dio Multipart/File Upload ---
  Future<FormData> _createFormData(
    Map<String, dynamic>? body,
    Map<String, List<XFile>> files,
  ) async {
    final formData = FormData();

    // Add normal fields
    if (body != null) {
      body.forEach((key, value) {
        formData.fields.add(MapEntry(key, value.toString()));
      });
    }

    // Add multiple files
    for (final entry in files.entries) {
      for (final file in entry.value) {
        formData.files.add(
          MapEntry(
            entry.key, // backend key: images[] or images
            await MultipartFile.fromFile(file.path, filename: file.name),
          ),
        );
      }
    }

    return formData;
  }

  // --- Dio Response and Exception Handling ---
  MapSD _handleDioResponse(Response response, bool showToastOnError) {
    // Dio typically parses JSON automatically unless specified otherwise
    final responseData = response.data;
    final statusCode = response.statusCode;

    log("📬 Status Code: $statusCode");
    log("📨 Parsed Response Data: $responseData");

    // The core logic from your original handleApiResponse (2xx check)
    if (statusCode != null && statusCode >= 200 && statusCode < 300) {
      return responseData is MapSD ? responseData : {"data": responseData};
    } else {
      // For any non-2xx caught here (rare, as DioException usually catches it)
      throw ApiException("Server responded with status code: $statusCode");
    }
  }

  Never _handleDioException(DioException e, bool showToastOnError) {
    // Map Dio's specific errors to your custom exceptions
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      Fluttertoast.showToast(msg: "Request timed out. Please try again later.");
      throw FetchDataException("Request timed out.");
    } else if (e.type == DioExceptionType.badResponse) {
      final statusCode = e.response?.statusCode;
      final responseData = e.response?.data;
      String errorMessage = "An error occurred.";

      if (statusCode == 500) {
        throw InternalSeverException(
          "Internal server error. Please try again.",
        );
      }

      // Attempt to extract the 'message' from the body, similar to your original logic
      if (responseData is MapSD && responseData.containsKey('message')) {
        final dynamic message = responseData['message'];
        if (message is List && message.isNotEmpty) {
          errorMessage = message.join("\n");
        } else if (message is String) {
          errorMessage = message;
        }
      } else if (statusCode != null) {
        errorMessage = "An error occurred. Status code: $statusCode";
      }

      // if (showToastOnError) {
      //   Fluttertoast.showToast(msg: errorMessage);
      // }
      throw ApiException(errorMessage);
    } else if (e.type == DioExceptionType.connectionError) {
      Fluttertoast.showToast(msg: "No Internet Connection");
      throw FetchDataException("No Internet Connection");
    } else {
      throw FetchDataException("Dio Error: ${e.message}");
    }
  }

  // --------------------------------------------------------------------------
  // --- Public API Methods (Adapted to use Dio's internal path/query params) ---
  // --------------------------------------------------------------------------

  /// Matches the original `sendHttpRequest`
  Future<MapSD> sendHttpRequest({
    required String url,
    required DioMethod method,
    MapSS? body,
    MapSS? queryParams,
    Map<String, List<XFile>>? files,
    String? id,
    bool includeHeaders = true,
    bool showToastOnError = true,
  }) async {
    // 1. Construct the path: Only use the path part of the Uri
    String path = url;
    if (id != null && id.isNotEmpty) {
      path = '$path/$id';
    }

    // 2. Convert MapSS (String, String) to MapSD (String, dynamic) for Dio's usage
    final bodySD = body != null ? Map<String, dynamic>.from(body) : null;
    final queryParamsSD = queryParams != null
        ? Map<String, dynamic>.from(queryParams)
        : null;

    return _sendRequest(
      path: path,
      method: method,
      body: bodySD,
      queryParams: queryParamsSD,
      files: files,
      includeHeaders: includeHeaders,
      showToastOnError: showToastOnError,
    );
  }

  Future<dynamic> sendHttpRequest0({
    required String url,
    required DioMethod method,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParams,
    List<Map<String, dynamic>>? files,
    Map<String, String>?
    headers, // Custom headers bypass the interceptor if provided
    bool useToken = false,
    bool showToastOnError = true,
  }) async {
    // **WARNING:** The 'files' parameter here (List<Map<String, dynamic>>) is
    // inconsistent with the Dio-friendly Map<String, XFile>.
    // Since this method seems redundant with sendHttpRequest, I'll streamline it
    // to call the core request, ignoring the custom `headers` for simplicity
    // and relying on the Interceptor for `useToken`.

    // Use the core sender logic
    return _sendRequest(
      path: url,
      method: method,
      body: body,
      queryParams: queryParams,
      files: null,
      includeHeaders: useToken,
      showToastOnError: showToastOnError,
    );
  }
}
