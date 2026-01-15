import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/transaction.dart';

part 'transaction_repository.g.dart';

@riverpod
TransactionRepository transactionRepository(TransactionRepositoryRef ref) {
  return TransactionRepository();
}

class TransactionRepository {
  final _supabase = Supabase.instance.client;

  String get _userId => _supabase.auth.currentUser!.id;

  Future<List<Transaction>> getTransactions() async {
    final response = await _supabase
        .from('transactions')
        .select()
        .eq('user_id', _userId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => Transaction.fromJson(json))
        .toList();
  }

  Future<Transaction> createTransaction({
    required String friendId,
    required TransactionType type,
    required int amount,
    String? memo,
    DateTime? dueDate,
  }) async {
    final response = await _supabase.from('transactions').insert({
      'user_id': _userId,
      'friend_id': friendId,
      'type': type.name,
      'amount': amount,
      'memo': memo,
      'status': TransactionStatus.pending.name,
      'due_date': dueDate?.toIso8601String(),
    }).select().single();

    return Transaction.fromJson(response);
  }

  Future<Transaction> updateTransactionStatus(
    String transactionId,
    TransactionStatus status,
  ) async {
    final response = await _supabase
        .from('transactions')
        .update({'status': status.name})
        .eq('id', transactionId)
        .select()
        .single();

    return Transaction.fromJson(response);
  }

  Future<void> deleteTransaction(String transactionId) async {
    await _supabase.from('transactions').delete().eq('id', transactionId);
  }

  Future<Map<String, int>> getSummary() async {
    final transactions = await getTransactions();
    final pendingTransactions =
        transactions.where((t) => t.status == TransactionStatus.pending);

    int lentTotal = 0;
    int borrowedTotal = 0;

    for (final transaction in pendingTransactions) {
      if (transaction.type == TransactionType.lent) {
        lentTotal += transaction.amount;
      } else {
        borrowedTotal += transaction.amount;
      }
    }

    return {
      'lent': lentTotal,
      'borrowed': borrowedTotal,
    };
  }
}
