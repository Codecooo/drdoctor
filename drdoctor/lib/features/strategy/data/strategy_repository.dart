import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/network/network_providers.dart';
import '../../../shared/models/paginated_response.dart';
import 'strategy_models.dart';

class StrategyRepository {
  StrategyRepository(this._dio);

  final Dio _dio;

  static const Map<String, dynamic> emptyV1Content = {
    'version': 1,
    'placements': <dynamic>[],
    'notes': '',
  };

  Future<PaginatedResponse<PlanListItemDto>> fetchPublicPlans({
    int page = 1,
    int pageSize = 20,
    String? stageId,
    List<String> tagSlugs = const [],
    String sort = 'newest',
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'pageSize': pageSize,
        'sort': sort,
      };
      if (stageId != null && stageId.trim().isNotEmpty) {
        queryParams['stageId'] = stageId.trim();
      }
      if (tagSlugs.isNotEmpty) {
        queryParams['tag'] = ListParam<String>(tagSlugs, ListFormat.multi);
      }

      final response = await _dio.get<Map<String, dynamic>>(
        '/api/plans/public',
        queryParameters: queryParams,
      );
      return PaginatedResponse.fromJson(
        response.data!,
        PlanListItemDto.fromJson,
      );
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<PlanDetailDto> fetchPlanDetail(String planId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/plans/$planId',
      );
      return PlanDetailDto.fromJson(response.data!);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<PlanDetailDto> createPlan({
    required String stageId,
    required String title,
    String? description,
    required String videoUrl,
    List<String> tagIds = const [],
    List<String> operatorIds = const [],
  }) async {
    try {
      final content = operatorIds.isEmpty
          ? emptyV1Content
          : {
              'version': 1,
              'placements': [
                for (var i = 0; i < operatorIds.length; i++)
                  {
                    'id': 'op_${i + 1}',
                    'operatorId': operatorIds[i],
                    'position': {'x': 0, 'y': 0},
                    'direction': 'Up',
                    'deploymentOrder': i + 1,
                  },
              ],
              'notes': '',
            };

      final response = await _dio.post<Map<String, dynamic>>(
        '/api/plans',
        data: {
          'stageId': stageId,
          'title': title.trim(),
          'description': (description != null && description.trim().isNotEmpty)
              ? description.trim()
              : null,
          'videoUrl': videoUrl.trim(),
          'content': content,
          'tagIds': tagIds,
        },
      );
      return PlanDetailDto.fromJson(response.data!);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<String> uploadThumbnail({
    required String planId,
    required List<int> bytes,
    required String filename,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: filename),
      });
      final response = await _dio.put<Map<String, dynamic>>(
        '/api/plans/$planId/thumbnail',
        data: formData,
      );
      return response.data!['thumbnailUrl'] as String;
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<PlanDetailDto> publishPlan(String planId) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        '/api/plans/$planId/publish',
      );
      return PlanDetailDto.fromJson(response.data!);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<PaginatedResponse<PlanListItemDto>> fetchMyPlans({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/plans/mine',
        queryParameters: {'page': page, 'pageSize': pageSize},
      );
      return PaginatedResponse.fromJson(
        response.data!,
        PlanListItemDto.fromJson,
      );
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<PlanDetailDto> updatePlan({
    required String planId,
    required String title,
    String? description,
    String? videoUrl,
    List<String> tagIds = const [],
  }) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        '/api/plans/$planId',
        data: {
          'title': title.trim(),
          'description': (description != null && description.trim().isNotEmpty)
              ? description.trim()
              : null,
          'videoUrl': (videoUrl != null && videoUrl.trim().isNotEmpty)
              ? videoUrl.trim()
              : null,
          'content': emptyV1Content,
          'tagIds': tagIds,
        },
      );
      return PlanDetailDto.fromJson(response.data!);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<PlanDetailDto> unpublishPlan(String planId) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        '/api/plans/$planId/unpublish',
      );
      return PlanDetailDto.fromJson(response.data!);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<void> deletePlan(String planId) async {
    try {
      await _dio.delete<void>('/api/plans/$planId');
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<PlanDetailDto> forkPlan(String planId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/plans/$planId/fork',
      );
      return PlanDetailDto.fromJson(response.data!);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  /// Fetches the caller's starred plans via `GET /api/plans/{planId}/star`.
  /// Supports both raw JSON list (current StarEndpoints.cs) and
  /// `PlanListResponseDto` (declared in v1.json).
  Future<PaginatedResponse<PlanListItemDto>> fetchStarredPlans({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      const dummyPlanGuid = '00000000-0000-0000-0000-000000000000';
      final response = await _dio.get<dynamic>(
        '/api/plans/$dummyPlanGuid/star',
        queryParameters: {'page': page, 'pageSize': pageSize},
      );
      final data = response.data;
      if (data is List<dynamic>) {
        final items = data
            .map((e) => PlanListItemDto.fromJson(e as Map<String, dynamic>))
            .toList();
        return PaginatedResponse<PlanListItemDto>(
          items: items,
          page: page,
          pageSize: pageSize,
          totalCount: items.length,
          totalPages: items.length < pageSize ? page : page + 1,
        );
      }
      if (data is Map<String, dynamic>) {
        return PaginatedResponse.fromJson(data, PlanListItemDto.fromJson);
      }
      return PaginatedResponse<PlanListItemDto>(
        items: const [],
        page: page,
        pageSize: pageSize,
        totalCount: 0,
        totalPages: 0,
      );
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }
}

final strategyRepositoryProvider = Provider<StrategyRepository>((ref) {
  return StrategyRepository(ref.watch(dioProvider));
});
