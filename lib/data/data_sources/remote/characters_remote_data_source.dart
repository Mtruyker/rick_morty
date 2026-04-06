import 'package:dio/dio.dart';

import '../../../core/errors/app_exception.dart';
import '../../models/character_model.dart';
import '../../models/remote_characters_page.dart';

class CharactersRemoteDataSource {
  const CharactersRemoteDataSource(this._dio);

  final Dio _dio;

  Future<RemoteCharactersPage> fetchCharactersPage({required int page}) async {
    try {
      final response = await _dio.get<dynamic>(
        '/character',
        queryParameters: <String, dynamic>{'page': page},
      );

      final data = Map<String, dynamic>.from(response.data as Map);
      final info = Map<String, dynamic>.from(data['info'] as Map);
      final results = (data['results'] as List<dynamic>? ?? const <dynamic>[])
          .map(
            (dynamic item) =>
                CharacterModel.fromApi(Map<String, dynamic>.from(item as Map)),
          )
          .toList();

      return RemoteCharactersPage(
        characters: results,
        hasMore: info['next'] != null,
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        return const RemoteCharactersPage(
          characters: <CharacterModel>[],
          hasMore: false,
        );
      }

      throw AppException(_mapDioError(error));
    } catch (_) {
      throw const AppException('Failed to load characters.');
    }
  }

  String _mapDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Request timed out. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Showing cached data if available.';
      case DioExceptionType.badResponse:
        return 'Server returned an unexpected response.';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return 'Failed to load characters.';
    }
  }
}
