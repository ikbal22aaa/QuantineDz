import 'package:flutter/material.dart';
import 'package:cantine_universitaire/core/constants/app_colors.dart';

class PaymentMethodSelector extends StatelessWidget {
  final String selectedMethod;
  final double walletBalance;
  final double orderAmount;
  final Function(String) onSelected;

  const PaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.walletBalance,
    required this.orderAmount,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final canUseWallet = walletBalance >= orderAmount;

    return Column(
      children: [
        // Wallet Option
        _buildMethodTile(
          title: 'Wallet Balance',
          subtitle: '${walletBalance.toStringAsFixed(0)} DZD',
          icon: Icons.account_balance_wallet,
          color: Colors.purple,
          value: 'wallet',
          isEnabled: canUseWallet,
          trailing: canUseWallet
              ? null
              : const Text(
                  'Insufficient',
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 12,
                  ),
                ),
        ),
        const SizedBox(height: 8),

        // BaridiMob Option
        _buildMethodTile(
          title: 'BaridiMob Transfer',
          subtitle: 'Pay via mobile transfer',
          icon: Icons.phone_android,
          color: Colors.blue,
          value: 'baridimob',
        ),
        const SizedBox(height: 8),

        // CCP Option
        _buildMethodTile(
          title: 'CCP Transfer',
          subtitle: 'Pay via CCP check',
          icon: Icons.credit_card,
          color: Colors.orange,
          value: 'ccp',
        ),
      ],
    );
  }

  Widget _buildMethodTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String value,
    bool isEnabled = true,
    Widget? trailing,
  }) {
    final isSelected = selectedMethod == value;

    return Card(
      color: isSelected ? color.withOpacity(0.05) : null,
      child: InkWell(
        onTap: isEnabled ? () => onSelected(value) : null,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isEnabled ? null : Colors.grey,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: isEnabled
                            ? AppColors.textSecondary
                            : Colors.grey[400],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else
                Radio<String>(
                  value: value,
                  groupValue: selectedMethod,
                  onChanged: isEnabled ? (v) => onSelected(v!) : null,
                  activeColor: color,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
