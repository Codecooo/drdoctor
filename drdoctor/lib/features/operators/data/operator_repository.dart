import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/network/network_providers.dart';
import '../../../shared/models/operator_summary.dart';
import '../../../shared/models/paginated_response.dart';

class OperatorRepository {
  OperatorRepository(this._dio);

  final Dio _dio;

  Future<PaginatedResponse<OperatorSummary>> fetchOperators({
    int page = 1,
    int pageSize = 40,
    String? operatorClass,
    int? rarity,
  }) async {
    try {
      final queryParams = <String, dynamic>{'page': page, 'pageSize': pageSize};
      if (operatorClass != null && operatorClass.trim().isNotEmpty) {
        // Backend wire parameter is `profession`; client terminology is Class.
        queryParams['profession'] = operatorClass.trim();
      }
      if (rarity != null) {
        queryParams['rarity'] = rarity;
      }

      final response = await _dio.get<Map<String, dynamic>>(
        '/api/operators',
        queryParameters: queryParams,
      );
      return PaginatedResponse.fromJson(
        response.data!,
        OperatorSummary.fromJson,
      );
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }
}

final operatorRepositoryProvider = Provider<OperatorRepository>((ref) {
  return OperatorRepository(ref.watch(dioProvider));
});
