import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';

class ApiService {
  static const String baseUrl = kIsWeb ? 'http://localhost:8080' : 'http://10.0.2.2:8080';

  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    contentType: 'application/json',
  ));

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ApiService() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        if (e.response?.statusCode == 401) {
          _storage.delete(key: 'token');
        }
        return handler.next(e);
      },
    ));
  }

  String getErrorMessage(dynamic error) {
    if (error is DioException) {
      if (error.response?.data != null && error.response?.data is Map) {
        return error.response?.data['message'] ?? 'An error occurred';
      }
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return 'Connection timeout. Is the server running?';
        case DioExceptionType.sendTimeout:
          return 'Upload timeout. Check your connection.';
        case DioExceptionType.receiveTimeout:
          return 'Server took too long to respond.';
        case DioExceptionType.badResponse:
          return 'Server error: ${error.response?.statusCode}';
        case DioExceptionType.cancel:
          return 'Request cancelled';
        default:
          return 'Network error. Please check your connection.';
      }
    }
    return error.toString();
  }

  Dio get dio => _dio;

  // Generic methods for common tasks
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    return await _dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    return await _dio.post(path, data: data, queryParameters: queryParameters);
  }

  Future<Response> put(String path, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    return await _dio.put(path, data: data, queryParameters: queryParameters);
  }

  Future<Response> delete(String path) async {
    return await _dio.delete(path);
  }


  Future<Response> postMultipart(
    String path,
    Map<String, dynamic> data, {
    XFile? imageFile,
    String imageParamName = 'imageFile',
  }) async {
    FormData formData = FormData.fromMap(data);
    if (imageFile != null) {
      formData.files.add(MapEntry(
        imageParamName,
        await _xFileToMultipartFile(imageFile),
      ));
    }
    return await _dio.post(
      path,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
  }


  Future<Response> putMultipart(
    String path,
    Map<String, dynamic> data, {
    XFile? imageFile,
    String imageParamName = 'imageFile',
  }) async {
    FormData formData = FormData.fromMap(data);
    if (imageFile != null) {
      formData.files.add(MapEntry(
        imageParamName,
        await _xFileToMultipartFile(imageFile),
      ));
    }
    return await _dio.put(
      path,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
  }


  Future<MultipartFile> _xFileToMultipartFile(XFile file) async {
    final String filename = file.name;
    if (kIsWeb) {
      // On web, XFile.path is a blob URL — we must read bytes
      final bytes = await file.readAsBytes();
      return MultipartFile.fromBytes(bytes, filename: filename);
    } else {
      // On mobile/desktop, the file path is a real path
      return await MultipartFile.fromFile(file.path, filename: filename);
    }
  }
}
