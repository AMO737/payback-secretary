import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../repositories/transaction_repository.dart';

part 'transaction_provider.g.dart';

@riverpod
Future<Map<String, int>> transactionSummary(TransactionSummaryRef ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.getSummary();
}

@riverpod
Future<List<Transaction>> recentTransactionsList(
    RecentTransactionsListRef ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  final transactions = await repository.getTransactions();
  return transactions.take(10).toList();
}
