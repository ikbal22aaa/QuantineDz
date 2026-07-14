import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cantine_universitaire/features/wallet/data/models/wallet_model.dart';
import 'package:cantine_universitaire/features/wallet/data/repositories/wallet_repository.dart';

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return WalletRepository();
});

final walletProvider = StreamProvider.family<WalletModel?, String>((ref, userId) {
  return ref.watch(walletRepositoryProvider).getWalletStream(userId);
});

final walletBalanceProvider = Provider.family<double, String>((ref, userId) {
  final walletAsync = ref.watch(walletProvider(userId));
  return walletAsync.when(
    data: (wallet) => wallet?.balance ?? 0.0,
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});
