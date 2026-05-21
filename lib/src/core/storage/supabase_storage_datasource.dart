import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/secrets.dart';
import '../errors/exceptions.dart';

/// Supabase Storage data source for image uploads
class SupabaseStorageDataSource {
  final Dio _dio;
  final String _supabaseUrl;
  final String _bucket;
  final String _anonKey;

  SupabaseStorageDataSource({
    required Dio dio,
    String? supabaseUrl,
    String? bucket,
    String? anonKey,
  })  : _dio = dio,
        _supabaseUrl = supabaseUrl ?? Secrets.supabaseUrl,
        _bucket = bucket ?? 'products',
        _anonKey = anonKey ?? Secrets.supabaseAnonKey;

  /// Upload a single image file to Supabase Storage
  Future<String> uploadImage(
    XFile image, {
    required String productId,
    int index = 0,
  }) async {
    try {
      final fileBytes = await image.readAsBytes();
      final fileName =
          'products/$productId/image_${index}_${DateTime.now().millisecondsSinceEpoch}.${_getExtension(image.path)}';

      final response = await _dio.post(
        '$_supabaseUrl/storage/v1/object/$_bucket/$fileName',
        data: Stream.fromIterable([fileBytes]),
        options: Options(
          headers: {
            'Content-Type': image.mimeType ?? 'image/jpeg',
            'Authorization': 'Bearer $_anonKey',
            'x-upsert': 'true',
          },
        ),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw const StorageException(message: 'Failed to upload image to Supabase');
      }

      return _getPublicUrl(fileName);
    } on DioException catch (e) {
      throw StorageException(
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to upload image',
      );
    }
  }

  /// Upload multiple images and return their public URLs
  Future<List<String>> uploadMultipleImages(
    List<XFile> images, {
    required String productId,
  }) async {
    final urls = <String>[];
    for (int i = 0; i < images.length; i++) {
      final url = await uploadImage(images[i], productId: productId, index: i);
      urls.add(url);
    }
    return urls;
  }

  /// Delete an image from Supabase Storage
  Future<void> deleteImage(String fileName) async {
    try {
      await _dio.delete(
        '$_supabaseUrl/storage/v1/object/$_bucket/$fileName',
        options: Options(headers: {'Authorization': 'Bearer $_anonKey'}),
      );
    } on DioException catch (e) {
      throw StorageException(message: e.message ?? 'Failed to delete image');
    }
  }

  /// Get the public URL for an uploaded file
  String _getPublicUrl(String fileName) {
    return '$_supabaseUrl/storage/v1/object/public/$_bucket/$fileName';
  }

  /// Convert a full URL back to a file name for deletion
  String? getFileNameFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final segments = uri.pathSegments;
      final bucketIndex = segments.indexOf(_bucket);
      if (bucketIndex >= 0 && bucketIndex < segments.length - 1) {
        return segments.sublist(bucketIndex + 1).join('/');
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  String _getExtension(String path) {
    final ext = path.split('.').last;
    return ext.isEmpty ? 'jpg' : ext;
  }
}

class StorageException extends AppException {
  const StorageException({required super.message, super.statusCode, super.code});
}