import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../repositories/friend_repository.dart';
import '../../../transactions/repositories/transaction_repository.dart';
import '../../../../models/friend.dart';
import '../../../../models/transaction.dart';

part 'friend_detail_provider.g.dart';

@riverpod
Future<List<Transaction>> friendTransactions(
  FriendTransactionsRef ref,
  String friendId,
) async {
  final repository = ref.watch(transactionRepositoryProvider);
  final allTransactions = await repository.getTransactions();
  return allTransactions
      .where((t) => t.friendId == friendId)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
}

@riverpod
Future<Map<String, int>> friendSummary(
  FriendSummaryRef ref,
  String friendId,
) async {
  final transactions = await ref.watch(
    friendTransactionsProvider(friendId).future,
  );

  int lentTotal = 0;
  int borrowedTotal = 0;

  for (final transaction in transactions) {
    if (transaction.status == TransactionStatus.pending) {
      if (transaction.type == TransactionType.lent) {
        lentTotal += transaction.amount;
      } else {
        borrowedTotal += transaction.amount;
      }
    }
  }

  return {
    'lent': lentTotal,
    'borrowed': borrowedTotal,
    'balance': lentTotal - borrowedTotal,
  };
}

@riverpod
Future<int> friendTrustScore(
  FriendTrustScoreRef ref,
  String friendId,
) async {
  final transactions = await ref.watch(
    friendTransactionsProvider(friendId).future,
  );

  if (transactions.isEmpty) {
    return 50; // デフォルトスコア
  }

  final totalTransactions = transactions.length;
  final completedTransactions = transactions
      .where((t) => t.status == TransactionStatus.completed)
      .length;

  // 延滞回数（未返済の取引）
  final overdueCount = transactions
      .where((t) =>
          t.status == TransactionStatus.pending &&
          t.dueDate != null &&
          t.dueDate!.isBefore(DateTime.now()))
      .length;

  // 返済率（50%の重み）
  final completionRate = totalTransactions > 0
      ? (completedTransactions / totalTransactions) * 100
      : 0.0;

  // 延滞ペナルティ（50%の重み）
  final penalty = overdueCount * 10;
  final baseScore = completionRate * 0.5 + (100 - penalty) * 0.5;

  return baseScore.round().clamp(0, 100);
}
