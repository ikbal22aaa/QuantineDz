import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cantine_universitaire/core/constants/app_colors.dart';
import 'package:cantine_universitaire/core/constants/app_strings.dart';
import 'package:cantine_universitaire/core/utils/formatters.dart';
import 'package:cantine_universitaire/core/utils/qr_generator.dart';
import 'package:cantine_universitaire/features/menu/data/models/menu_model.dart';
import 'package:cantine_universitaire/features/payment/providers/payment_providers.dart';
import 'package:cantine_universitaire/features/pre_order/providers/order_providers.dart';
import 'package:cantine_universitaire/app/routes.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? orderArgs;

  const CheckoutScreen({super.key, this.orderArgs});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  late MenuModel _menu;
  late DateTime _pickupTime;
  late String _paymentMethod;
  late String _userId;

  @override
  void initState() {
    super.initState();
    if (widget.orderArgs != null) {
      _menu = widget.orderArgs!['menu'] as MenuModel;
      _pickupTime = widget.orderArgs!['pickupTime'] as DateTime;
      _paymentMethod = widget.orderArgs!['paymentMethod'] as String;
      _userId = widget.orderArgs!['userId'] as String;
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentState = ref.watch(paymentProvider);

    ref.listen<PaymentState>(paymentProvider, (previous, next) {
      if (next.successMessage != null) {
        _createOrder(next.currentTransaction?.id);
        ref.read(paymentProvider.notifier).clearMessages();
      }
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: AppColors.error,
          ),
        );
        ref.read(paymentProvider.notifier).clearMessages();
      }
    });

    ref.listen<OrderState>(orderProvider, (previous, next) {
      if (next.successMessage != null) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.paymentSuccess,
          (route) => route.isFirst,
        );
        ref.read(orderProvider.notifier).clearMessages();
      }
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: AppColors.error,
          ),
        );
        ref.read(orderProvider.notifier).clearMessages();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.checkout),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Summary Card
            _buildOrderSummaryCard(),
            const SizedBox(height: 24),

            // Payment Details
            const Text(
              'Payment Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildPaymentDetailsCard(),
            const SizedBox(height: 24),

            // Confirm Payment Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: paymentState.isProcessing
                    ? null
                    : _processPayment,
                icon: paymentState.isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.payment),
                label: Text(
                  paymentState.isProcessing
                      ? 'Processing...'
                      : 'Confirm Payment',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: Colors.grey[300],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Cancel Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: paymentState.isProcessing
                    ? null
                    : () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummaryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Summary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.restaurant,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _menu.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _menu.description,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Text(
                  Formatters.formatCurrency(_menu.price),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _summaryRow('Pickup Time', Formatters.formatTime(_pickupTime)),
            _summaryRow('Express Line', 'Yes - Fast pickup'),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentDetailsCard() {
    String paymentTitle;
    IconData paymentIcon;
    Color paymentColor;

    switch (_paymentMethod) {
      case 'baridimob':
        paymentTitle = 'BaridiMob Transfer';
        paymentIcon = Icons.phone_android;
        paymentColor = Colors.blue;
        break;
      case 'ccp':
        paymentTitle = 'CCP Transfer';
        paymentIcon = Icons.credit_card;
        paymentColor = Colors.orange;
        break;
      default:
        paymentTitle = 'Wallet Balance';
        paymentIcon = Icons.account_balance_wallet;
        paymentColor = Colors.purple;
    }

    final mockNumber = _paymentMethod == 'baridimob'
        ? QrGenerator.generateRipNumber()
        : QrGenerator.generateCcpNumber();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(paymentIcon, color: paymentColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  paymentTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _paymentMethod == 'wallet' ? 'Current Balance' : 'Transfer To:',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _paymentMethod == 'wallet'
                        ? '${ref.read(walletBalanceProvider(_userId)).value?.toStringAsFixed(0) ?? '0'} DZD'
                        : mockNumber,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Amount to pay:'),
                Text(
                  Formatters.formatCurrency(_menu.price),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _processPayment() {
    if (_paymentMethod == 'wallet') {
      ref.read(paymentProvider.notifier).processWalletPayment(
            userId: _userId,
            orderId: 'pending_order',
            amount: _menu.price,
          );
    } else {
      // Show OTP dialog
      _showOtpDialog();
    }
  }

  void _showOtpDialog() {
    final otpController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.confirmOtp),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter the 6-digit code sent to your phone'),
            const SizedBox(height: 16),
            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                letterSpacing: 8,
              ),
              decoration: const InputDecoration(
                hintText: '000000',
                counterText: '',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(paymentProvider.notifier).processMockPayment(
                    userId: _userId,
                    orderId: 'pending_order',
                    amount: _menu.price,
                    method: _paymentMethod,
                  );
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _createOrder(String? transactionId) {
    ref.read(orderProvider.notifier).createOrder(
          userId: _userId,
          canteenId: 'main_canteen',
          menuId: _menu.id,
          menuName: _menu.name,
          totalAmount: _menu.price,
          paymentMethod: _paymentMethod,
          scheduledPickupTime: _pickupTime,
          transactionId: transactionId,
        );
  }
}
