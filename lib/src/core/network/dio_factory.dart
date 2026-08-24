import 'dart:async';

import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_performance_dio/firebase_performance_dio.dart';
import 'package:general/src/core/index.dart';
import 'package:platform_device_id_plus/platform_device_id.dart';

class DioFactory {
  static final DioFactory _instance = DioFactory._internal();

  factory DioFactory() => _instance;

  late Dio dio;
  CancelToken cancelToken = CancelToken();

  DioFactory._internal() {
    BaseOptions options = BaseOptions(
      baseUrl: EndPoints.baseURL,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=utf-8',
        'X-localization': HiveManager().getData<String>(
                KeysManager.USER_BOX, KeysManager.LANG_CODE_KEY) ??
            "en",
        'tz': DateTime.now().timeZoneName.toString(),
        'long': ConstantsManager.long.value,
        'lat': ConstantsManager.lat.value,
        'iso': ConstantsManager.iso.value,
      },
      responseType: ResponseType.json,
    );

    dio = Dio(options);

    dio.interceptors.add(
      RetryInterceptor(dio: dio, logPrint: print, retries: 1),
    );
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          responseBody: true,
          requestHeader: true,
          request: false,
          requestBody: true,
        ),
      );
    }

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final deviceId = await getDeviceId();
          options.headers["X-Device-Token"] = deviceId;
          _addAuthorizationHeader(options);
          return handler.next(options);
        },
        onResponse: (response, handler) async {
          final deviceId = await getDeviceId();
          options.headers["X-Device-Token"] = deviceId;
          handler.next(response);
        },
        onError: (DioError dioError, handler) async {
          if (dioError.response?.statusCode == 401) {
            if (navigatorObserver.currentRoute != Routes.intro) {
              Methods.disconnectPusher();
              HiveManager.instance.deleteData(
                KeysManager.USER_BOX,
                KeysManager.TOKEN_KEY,
              );
              final google = GoogleSignIn();
              await google.signOut();
              google.disconnect();
              const MyDataModel().clearInstance();
              await FirebaseAuth.instance.signOut();
              await di.reset();
              await DependencyInjectionService.init();
              navKey.currentContext?.pushNamedAndRemoveUntil(Routes.intro);
            }
          }
          return handler.next(dioError);
        },
      ),
    );
    // Firebase Performance
    final performanceInterceptor = DioFirebasePerformanceInterceptor();
    dio.interceptors.add(performanceInterceptor);
  }

  /// Adds Authorization headers to the request if token is present
  void _addAuthorizationHeader(RequestOptions options) {
    final token = Methods.getUserToken();
    Methods.printLog("TOKEN -----> $token");
    if (token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
  }

  void updateLanguageHeader(String languageCode) {
    dio.options.headers["X-localization"] = languageCode == "ar" ? "ar" : "en";
  }

  Future<String?> getDeviceId() async {
    try {
      return await PlatformDeviceId.getDeviceId;
    } on PlatformException {
      return 'failed_to_get_deviceId';
    }
  }

  /// Common get request handler
  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    Map<String, dynamic>? headers,
    bool useCache = false,
    bool forceRefresh = false,
    ProgressCallback? onSendProgress,
  }) async {
    return _handleRequest(
      path,
      options: options,
      headers: headers,
      queryParameters: queryParameters,
      method: 'GET',
      useCache: useCache,
      forceRefresh: forceRefresh,
      onSendProgress: onSendProgress,
    );
  }

  /// Common post request handler
  Future<Response<dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    Map<String, dynamic>? headers,
    ProgressCallback? onSendProgress,
  }) async {
    return _handleRequest(
      path,
      options: options,
      headers: headers,
      queryParameters: queryParameters,
      data: data,
      method: 'POST',
      onSendProgress: onSendProgress,
    );
  }

  /// Common put request handler
  Future<Response<dynamic>> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    Map<String, dynamic>? headers,
    ProgressCallback? onSendProgress,
  }) async {
    return _handleRequest(
      path,
      options: options,
      headers: headers,
      queryParameters: queryParameters,
      data: data,
      method: 'PUT',
      onSendProgress: onSendProgress,
    );
  }

  /// Common delete request handler
  Future<Response<dynamic>> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    Map<String, dynamic>? headers,
    ProgressCallback? onSendProgress,
  }) async {
    return _handleRequest(
      path,
      options: options,
      headers: headers,
      queryParameters: queryParameters,
      data: data,
      method: 'DELETE',
      onSendProgress: onSendProgress,
    );
  }

  Future<Response<dynamic>> _handleRequest(
    String path, {
    required String method,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    Map<String, dynamic>? headers,
    bool useCache = false,
    bool forceRefresh = false,
    ProgressCallback? onSendProgress,
  }) async {
    if (isAuthenticated == true ||
        path == EndPoints.login ||
        path == EndPoints.checkPhone ||
        path == EndPoints.register ||
        path == EndPoints.sendCode ||
        path == EndPoints.verifyCode ||
        path == EndPoints.forgotPassword ||
        path == EndPoints.countries ||
        path == EndPoints.privacyPolicy ||
        path == EndPoints.configApp ||
        path == EndPoints.colors ||
        path == EndPoints.addInfo) {
      Options requestOptions = options ?? Options(method: method);
      requestOptions.headers = requestOptions.headers ?? {};

      if (headers != null) {
        requestOptions.headers?.addAll(headers);
      }

      Response<dynamic> response = await dio.request(
        path,
        data: data,
        queryParameters: queryParameters,
        options: requestOptions,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );

      return response;
    } else {
      return Response<String>(
        data: null,
        requestOptions: RequestOptions(path: path),
        statusCode: 401,
        statusMessage: 'Unauthorized or Not Authenticated',
      );
    }
  }

  void refreshHeaders() {
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=utf-8',
      'X-localization': HiveManager().getData<String>(
            KeysManager.USER_BOX,
            KeysManager.LANG_CODE_KEY,
          ) ??
          "en",
      'tz': DateTime.now().timeZoneName.toString(),
      'long': ConstantsManager.long.value,
      'lat': ConstantsManager.lat.value,
      'iso': ConstantsManager.iso.value,
    };

    dio.options.headers.addAll(headers);

    Methods.printLog(
      "[DioFactory] 🔁 Headers refreshed with new location:\n"
      "lat: ${ConstantsManager.lat.value}, "
      "long: ${ConstantsManager.long.value}, "
      "iso: ${ConstantsManager.iso.value}, "
      "tz: ${DateTime.now().timeZoneName}",
    );
  }
}
