import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_utils.dart';
import '../../../core/utils/date_utils.dart';
import '../../../models/transaction.dart';
import '../repositories/transaction_repository.dart';
import '../providers/transaction_provider.dart';
import 'add_transaction_screen.dart';

part 'transaction_list_screen.g.dart';

class TransactionListScreen extends ConsumerWidget {
  const TransactionListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionListProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('取引一覧'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
      ),
      body: transactionsAsync.when(
        data: (transactions) {
          if (transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 64,
                    color: AppTheme.textSecondary,
                  ),
                  const Gap(16),
                  Text(
                    '取引がありません',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                  const Gap(8),
                  Text(
                    '右下のボタンから追加してください',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            );
          }

          final pendingTransactions = transactions
              .where((t) => t.status == TransactionStatus.pending)
              .toList();
          final completedTransactions = transactions
              .where((t) => t.status == TransactionStatus.completed)
              .toList();

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(transactionListProvider);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (pendingTransactions.isNotEmpty) ...[
                  Text(
                    '未返済',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Gap(8),
                  ...pendingTransactions.map((transaction) =>
                      _TransactionListItem(transaction: transaction)),
                  const Gap(24),
                ],
                if (completedTransactions.isNotEmpty) ...[
                  Text(
                    '返済済み',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Gap(8),
                  ...completedTransactions.map((transaction) =>
                      _TransactionListItem(transaction: transaction)),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('エラー: $error'),
              const Gap(16),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(transactionListProvider);
                },
                child: const Text('再試行'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/transactions/add'),
        icon: const Icon(Icons.add),
        label: const Text('追加'),
      ),
    );
  }
}

class _TransactionListItem extends ConsumerWidget {
  final Transaction transaction;

  const _TransactionListItem({required this.transaction});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: transaction.type == TransactionType.lent
              ? AppTheme.success.withOpacity(0.1)
              : AppTheme.accent.withOpacity(0.1),
          child: Icon(
            transaction.type == TransactionType.lent
                ? Icons.arrow_upward
                : Icons.arrow_downward,
            color: transaction.type == TransactionType.lent
                ? AppTheme.success
                : AppTheme.accent,
          ),
        ),
        title: Text(
          transaction.memo ?? '取引',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DateUtils.formatDate(transaction.createdAt)),
            if (transaction.dueDate != null)
              Text(
                '期限: ${DateUtils.formatDate(transaction.dueDate!)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              CurrencyUtils.formatYen(transaction.amount),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: transaction.type == TransactionType.lent
                        ? AppTheme.success
                        : AppTheme.accent,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (transaction.status == TransactionStatus.pending)
              Chip(
                label: const Text('未返済'),
                backgroundColor: AppTheme.error.withOpacity(0.1),
                labelStyle: TextStyle(
                  color: AppTheme.error,
                  fontSize: 10,
                ),
                padding: EdgeInsets.zero,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
          ],
        ),
        onTap: () {
          context.push('/transactions/${transaction.id}', extra: transaction);
        },
      ),
    );
  }
}

@riverpod
Future<List<Transaction>> transactionList(TransactionListRef ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.getTransactions();
}
