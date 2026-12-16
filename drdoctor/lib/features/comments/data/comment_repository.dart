import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/network/network_providers.dart';
import '../../../shared/models/paginated_response.dart';
import 'comment_models.dart';

class CommentRepository {
  CommentRepository(this._dio);

  final Dio _dio;

  Future<PlanStarStatusDto> starPlan(String planId) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        '/api/plans/$planId/star',
      );
      return PlanStarStatusDto.fromJson(response.data!);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<PlanStarStatusDto> unstarPlan(String planId) async {
    try {
      final response = await _dio.delete<Map<String, dynamic>>(
        '/api/plans/$planId/star',
      );
      return PlanStarStatusDto.fromJson(response.data!);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<PaginatedResponse<PlanCommentDto>> fetchComments({
    required String planId,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/plans/$planId/comments',
        queryParameters: {'page': page, 'pageSize': pageSize},
      );
      return PaginatedResponse.fromJson(
        response.data!,
        PlanCommentDto.fromJson,
      );
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<PlanCommentDto> createComment({
    required String planId,
    required String content,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/plans/$planId/comments',
        data: {'content': content.trim()},
      );
      return PlanCommentDto.fromJson(response.data!);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<PlanCommentDto> updateComment({
    required String planId,
    required String commentId,
    required String content,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/api/plans/$planId/comments/$commentId',
        data: {'content': content.trim()},
      );
      return PlanCommentDto.fromJson(response.data!);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<void> deleteComment({
    required String planId,
    required String commentId,
  }) async {
    try {
      await _dio.delete<void>('/api/plans/$planId/comments/$commentId');
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }
}

final commentRepositoryProvider = Provider<CommentRepository>((ref) {
  return CommentRepository(ref.watch(dioProvider));
});
