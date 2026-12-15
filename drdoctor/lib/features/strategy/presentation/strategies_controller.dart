import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_exception.dart';
import '../../../shared/models/paginated_response.dart';
import '../data/strategy_models.dart';
import '../data/strategy_repository.dart';

final trendingPlansProvider =
    FutureProvider<PaginatedResponse<PlanListItemDto>>((ref) {
      return ref
          .watch(strategyRepositoryProvider)
          .fetchPublicPlans(page: 1, pageSize: 5, sort: 'popular');
    });

final latestPlansProvider = FutureProvider<PaginatedResponse<PlanListItemDto>>((
  ref,
) {
  return ref
      .watch(strategyRepositoryProvider)
      .fetchPublicPlans(page: 1, pageSize: 5, sort: 'newest');
});

final planDetailProvider = FutureProvider.family<PlanDetailDto, String>((
  ref,
  planId,
) {
  return ref.watch(strategyRepositoryProvider).fetchPlanDetail(planId);
});

final relatedPlansProvider =
    FutureProvider.family<
      List<PlanListItemDto>,
      ({String stageId, String excludeId})
    >((ref, arg) async {
      final res = await ref
          .watch(strategyRepositoryProvider)
          .fetchPublicPlans(
            page: 1,
            pageSize: 4,
            stageId: arg.stageId,
            sort: 'popular',
          );
      return res.items.where((p) => p.id != arg.excludeId).take(3).toList();
    });

class PublicStrategiesState {
  const PublicStrategiesState({
    this.items = const [],
    this.page = 1,
    this.totalPages = 0,
    this.sort = 'newest',
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final List<PlanListItemDto> items;
  final int page;
  final int totalPages;
  final String sort;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;

  bool get hasNextPage => page < totalPages;

  PublicStrategiesState copyWith({
    List<PlanListItemDto>? items,
    int? page,
    int? totalPages,
    String? sort,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PublicStrategiesState(
      items: items ?? this.items,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      sort: sort ?? this.sort,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class PublicStrategiesController extends Notifier<PublicStrategiesState> {
  @override
  PublicStrategiesState build() {
    Future.microtask(loadInitial);
    return const PublicStrategiesState(isLoading: true);
  }

  StrategyRepository get _repo => ref.read(strategyRepositoryProvider);

  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _repo.fetchPublicPlans(
        page: 1,
        pageSize: 20,
        sort: state.sort,
      );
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
        errorMessage: 'Unable to load public strategies.',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasNextPage) return;
    state = state.copyWith(isLoadingMore: true, clearError: true);
    try {
      final res = await _repo.fetchPublicPlans(
        page: state.page + 1,
        pageSize: 20,
        sort: state.sort,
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
        errorMessage: 'Unable to load more strategies.',
      );
    }
  }

  Future<void> setSort(String sort) async {
    if (state.sort == sort) return;
    state = state.copyWith(sort: sort);
    await loadInitial();
  }
}

final publicStrategiesControllerProvider =
    NotifierProvider<PublicStrategiesController, PublicStrategiesState>(
      PublicStrategiesController.new,
    );

class StrategySearchState {
  const StrategySearchState({
    this.items = const [],
    this.titleFilter = '',
    this.stageIdFilter = '',
    this.selectedTagSlugs = const [],
    this.isLoading = false,
    this.hasSearched = false,
    this.errorMessage,
  });

  final List<PlanListItemDto> items;
  final String titleFilter;
  final String stageIdFilter;
  final List<String> selectedTagSlugs;
  final bool isLoading;
  final bool hasSearched;
  final String? errorMessage;

  List<PlanListItemDto> get filteredItems {
    final query = titleFilter.trim().toLowerCase();
    if (query.isEmpty) return items;
    return items
        .where(
          (p) =>
              p.title.toLowerCase().contains(query) ||
              p.stageId.toLowerCase().contains(query),
        )
        .toList();
  }

  StrategySearchState copyWith({
    List<PlanListItemDto>? items,
    String? titleFilter,
    String? stageIdFilter,
    List<String>? selectedTagSlugs,
    bool? isLoading,
    bool? hasSearched,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StrategySearchState(
      items: items ?? this.items,
      titleFilter: titleFilter ?? this.titleFilter,
      stageIdFilter: stageIdFilter ?? this.stageIdFilter,
      selectedTagSlugs: selectedTagSlugs ?? this.selectedTagSlugs,
      isLoading: isLoading ?? this.isLoading,
      hasSearched: hasSearched ?? this.hasSearched,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class StrategySearchController extends Notifier<StrategySearchState> {
  @override
  StrategySearchState build() => const StrategySearchState();

  StrategyRepository get _repo => ref.read(strategyRepositoryProvider);

  void setTitleFilter(String value) {
    state = state.copyWith(titleFilter: value);
  }

  void setStageIdFilter(String value) {
    state = state.copyWith(stageIdFilter: value);
  }

  void toggleTag(String slug) {
    final current = List<String>.from(state.selectedTagSlugs);
    if (current.contains(slug)) {
      current.remove(slug);
    } else {
      current.add(slug);
    }
    state = state.copyWith(selectedTagSlugs: current);
  }

  Future<void> search() async {
    state = state.copyWith(
      isLoading: true,
      hasSearched: true,
      clearError: true,
    );
    try {
      final res = await _repo.fetchPublicPlans(
        page: 1,
        pageSize: 40,
        stageId: state.stageIdFilter,
        tagSlugs: state.selectedTagSlugs,
        sort: 'newest',
      );
      state = state.copyWith(items: res.items, isLoading: false);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Search failed. Please try again.',
      );
    }
  }
}

final strategySearchControllerProvider =
    NotifierProvider<StrategySearchController, StrategySearchState>(
      StrategySearchController.new,
    );
