import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_exception.dart';
import '../data/comment_models.dart';
import '../data/comment_repository.dart';

class CommentsState {
  const CommentsState({
    this.items = const [],
    this.page = 1,
    this.totalPages = 0,
    this.totalCount = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isMutating = false,
    this.errorMessage,
  });

  final List<PlanCommentDto> items;
  final int page;
  final int totalPages;
  final int totalCount;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isMutating;
  final String? errorMessage;

  bool get hasNextPage => page < totalPages;

  CommentsState copyWith({
    List<PlanCommentDto>? items,
    int? page,
    int? totalPages,
    int? totalCount,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isMutating,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CommentsState(
      items: items ?? this.items,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      totalCount: totalCount ?? this.totalCount,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isMutating: isMutating ?? this.isMutating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class CommentsController extends Notifier<CommentsState> {
  CommentsController(this.planId);

  final String planId;

  @override
  CommentsState build() {
    Future.microtask(loadInitial);
    return const CommentsState(isLoading: true);
  }

  CommentRepository get _repo => ref.read(commentRepositoryProvider);

  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _repo.fetchComments(
        planId: planId,
        page: 1,
        pageSize: 20,
      );
      state = state.copyWith(
        items: res.items,
        page: res.page,
        totalPages: res.totalPages,
        totalCount: res.totalCount,
        isLoading: false,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to load comments.',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasNextPage) return;
    state = state.copyWith(isLoadingMore: true, clearError: true);
    try {
      final res = await _repo.fetchComments(
        planId: planId,
        page: state.page + 1,
        pageSize: 20,
      );
      state = state.copyWith(
        items: [...state.items, ...res.items],
        page: res.page,
        totalPages: res.totalPages,
        totalCount: res.totalCount,
        isLoadingMore: false,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoadingMore: false, errorMessage: e.message);
    } catch (_) {
      state = state.copyWith(
        isLoadingMore: false,
        errorMessage: 'Unable to load more comments.',
      );
    }
  }

  Future<String?> addComment(String content) async {
    if (state.isMutating) return null;
    final trimmed = content.trim();
    if (trimmed.isEmpty) return 'Comment cannot be empty.';

    state = state.copyWith(isMutating: true);
    try {
      final created = await _repo.createComment(
        planId: planId,
        content: trimmed,
      );
      state = state.copyWith(
        items: [created, ...state.items],
        totalCount: state.totalCount + 1,
        isMutating: false,
      );
      return null;
    } on ApiException catch (e) {
      state = state.copyWith(isMutating: false);
      return e.message;
    } catch (_) {
      state = state.copyWith(isMutating: false);
      return 'Unable to post comment.';
    }
  }

  Future<String?> editComment(String commentId, String content) async {
    if (state.isMutating) return null;
    final trimmed = content.trim();
    if (trimmed.isEmpty) return 'Comment cannot be empty.';

    state = state.copyWith(isMutating: true);
    try {
      final updated = await _repo.updateComment(
        planId: planId,
        commentId: commentId,
        content: trimmed,
      );
      state = state.copyWith(
        items: state.items.map((c) => c.id == commentId ? updated : c).toList(),
        isMutating: false,
      );
      return null;
    } on ApiException catch (e) {
      state = state.copyWith(isMutating: false);
      return e.message;
    } catch (_) {
      state = state.copyWith(isMutating: false);
      return 'Unable to update comment.';
    }
  }

  Future<String?> deleteComment(String commentId) async {
    if (state.isMutating) return null;
    state = state.copyWith(isMutating: true);
    try {
      await _repo.deleteComment(planId: planId, commentId: commentId);
      state = state.copyWith(
        items: state.items.where((c) => c.id != commentId).toList(),
        totalCount: state.totalCount > 0 ? state.totalCount - 1 : 0,
        isMutating: false,
      );
      return null;
    } on ApiException catch (e) {
      state = state.copyWith(isMutating: false);
      return e.message;
    } catch (_) {
      state = state.copyWith(isMutating: false);
      return 'Unable to delete comment.';
    }
  }
}

final commentsControllerProvider =
    NotifierProvider.family<CommentsController, CommentsState, String>(
      CommentsController.new,
    );
