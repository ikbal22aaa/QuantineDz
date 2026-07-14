import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cantine_universitaire/features/crowd_level/data/models/crowd_model.dart';
import 'package:cantine_universitaire/shared/services/firebase_service.dart';

class CrowdRepository {
  final FirebaseFirestore _firestore = FirebaseService.firestore;
  final FirebaseDatabase _rtdb = FirebaseDatabase.instance;

  Stream<Map<String, dynamic>> getCrowdLevelsStream() {
    return _rtdb.ref('crowdLevels').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>? ?? {};
      return Map<String, dynamic>.from(data);
    });
  }

  Stream<Map<String, dynamic>> getCanteenCrowdStream(String canteenId) {
    return _rtdb.ref('crowdLevels/$canteenId').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>? ?? {};
      return Map<String, dynamic>.from(data);
    });
  }

  Future<void> reportCrowd({
    required String userId,
    required String canteenId,
    required int waitTimeMinutes,
    required String level,
  }) async {
    final report = CrowdReport(
      id: '',
      userId: userId,
      canteenId: canteenId,
      waitTimeMinutes: waitTimeMinutes,
      level: level,
    );

    await _firestore.collection('crowd_reports').add(report.toMap());

    // Update Realtime Database
    final currentData = await _rtdb.ref('crowdLevels/$canteenId').get();
    final current = currentData.value as Map<dynamic, dynamic>? ?? {};

    int currentCount = current['currentCount'] ?? 0;
    int maxCapacity = current['maxCapacity'] ?? 100;

    // Adjust count based on reported level
    int newCount = _calculateNewCount(currentCount, maxCapacity, level);

    await _rtdb.ref('crowdLevels/$canteenId').update({
      'currentCount': newCount,
      'maxCapacity': maxCapacity,
      'lastUpdated': ServerValue.timestamp,
      'status': CrowdReport.getStatusFromPercentage(
        (newCount / maxCapacity) * 100,
      ),
    });
  }

  int _calculateNewCount(int current, int max, String level) {
    switch (level) {
      case 'empty':
        return (max * 0.1).round();
      case 'low':
        return (max * 0.3).round();
      case 'medium':
        return (max * 0.6).round();
      case 'high':
        return (max * 0.8).round();
      case 'packed':
        return max;
      default:
        return current;
    }
  }

  Future<List<CrowdReport>> getRecentReports(String canteenId) async {
    final thirtyMinAgo = DateTime.now().subtract(const Duration(minutes: 30));

    final snapshot = await _firestore
        .collection('crowd_reports')
        .where('canteenId', isEqualTo: canteenId)
        .where('timestamp', isGreaterThan: Timestamp.fromDate(thirtyMinAgo))
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => CrowdReport.fromFirestore(doc))
        .toList();
  }
}
