import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_exception.dart';
import '../../strategy/data/strategy_models.dart';
import '../../strategy/data/strategy_repository.dart';

class StarredPlansState {
  const StarredPlansState({
    this.items = const [],
    this.page = 1,
    this.totalPages = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final List<PlanListItemDto> items;
  final int page;
  final int totalPages;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;

  bool get hasNextPage => page < totalPages;

  StarredPlansState copyWith({
    List<PlanListItemDto>? items,
    int? page,
    int? totalPages,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StarredPlansState(
      items: items ?? this.items,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class StarredPlansController extends Notifier<StarredPlansState> {
  @override
  StarredPlansState build() {
    Future.microtask(loadInitial);
    return const StarredPlansState(isLoading: true);
  }

  StrategyRepository get _repo => ref.read(strategyRepositoryProvider);

  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _repo.fetchStarredPlans(page: 1, pageSize: 20);
      state = state.copyWith(
        items: res.items,
        page: res.page,
        totalPages: res.totalPages,
        isLoading: false,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to load starred strategies.',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasNextPage) return;
    state = state.copyWith(isLoadingMore: true, clearError: true);
    try {
      final res = await _repo.fetchStarredPlans(
        page: state.page + 1,
        pageSize: 20,
      );
      state = state.copyWith(
        items: [...state.items, ...res.items],
        page: res.page,
        totalPages: res.totalPages,
        isLoadingMore: false,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoadingMore: false, errorMessage: e.message);
    } catch (_) {
      state = state.copyWith(
        isLoadingMore: false,
        errorMessage: 'Unable to load more starred strategies.',
      );
    }
  }
}

final starredPlansControllerProvider =
    NotifierProvider<StarredPlansController, StarredPlansState>(
      StarredPlansController.new,
    );
