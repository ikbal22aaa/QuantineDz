import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cantine_universitaire/features/pre_order/data/models/order_model.dart';
import 'package:cantine_universitaire/features/pre_order/data/repositories/order_repository.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository();
});

final userOrdersProvider = StreamProvider<List<OrderModel>>((ref) {
  // This should be called with the actual user ID
  // For now, returning empty stream
  return const Stream.empty();
});

final userOrdersListProvider =
    FutureProvider.family<List<OrderModel>, String>((ref, userId) async {
  return ref.watch(orderRepositoryProvider).getUserOrders(userId);
});

final orderProvider = StateNotifierProvider<OrderNotifier, OrderState>((ref) {
  return OrderNotifier(ref.read(orderRepositoryProvider));
});

class OrderState {
  final bool isCreating;
  final bool isProcessing;
  final String? error;
  final String? successMessage;
  final OrderModel? currentOrder;

  OrderState({
    this.isCreating = false,
    this.isProcessing = false,
    this.error,
    this.successMessage,
    this.currentOrder,
  });

  OrderState copyWith({
    bool? isCreating,
    bool? isProcessing,
    String? error,
    String? successMessage,
    OrderModel? currentOrder,
  }) {
    return OrderState(
      isCreating: isCreating ?? this.isCreating,
      isProcessing: isProcessing ?? this.isProcessing,
      error: error,
      successMessage: successMessage,
      currentOrder: currentOrder ?? this.currentOrder,
    );
  }
}

class OrderNotifier extends StateNotifier<OrderState> {
  final OrderRepository _orderRepository;

  OrderNotifier(this._orderRepository) : super(OrderState());

  Future<void> createOrder({
    required String userId,
    required String canteenId,
    required String menuId,
    required String menuName,
    required double totalAmount,
    required String paymentMethod,
    DateTime? scheduledPickupTime,
    String? transactionId,
  }) async {
    state = state.copyWith(isCreating: true, error: null);
    try {
      final order = await _orderRepository.createOrder(
        userId: userId,
        canteenId: canteenId,
        menuId: menuId,
        menuName: menuName,
        totalAmount: totalAmount,
        paymentMethod: paymentMethod,
        scheduledPickupTime: scheduledPickupTime,
        transactionId: transactionId,
      );
      state = state.copyWith(
        isCreating: false,
        currentOrder: order,
        successMessage: 'Order placed successfully!',
      );
    } catch (e) {
      state = state.copyWith(
        isCreating: false,
        error: 'Failed to create order. Please try again.',
      );
    }
  }

  Future<void> cancelOrder(String orderId) async {
    state = state.copyWith(isProcessing: true, error: null);
    try {
      await _orderRepository.cancelOrder(orderId);
      state = state.copyWith(
        isProcessing: false,
        successMessage: 'Order cancelled.',
      );
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: 'Failed to cancel order.',
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}
