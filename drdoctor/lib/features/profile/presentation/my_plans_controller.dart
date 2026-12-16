import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_exception.dart';
import '../../strategy/data/strategy_models.dart';
import '../../strategy/data/strategy_repository.dart';
import '../../strategy/presentation/strategies_controller.dart';

class MyPlansState {
  const MyPlansState({
    this.items = const [],
    this.page = 1,
    this.totalPages = 0,
    this.totalCount = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isMutating = false,
    this.errorMessage,
  });

  final List<PlanListItemDto> items;
  final int page;
  final int totalPages;
  final int totalCount;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isMutating;
  final String? errorMessage;

  bool get hasNextPage => page < totalPages;

  int get publishedCount =>
      items.where((p) => p.visibility == PlanVisibility.public).length;

  int get totalStarsEarned => items.fold<int>(0, (sum, p) => sum + p.starCount);

  MyPlansState copyWith({
    List<PlanListItemDto>? items,
    int? page,
    int? totalPages,
    int? totalCount,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isMutating,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MyPlansState(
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

class MyPlansController extends Notifier<MyPlansState> {
  @override
  MyPlansState build() {
    Future.microtask(loadInitial);
    return const MyPlansState(isLoading: true);
  }

  StrategyRepository get _repo => ref.read(strategyRepositoryProvider);

  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _repo.fetchMyPlans(page: 1, pageSize: 20);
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
        errorMessage: 'Unable to load your strategies.',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasNextPage) return;
    state = state.copyWith(isLoadingMore: true, clearError: true);
    try {
      final res = await _repo.fetchMyPlans(page: state.page + 1, pageSize: 20);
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
        errorMessage: 'Unable to load more strategies.',
      );
    }
  }

  Future<String?> togglePublish(PlanListItemDto plan) async {
    if (state.isMutating) return null;
    state = state.copyWith(isMutating: true);
    try {
      final updated = plan.visibility == PlanVisibility.public
          ? await _repo.unpublishPlan(plan.id)
          : await _repo.publishPlan(plan.id);
      state = state.copyWith(
        items: state.items
            .map(
              (item) => item.id == plan.id
                  ? PlanListItemDto(
                      id: item.id,
                      stageId: item.stageId,
                      title: updated.title,
                      description: updated.description,
                      videoUrl: updated.videoUrl,
                      visibility: updated.visibility,
                      contentVersion: updated.contentVersion,
                      createdAt: updated.createdAt,
                      updatedAt: updated.updatedAt,
                      publishedAt: updated.publishedAt,
                      thumbnailUrl: updated.thumbnailUrl,
                      author: updated.author,
                      operators: updated.operators,
                      tags: updated.tags,
                      starCount: updated.starCount,
                      commentCount: updated.commentCount,
                      isStarred: updated.isStarred,
                    )
                  : item,
            )
            .toList(),
        isMutating: false,
      );
      _invalidatePublicLists();
      return null;
    } on ApiException catch (e) {
      state = state.copyWith(isMutating: false);
      return e.message;
    } catch (_) {
      state = state.copyWith(isMutating: false);
      return 'Unable to update visibility.';
    }
  }

  Future<String?> editPlan({
    required PlanListItemDto plan,
    required String title,
    String? description,
    String? videoUrl,
  }) async {
    if (state.isMutating) return null;
    state = state.copyWith(isMutating: true);
    try {
      final updated = await _repo.updatePlan(
        planId: plan.id,
        title: title,
        description: description,
        videoUrl: videoUrl,
        tagIds: plan.tags.map((t) => t.id).toList(),
      );
      state = state.copyWith(
        items: state.items
            .map(
              (item) => item.id == plan.id
                  ? PlanListItemDto(
                      id: item.id,
                      stageId: item.stageId,
                      title: updated.title,
                      description: updated.description,
                      videoUrl: updated.videoUrl,
                      visibility: updated.visibility,
                      contentVersion: updated.contentVersion,
                      createdAt: updated.createdAt,
                      updatedAt: updated.updatedAt,
                      publishedAt: updated.publishedAt,
                      thumbnailUrl: updated.thumbnailUrl,
                      author: updated.author,
                      operators: updated.operators,
                      tags: updated.tags,
                      starCount: updated.starCount,
                      commentCount: updated.commentCount,
                      isStarred: updated.isStarred,
                    )
                  : item,
            )
            .toList(),
        isMutating: false,
      );
      _invalidatePublicLists();
      return null;
    } on ApiException catch (e) {
      state = state.copyWith(isMutating: false);
      return e.message;
    } catch (_) {
      state = state.copyWith(isMutating: false);
      return 'Unable to update strategy.';
    }
  }

  Future<String?> deletePlan(String planId) async {
    if (state.isMutating) return null;
    state = state.copyWith(isMutating: true);
    try {
      await _repo.deletePlan(planId);
      state = state.copyWith(
        items: state.items.where((item) => item.id != planId).toList(),
        totalCount: state.totalCount > 0 ? state.totalCount - 1 : 0,
        isMutating: false,
      );
      _invalidatePublicLists();
      return null;
    } on ApiException catch (e) {
      state = state.copyWith(isMutating: false);
      return e.message;
    } catch (_) {
      state = state.copyWith(isMutating: false);
      return 'Unable to delete strategy.';
    }
  }

  void _invalidatePublicLists() {
    ref.invalidate(trendingPlansProvider);
    ref.invalidate(latestPlansProvider);
    ref.invalidate(publicStrategiesControllerProvider);
  }
}

final myPlansControllerProvider =
    NotifierProvider<MyPlansController, MyPlansState>(MyPlansController.new);
