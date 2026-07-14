import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cantine_universitaire/app/theme.dart';
import 'package:cantine_universitaire/app/routes.dart';

final firebaseReadyProvider = StateProvider<bool>((ref) => false);

class CantineApp extends ConsumerStatefulWidget {
  final bool firebaseReady;

  const CantineApp({super.key, required this.firebaseReady});

  @override
  ConsumerState<CantineApp> createState() => _CantineAppState();
}

class _CantineAppState extends ConsumerState<CantineApp> {
  @override
  void initState() {
    super.initState();
    ref.read(firebaseReadyProvider.notifier).state = widget.firebaseReady;
  }

  @override
  Widget build(BuildContext context) {
    final isReady = ref.watch(firebaseReadyProvider);

    return MaterialApp(
      title: 'Cantine Universitaire',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: isReady ? AppRoutes.login : '/demo',
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
