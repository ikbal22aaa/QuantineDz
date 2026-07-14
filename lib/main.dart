import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cantine_universitaire/config/firebase_options.dart';
import 'package:cantine_universitaire/shared/services/notification_service.dart';
import 'package:cantine_universitaire/app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool firebaseReady = false;

  try {
    final apiKey = DefaultFirebaseOptions.currentPlatform.apiKey;
    if (!apiKey.startsWith('YOUR_')) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      await NotificationService.initialize();
      firebaseReady = true;
      debugPrint('Firebase initialized successfully');
    } else {
      debugPrint('Firebase has placeholder keys - running in DEMO mode');
    }
  } catch (e) {
    debugPrint('Firebase init failed: $e - running in DEMO mode');
  }

  runApp(
    ProviderScope(
      child: CantineApp(firebaseReady: firebaseReady),
    ),
  );
}
