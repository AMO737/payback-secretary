import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_utils.dart';
import '../../../core/utils/date_utils.dart';
import '../../../models/transaction.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../../transactions/repositories/transaction_repository.dart';
import '../../transactions/screens/add_transaction_screen.dart';
import '../../transactions/screens/transaction_list_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(transactionSummaryProvider);
    final recentTransactionsAsync = ref.watch(recentTransactionsListProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('貸しメモ君'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(transactionSummaryProvider);
          ref.invalidate(recentTransactionsListProvider);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Summary Cards
              summaryAsync.when(
                data: (summary) => Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: '貸した総額',
                        amount: summary['lent']!,
                        color: AppTheme.success,
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: _SummaryCard(
                        title: '借りた総額',
                        amount: summary['borrowed']!,
                        color: AppTheme.accent,
                      ),
                    ),
                  ],
                ),
                loading: () => const Row(
                  children: [
                    Expanded(child: _SummaryCardSkeleton()),
                    Gap(12),
                    Expanded(child: _SummaryCardSkeleton()),
                  ],
                ),
                error: (error, stack) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('エラー: $error'),
                  ),
                ),
              ),
              const Gap(24),
              // Recent Transactions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '最近の取引',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextButton(
                    onPressed: () => context.push('/transactions'),
                    child: const Text('すべて見る'),
                  ),
                ],
              ),
              const Gap(8),
              recentTransactionsAsync.when(
                data: (transactions) {
                  if (transactions.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 48,
                              color: AppTheme.textSecondary,
                            ),
                            const Gap(16),
                            Text(
                              '取引がありません',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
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
                      ),
                    );
                  }
                  return Column(
                    children: transactions
                        .take(5)
                        .map((transaction) => _TransactionCard(
                              transaction: transaction,
                            ))
                        .toList(),
                  );
                },
                loading: () => const Column(
                  children: [
                    _TransactionCardSkeleton(),
                    Gap(8),
                    _TransactionCardSkeleton(),
                  ],
                ),
                error: (error, stack) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('エラー: $error'),
                  ),
                ),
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
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 1) {
            context.push('/transactions');
          } else if (index == 2) {
            context.push('/friends');
          } else if (index == 3) {
            context.push('/settings');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'ホーム',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: '取引',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outlined),
            selectedIcon: Icon(Icons.people),
            label: '友達',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: '設定',
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final int amount;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Gap(8),
            Text(
              CurrencyUtils.formatYen(amount),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCardSkeleton extends StatelessWidget {
  const _SummaryCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 12,
              width: 60,
              decoration: BoxDecoration(
                color: AppTheme.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const Gap(8),
            Container(
              height: 24,
              width: 100,
              decoration: BoxDecoration(
                color: AppTheme.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionCard extends ConsumerWidget {
  final Transaction transaction;

  const _TransactionCard({required this.transaction});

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
            size: 20,
          ),
        ),
        title: Text(
          transaction.memo ?? '取引',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(DateUtils.formatDate(transaction.createdAt)),
        trailing: Text(
          CurrencyUtils.formatYen(transaction.amount),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: transaction.type == TransactionType.lent
                    ? AppTheme.success
                    : AppTheme.accent,
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
    );
  }
}

class _TransactionCardSkeleton extends StatelessWidget {
  const _TransactionCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.border,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        title: Container(
          height: 16,
          width: 100,
          decoration: BoxDecoration(
            color: AppTheme.border,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        subtitle: Container(
          height: 12,
          width: 60,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(
            color: AppTheme.border,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        trailing: Container(
          height: 20,
          width: 80,
          decoration: BoxDecoration(
            color: AppTheme.border,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}
