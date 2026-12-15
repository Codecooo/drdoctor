import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/network/network_providers.dart';
import '../../../shared/models/paginated_response.dart';
import 'stage_models.dart';

class StageRepository {
  StageRepository(this._dio);

  final Dio _dio;

  Future<PaginatedResponse<StageListItemDto>> fetchStages({
    int page = 1,
    int pageSize = 20,
    String? category,
  }) async {
    try {
      final queryParams = <String, dynamic>{'page': page, 'pageSize': pageSize};
      if (category != null && category.trim().isNotEmpty) {
        queryParams['category'] = category.trim();
      }
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/stages',
        queryParameters: queryParams,
      );
      return PaginatedResponse.fromJson(
        response.data!,
        StageListItemDto.fromJson,
      );
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<StageListItemDto> fetchStageById(String stageId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/stages/$stageId',
      );
      return StageListItemDto.fromJson(response.data!);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }
}

final stageRepositoryProvider = Provider<StageRepository>((ref) {
  return StageRepository(ref.watch(dioProvider));
});
