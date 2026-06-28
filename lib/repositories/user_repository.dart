import 'package:dio/dio.dart';
import 'package:test_case/core/errors/app_exception.dart';
import 'package:test_case/core/network/dio_client.dart';
import 'package:test_case/models/user.dart';

class UserRepository {
  final Dio _dio;

  UserRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<List<User>> getUsers() async {
    try {
      final response = await _dio.get('/users');

      final data = response.data;
      if (data is! List) {
        throw const AppException(message: 'Format response tidak valid');
      }
      return data
          .map((e) => User.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  AppException _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const AppException(
          message: 'Tidak ada koneksi internet',
          isNetworkError: true,
        );
      case DioExceptionType.badResponse:
        return AppException(
          message: 'Server error (${e.response?.statusCode ?? 'Unknown'})',
        );
      case DioExceptionType.cancel:
        return const AppException(message: 'Request Dibatalkan');
      case DioExceptionType.badCertificate:
        return AppException(message: 'Sertifikat server tidak valid');
      case DioExceptionType.unknown:
        return AppException(message: e.message ?? 'Terjadi Kesalahan');
    }
  }
}
