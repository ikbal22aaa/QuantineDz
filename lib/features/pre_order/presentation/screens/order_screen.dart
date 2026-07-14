import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cantine_universitaire/core/constants/app_colors.dart';
import 'package:cantine_universitaire/core/constants/app_strings.dart';
import 'package:cantine_universitaire/core/utils/formatters.dart';
import 'package:cantine_universitaire/features/menu/data/models/menu_model.dart';
import 'package:cantine_universitaire/features/menu/providers/menu_providers.dart';
import 'package:cantine_universitaire/features/auth/providers/auth_providers.dart';
import 'package:cantine_universitaire/app/routes.dart';

class OrderScreen extends ConsumerStatefulWidget {
  const OrderScreen({super.key});

  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen> {
  MenuModel? _selectedMenu;
  DateTime? _selectedPickupTime;
  String _selectedPaymentMethod = 'wallet';

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final menuFilter = MenuFilter(category: 'lunch');
    final menus = ref.watch(menuListProvider(menuFilter));

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.preOrderTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step 1: Select Meal
            const Text(
              'Step 1: Select a Meal',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            menus.when(
              data: (menuList) {
                if (menuList.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text('No meals available for today'),
                      ),
                    ),
                  );
                }
                return SizedBox(
                  height: 200,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: menuList.length,
                    itemBuilder: (context, index) {
                      final menu = menuList[index];
                      return _buildMenuOption(menu);
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('Error loading menus')),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Step 2: Choose Pickup Time
            const Text(
              'Step 2: Choose Pickup Time',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildPickupTimeSelector(),
            const SizedBox(height: 24),

            // Step 3: Payment Method
            const Text(
              'Step 3: Payment Method',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildPaymentMethodSelector(currentUser),
            const SizedBox(height: 24),

            // Order Summary
            if (_selectedMenu != null) ...[
              const Text(
                'Order Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildOrderSummary(),
              const SizedBox(height: 24),

              // Place Order Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _canPlaceOrder() ? _placeOrder : null,
                  icon: const Icon(Icons.shopping_bag),
                  label: const Text(AppStrings.placeOrder),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: Colors.grey[300],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMenuOption(MenuModel menu) {
    final isSelected = _selectedMenu?.id == menu.id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMenu = menu;
        });
      },
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryContainer : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey[200]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(11)),
              ),
              child: const Center(
                child: Icon(
                  Icons.restaurant,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    menu.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Formatters.formatCurrency(menu.price),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPickupTimeSelector() {
    final now = DateTime.now();
    final times = [
      DateTime(now.year, now.month, now.day, 12, 0),
      DateTime(now.year, now.month, now.day, 12, 30),
      DateTime(now.year, now.month, now.day, 13, 0),
      DateTime(now.year, now.month, now.day, 13, 30),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: times.map((time) {
        final isSelected = _selectedPickupTime?.hour == time.hour &&
            _selectedPickupTime?.minute == time.minute;
        final isPast = time.isBefore(now);

        return ChoiceChip(
          label: Text(Formatters.formatTime(time)),
          selected: isSelected,
          onSelected: isPast ? null : (_) {
            setState(() {
              _selectedPickupTime = time;
            });
          },
          selectedColor: AppColors.primary,
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : (isPast ? Colors.grey : AppColors.textPrimary),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPaymentMethodSelector(AsyncValue<dynamic> userAsync) {
    final walletBalance = userAsync.when(
      data: (user) => user?.walletBalance ?? 0.0,
      loading: () => 0.0,
      error: (_, __) => 0.0,
    );

    return Column(
      children: [
        RadioListTile<String>(
          title: Row(
            children: [
              const Icon(Icons.account_balance_wallet, color: Colors.purple),
              const SizedBox(width: 8),
              const Text('Wallet Balance'),
              const Spacer(),
              Text(
                '${walletBalance.toStringAsFixed(0)} DZD',
                style: TextStyle(
                  color: walletBalance >= (_selectedMenu?.price ?? 0)
                      ? AppColors.success
                      : AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          value: 'wallet',
          groupValue: _selectedPaymentMethod,
          onChanged: (value) {
            setState(() {
              _selectedPaymentMethod = value!;
            });
          },
        ),
        RadioListTile<String>(
          title: const Row(
            children: [
              Icon(Icons.phone_android, color: Colors.blue),
              SizedBox(width: 8),
              Text('BaridiMob'),
            ],
          ),
          value: 'baridimob',
          groupValue: _selectedPaymentMethod,
          onChanged: (value) {
            setState(() {
              _selectedPaymentMethod = value!;
            });
          },
        ),
        RadioListTile<String>(
          title: const Row(
            children: [
              Icon(Icons.credit_card, color: Colors.orange),
              SizedBox(width: 8),
              Text('CCP Transfer'),
            ],
          ),
          value: 'ccp',
          groupValue: _selectedPaymentMethod,
          onChanged: (value) {
            setState(() {
              _selectedPaymentMethod = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildOrderSummary() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _summaryRow('Meal', _selectedMenu!.name),
            _summaryRow('Price', Formatters.formatCurrency(_selectedMenu!.price)),
            if (_selectedPickupTime != null)
              _summaryRow('Pickup Time', Formatters.formatTime(_selectedPickupTime!)),
            _summaryRow('Payment', _selectedPaymentMethod.toUpperCase()),
            const Divider(),
            _summaryRow(
              'Total',
              Formatters.formatCurrency(_selectedMenu!.price),
              isBold: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? AppColors.primary : null,
            ),
          ),
        ],
      ),
    );
  }

  bool _canPlaceOrder() {
    return _selectedMenu != null &&
        _selectedPickupTime != null &&
        _selectedPaymentMethod.isNotEmpty;
  }

  void _placeOrder() {
    final currentUser = ref.read(currentUserProvider).value;
    if (currentUser == null) return;

    Navigator.pushNamed(
      context,
      AppRoutes.checkout,
      arguments: {
        'menu': _selectedMenu!,
        'pickupTime': _selectedPickupTime!,
        'paymentMethod': _selectedPaymentMethod,
        'userId': currentUser.uid,
      },
    );
  }
}
