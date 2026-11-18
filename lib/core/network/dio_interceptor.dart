import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class DioInterceptor extends Interceptor{
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
  if(kDebugMode){
    debugPrint("➡️ Request");
    debugPrint("Methods:${options.method}");
    debugPrint("Url:${options.uri}");
    debugPrint("Header:${options.method}");
    debugPrint("Data:${options.data}");
  }
  handler.next(options);
  }
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if(kDebugMode){
      debugPrint("✅ Response");
      debugPrint("Status Code:${response.statusCode}");
      debugPrint("Response:${response.data}");
    }
    handler.next(response);
    }
    @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if(kDebugMode){
      debugPrint("❌ Error");
      debugPrint(err.message);
      debugPrint(err.response?.data.toString(),);
    }
    handler.next(err);
  }
  }
