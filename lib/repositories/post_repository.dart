import 'package:dio/dio.dart';
import 'package:test_case/core/errors/app_exception.dart';
import 'package:test_case/core/network/dio_client.dart';
import 'package:test_case/models/post.dart';

class PostRepository {
  final Dio _dio;

  PostRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<List<Post>> getPostByUser(int userId) async {
    try {
      await Future.delayed(const
      Duration(milliseconds: 500));

      final response = await _dio.get(
        '/posts',
        queryParameters: {'userId': userId},
      );

      final data = response.data;

      if (data is List) {
        return data
            .map((e) => Post.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }

      throw const AppException(message: 'Format response tidak valid');
    } on DioException catch (e) {
      throw _handleError(e);
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  // Create
  Future<Post> createPost(Post post) async {
    try {
      final response = await _dio.post('/posts', data: post.toJson());

      final data = response.data;

      if (data is Map<String, dynamic>) {
        return Post.fromJson(data);
      }

      throw const AppException(message: 'Format response tidak valid');
    } on DioException catch (e) {
      throw _handleError(e);
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  // Update
  Future<Post> updatePost(Post post) async {
    try {
      if (post.id == null) {
        throw const AppException(message: 'ID post tidak ditemukan');
      }

      final response = await _dio.put('/posts/${post.id}', data: post.toJson());

      final data = response.data;

      if (data is Map<String, dynamic>) {
        return Post.fromJson(data);
      }

      throw const AppException(message: 'Format response tidak valid');
    } on DioException catch (e) {
      throw _handleError(e);
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  // Delete
  Future<void> deletePost(int postId) async {
    try {
      await _dio.delete('/posts/$postId');
    } on DioException catch (e) {
      throw _handleError(e);
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  // Handle error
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
        return const AppException(message: 'Request dibatalkan');

      case DioExceptionType.badCertificate:
        return const AppException(message: 'Sertifikat server tidak valid');

      case DioExceptionType.unknown:
        return AppException(message: e.message ?? 'Terjadi kesalahan');
    }
  }
}
