import 'package:dio/dio.dart';
import 'package:food_rush_tasj/core/network/base_api_service.dart';
import 'package:food_rush_tasj/core/network/dio_client.dart';
import 'package:food_rush_tasj/core/network/error/api_exception.dart';
import 'package:food_rush_tasj/core/network/network_info.dart';
 class NetworkApiService implements BaseApiService{
   late final Dio _dio;
   NetworkApiService(){
     _dio=DioClient().dio;
   }
  @override
  Future<dynamic> get(String endPoint, Map<String, dynamic>? queryParameters) async {
    if(!NetworkInfo.isConnected){
throw Exception("No Internet Connection");
    }
    try{
      final response= await _dio.get(endPoint,queryParameters: queryParameters);
      return response.data;
    }
    on DioException catch(e){
      throw Exception(ApiException.getMessage(e),);
    }
  }
}