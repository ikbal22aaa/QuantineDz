import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cantine_universitaire/features/menu/data/models/menu_model.dart';
import 'package:cantine_universitaire/features/rating/data/models/rating_model.dart';
import 'package:cantine_universitaire/features/menu/data/repositories/menu_repository.dart';

final menuRepositoryProvider = Provider<MenuRepository>((ref) {
  return MenuRepository();
});

final menuListProvider =
    FutureProvider.family<List<MenuModel>, MenuFilter>((ref, filter) async {
  return ref.watch(menuRepositoryProvider).getMenus(
        canteenId: filter.canteenId,
        category: filter.category,
        date: filter.date,
      );
});

final menuStreamProvider =
    StreamProvider.family<List<MenuModel>, MenuFilter>((ref, filter) {
  return ref.watch(menuRepositoryProvider).getMenusStream(
        canteenId: filter.canteenId,
        category: filter.category,
      );
});

final selectedMenuProvider = Provider<MenuModel?>((ref) {
  // This will be set when user selects a menu item
  return null;
});

final menuRatingsProvider =
    FutureProvider.family<List<RatingModel>, String>((ref, menuId) async {
  return ref.watch(menuRepositoryProvider).getMenuRatings(menuId);
});

class MenuFilter {
  final String? canteenId;
  final String? category;
  final DateTime? date;

  MenuFilter({this.canteenId, this.category, this.date});

  MenuFilter copyWith({String? canteenId, String? category, DateTime? date}) {
    return MenuFilter(
      canteenId: canteenId ?? this.canteenId,
      category: category ?? this.category,
      date: date ?? this.date,
    );
  }
}

final menuProvider = StateNotifierProvider<MenuNotifier, MenuState>((ref) {
  return MenuNotifier(ref.read(menuRepositoryProvider));
});

class MenuState {
  final bool isRating;
  final String? error;
  final String? successMessage;

  MenuState({
    this.isRating = false,
    this.error,
    this.successMessage,
  });

  MenuState copyWith({
    bool? isRating,
    String? error,
    String? successMessage,
  }) {
    return MenuState(
      isRating: isRating ?? this.isRating,
      error: error,
      successMessage: successMessage,
    );
  }
}

class MenuNotifier extends StateNotifier<MenuState> {
  final MenuRepository _menuRepository;

  MenuNotifier(this._menuRepository) : super(MenuState());

  Future<void> rateMenu({
    required String userId,
    required String menuId,
    required String orderId,
    required int score,
    String comment = '',
  }) async {
    state = state.copyWith(isRating: true, error: null);
    try {
      await _menuRepository.rateMenu(
        userId: userId,
        menuId: menuId,
        orderId: orderId,
        score: score,
        comment: comment,
      );
      state = state.copyWith(
        isRating: false,
        successMessage: 'Rating submitted! Thank you.',
      );
    } catch (e) {
      state = state.copyWith(
        isRating: false,
        error: 'Failed to submit rating. Please try again.',
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}
