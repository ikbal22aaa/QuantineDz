import 'package:uuid/uuid.dart';

class QrGenerator {
  QrGenerator._();

  static const _uuid = Uuid();

  static String generateOrderId() => _uuid.v4();

  static String generateTransactionId() => 'TXN_${_uuid.v4().substring(0, 8).toUpperCase()}';

  static String generateQrData({
    required String orderId,
    required String userId,
    required String menuName,
    required String pickupTime,
  }) {
    final code = _generatePickupCode();
    return 'ORDER_ID:$orderId\nUSER_ID:$userId\nMEAL:$menuName\nTIME:$pickupTime\nCODE:$code';
  }

  static String _generatePickupCode() {
    final random = DateTime.now().millisecondsSinceEpoch % 1000000;
    return random.toString().padLeft(6, '0');
  }

  static String generateRipNumber() {
    final random = DateTime.now().millisecondsSinceEpoch % 10000000000000;
    return random.toString().padLeft(14, '0');
  }

  static String generateCcpNumber() {
    final part1 = (DateTime.now().millisecondsSinceEpoch % 10000).toString().padLeft(4, '0');
    final part2 = (DateTime.now().microsecondsSinceEpoch % 100000).toString().padLeft(5, '0');
    final part3 = (DateTime.now().microsecondsSinceEpoch % 1000).toString().padLeft(2, '0');
    return '$part1 $part2 $part3';
  }
}
