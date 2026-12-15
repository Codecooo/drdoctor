import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/network/network_providers.dart';
import 'tag_dto.dart';

class TagRepository {
  TagRepository(this._dio);

  final Dio _dio;

  Future<List<TagDto>> fetchTags() async {
    try {
      final response = await _dio.get<List<dynamic>>('/api/tags');
      final items = response.data ?? const [];
      return items
          .map((item) => TagDto.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }
}

final tagRepositoryProvider = Provider<TagRepository>((ref) {
  return TagRepository(ref.watch(dioProvider));
});

final tagsProvider = FutureProvider<List<TagDto>>((ref) {
  return ref.watch(tagRepositoryProvider).fetchTags();
});
