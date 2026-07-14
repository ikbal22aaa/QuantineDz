import 'package:cloud_firestore/cloud_firestore.dart';

class CrowdReport {
  final String id;
  final String userId;
  final String canteenId;
  final int waitTimeMinutes;
  final String level;
  final DateTime timestamp;
  final DateTime expiresAt;

  CrowdReport({
    required this.id,
    required this.userId,
    required this.canteenId,
    required this.waitTimeMinutes,
    required this.level,
    DateTime? timestamp,
  })  : timestamp = timestamp ?? DateTime.now(),
        expiresAt = DateTime.now().add(const Duration(minutes: 30));

  factory CrowdReport.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CrowdReport(
      id: doc.id,
      userId: data['userId'] ?? '',
      canteenId: data['canteenId'] ?? '',
      waitTimeMinutes: data['waitTimeMinutes'] ?? 0,
      level: data['level'] ?? 'low',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'canteenId': canteenId,
      'waitTimeMinutes': waitTimeMinutes,
      'level': level,
      'timestamp': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(expiresAt),
    };
  }

  static String getStatusFromPercentage(double percentage) {
    if (percentage <= 20) return 'empty';
    if (percentage <= 50) return 'low';
    if (percentage <= 75) return 'medium';
    if (percentage <= 90) return 'high';
    return 'packed';
  }
}
