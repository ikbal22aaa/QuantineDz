import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cantine_universitaire/features/rating/data/models/rating_model.dart';
import 'package:cantine_universitaire/features/rating/data/repositories/rating_repository.dart';

final ratingRepositoryProvider = Provider<RatingRepository>((ref) {
  return RatingRepository();
});

final menuRatingsProvider =
    FutureProvider.family<List<RatingModel>, String>((ref, menuId) async {
  return ref.watch(ratingRepositoryProvider).getMenuRatings(menuId);
});

final ratingProvider = StateNotifierProvider<RatingNotifier, RatingState>((ref) {
  return RatingNotifier(ref.read(ratingRepositoryProvider));
});

class RatingState {
  final bool isSubmitting;
  final String? error;
  final String? successMessage;

  RatingState({
    this.isSubmitting = false,
    this.error,
    this.successMessage,
  });

  RatingState copyWith({
    bool? isSubmitting,
    String? error,
    String? successMessage,
  }) {
    return RatingState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
      successMessage: successMessage,
    );
  }
}

class RatingNotifier extends StateNotifier<RatingState> {
  final RatingRepository _ratingRepository;

  RatingNotifier(this._ratingRepository) : super(RatingState());

  Future<void> submitRating({
    required String userId,
    required String menuId,
    required String orderId,
    required int score,
    String comment = '',
  }) async {
    state = state.copyWith(isSubmitting: true, error: null);
    try {
      await _ratingRepository.submitRating(
        userId: userId,
        menuId: menuId,
        orderId: orderId,
        score: score,
        comment: comment,
      );
      state = state.copyWith(
        isSubmitting: false,
        successMessage: 'Rating submitted! Thank you.',
      );
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Failed to submit rating. Please try again.',
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}
