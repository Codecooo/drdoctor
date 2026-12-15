import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_exception.dart';
import '../data/stage_models.dart';
import '../data/stage_repository.dart';

class StagesState {
  const StagesState({
    this.items = const [],
    this.page = 1,
    this.totalPages = 0,
    this.totalCount = 0,
    this.selectedCategory,
    this.searchQuery = '',
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final List<StageListItemDto> items;
  final int page;
  final int totalPages;
  final int totalCount;
  final String? selectedCategory;
  final String searchQuery;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;

  bool get hasNextPage => page < totalPages;

  List<StageListItemDto> get filteredItems {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return items;
    return items.where((stage) {
      final code = stage.code?.toLowerCase() ?? '';
      final name = stage.name?.toLowerCase() ?? '';
      final id = stage.stageId.toLowerCase();
      return code.contains(query) || name.contains(query) || id.contains(query);
    }).toList();
  }

  List<String> get availableCategories {
    final categories =
        items
            .map((s) => s.category?.trim())
            .whereType<String>()
            .where((c) => c.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    return categories;
  }

  StagesState copyWith({
    List<StageListItemDto>? items,
    int? page,
    int? totalPages,
    int? totalCount,
    String? selectedCategory,
    bool clearCategory = false,
    String? searchQuery,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StagesState(
      items: items ?? this.items,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      totalCount: totalCount ?? this.totalCount,
      selectedCategory: clearCategory
          ? null
          : (selectedCategory ?? this.selectedCategory),
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class StagesController extends Notifier<StagesState> {
  @override
  StagesState build() {
    Future.microtask(loadInitial);
    return const StagesState(isLoading: true);
  }

  StageRepository get _repo => ref.read(stageRepositoryProvider);

  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _repo.fetchStages(
        page: 1,
        pageSize: 40,
        category: state.selectedCategory,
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
        errorMessage: 'Unable to load stages.',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasNextPage) return;
    state = state.copyWith(isLoadingMore: true, clearError: true);
    try {
      final res = await _repo.fetchStages(
        page: state.page + 1,
        pageSize: 40,
        category: state.selectedCategory,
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
        errorMessage: 'Unable to load more stages.',
      );
    }
  }

  Future<void> selectCategory(String? category) async {
    final normalized = (category == null || category.isEmpty) ? null : category;
    if (normalized == state.selectedCategory) return;
    state = state.copyWith(
      selectedCategory: normalized,
      clearCategory: normalized == null,
    );
    await loadInitial();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }
}

final stagesControllerProvider =
    NotifierProvider<StagesController, StagesState>(StagesController.new);

class SelectedStageNotifier extends Notifier<StageListItemDto?> {
  @override
  StageListItemDto? build() => null;

  void select(StageListItemDto? stage) => state = stage;
}

/// Holds the stage selected from ChooseStageScreen for CreateStrategyScreen.
final selectedStageForCreateProvider =
    NotifierProvider<SelectedStageNotifier, StageListItemDto?>(
      SelectedStageNotifier.new,
    );
