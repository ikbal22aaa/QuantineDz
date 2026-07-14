import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cantine_universitaire/core/constants/app_colors.dart';

class QrTicket extends StatelessWidget {
  final String orderId;
  final String menuName;
  final String pickupTime;
  final String pickupCode;
  final String status;

  const QrTicket({
    super.key,
    required this.orderId,
    required this.menuName,
    required this.pickupTime,
    required this.pickupCode,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final qrData =
        'ORDER_ID:$orderId\nMEAL:$menuName\nTIME:$pickupTime\nCODE:$pickupCode';

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // QR Code
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: QrImageView(
                data: qrData,
                version: QrVersions.auto,
                size: 200,
              ),
            ),
            const SizedBox(height: 24),

            // Pickup Code
            const Text(
              'Pickup Code',
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              pickupCode,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 8,
              ),
            ),
            const SizedBox(height: 24),

            // Details
            const Divider(),
            _detailRow('Order #', orderId.substring(0, 8).toUpperCase()),
            _detailRow('Meal', menuName),
            _detailRow('Pickup', pickupTime),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'Show this QR at the Express Line',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
