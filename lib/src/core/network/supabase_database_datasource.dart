import 'package:dio/dio.dart';
import '../constants/secrets.dart';
import '../errors/exceptions.dart';

/// Supabase REST API data source (PostgREST)
///
/// Replaces Cloud Firestore for all CRUD operations.
class SupabaseDatabaseDataSource {
  final Dio _dio;
  final String _supabaseUrl;
  final String _anonKey;

  SupabaseDatabaseDataSource({
    required Dio dio,
    String? supabaseUrl,
    String? anonKey,
  })  : _dio = dio,
        _supabaseUrl = supabaseUrl ?? Secrets.supabaseUrl,
        _anonKey = anonKey ?? Secrets.supabaseAnonKey;

  Options get _headers => Options(headers: {
        'apikey': _anonKey,
        'Authorization': 'Bearer $_anonKey',
        'Content-Type': 'application/json',
        'Prefer': 'return=representation',
      });

  /// GET records from a table
  Future<List<Map<String, dynamic>>> fetch(
    String table, {
    List<String> columns = const ['*'],
    Map<String, String>? filters,
    String? orderBy,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'select': columns.join(','),
        if (filters != null) ...filters,
        if (orderBy != null) 'order': orderBy,
        'limit': limit,
        'offset': offset,
      };

      final response = await _dio.get(
        '$_supabaseUrl/rest/v1/$table',
        queryParameters: queryParams,
        options: _headers,
      );

      return (response.data as List<dynamic>).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to fetch data',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Fetch a single record by ID
  Future<Map<String, dynamic>?> fetchOne(
    String table,
    String id, {
    List<String> columns = const ['*'],
  }) async {
    try {
      final response = await _dio.get(
        '$_supabaseUrl/rest/v1/$table',
        queryParameters: {
          'select': columns.join(','),
          'id': 'eq.$id',
          'limit': 1,
        },
        options: _headers,
      );

      final list = response.data as List<dynamic>;
      if (list.isEmpty) return null;
      return list.first as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to fetch record',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Insert a record
  Future<Map<String, dynamic>> insert(
    String table,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.post(
        '$_supabaseUrl/rest/v1/$table',
        data: data,
        options: Options(
          headers: {
            'apikey': _anonKey,
            'Authorization': 'Bearer $_anonKey',
            'Content-Type': 'application/json',
            'Prefer': 'return=representation',
          },
        ),
      );

      final list = response.data as List<dynamic>;
      return list.first as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to insert record',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Update a record
  Future<Map<String, dynamic>> update(
    String table,
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.patch(
        '$_supabaseUrl/rest/v1/$table',
        queryParameters: {'id': 'eq.$id'},
        data: data,
        options: Options(
          headers: {
            'apikey': _anonKey,
            'Authorization': 'Bearer $_anonKey',
            'Content-Type': 'application/json',
            'Prefer': 'return=representation',
          },
        ),
      );

      final list = response.data as List<dynamic>;
      if (list.isEmpty) {
        throw const NotFoundException(message: 'Record not found');
      }
      return list.first as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to update record',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Delete a record
  Future<void> delete(String table, String id) async {
    try {
      await _dio.delete(
        '$_supabaseUrl/rest/v1/$table',
        queryParameters: {'id': 'eq.$id'},
        options: Options(
          headers: {
            'apikey': _anonKey,
            'Authorization': 'Bearer $_anonKey',
          },
        ),
      );
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to delete record',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Count records matching filters
  Future<int> count(
    String table, {
    Map<String, String>? filters,
  }) async {
    try {
      final response = await _dio.get(
        '$_supabaseUrl/rest/v1/$table',
        queryParameters: {
          'select': 'count',
          if (filters != null) ...filters,
        },
        options: Options(
          headers: {
            'apikey': _anonKey,
            'Authorization': 'Bearer $_anonKey',
            'Prefer': 'count=exact',
          },
        ),
      );

      final countHeader = response.headers.value('content-range');
      if (countHeader != null) {
        final parts = countHeader.split('/');
        return int.tryParse(parts.last) ?? 0;
      }
      return 0;
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to count records',
        statusCode: e.response?.statusCode,
      );
    }
  }
}