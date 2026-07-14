import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cantine_universitaire/features/crowd_level/data/repositories/crowd_repository.dart';

final crowdRepositoryProvider = Provider<CrowdRepository>((ref) {
  return CrowdRepository();
});

final crowdLevelsProvider = StreamProvider<Map<String, dynamic>>((ref) {
  return ref.watch(crowdRepositoryProvider).getCrowdLevelsStream();
});

final canteenCrowdProvider =
    StreamProvider.family<Map<String, dynamic>, String>((ref, canteenId) {
  return ref.watch(crowdRepositoryProvider).getCanteenCrowdStream(canteenId);
});

final crowdProvider = StateNotifierProvider<CrowdNotifier, CrowdState>((ref) {
  return CrowdNotifier(ref.read(crowdRepositoryProvider));
});

class CrowdState {
  final bool isReporting;
  final String? error;
  final String? successMessage;

  CrowdState({
    this.isReporting = false,
    this.error,
    this.successMessage,
  });

  CrowdState copyWith({
    bool? isReporting,
    String? error,
    String? successMessage,
  }) {
    return CrowdState(
      isReporting: isReporting ?? this.isReporting,
      error: error,
      successMessage: successMessage,
    );
  }
}

class CrowdNotifier extends StateNotifier<CrowdState> {
  final CrowdRepository _crowdRepository;

  CrowdNotifier(this._crowdRepository) : super(CrowdState());

  Future<void> reportCrowd({
    required String userId,
    required String canteenId,
    required int waitTimeMinutes,
    required String level,
  }) async {
    state = state.copyWith(isReporting: true, error: null);
    try {
      await _crowdRepository.reportCrowd(
        userId: userId,
        canteenId: canteenId,
        waitTimeMinutes: waitTimeMinutes,
        level: level,
      );
      state = state.copyWith(
        isReporting: false,
        successMessage: 'Thank you for your report!',
      );
    } catch (e) {
      state = state.copyWith(
        isReporting: false,
        error: 'Failed to submit report. Please try again.',
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}
