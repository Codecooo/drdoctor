import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/network/network_providers.dart';
import '../../../shared/models/paginated_response.dart';
import 'strategy_models.dart';

class StrategyRepository {
  StrategyRepository(this._dio);

  final Dio _dio;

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
}

final strategyRepositoryProvider = Provider<StrategyRepository>((ref) {
  return StrategyRepository(ref.watch(dioProvider));
});
