import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_utils.dart';
import '../../../core/utils/date_utils.dart';
import '../../../models/friend.dart';
import '../../../models/transaction.dart';
import '../providers/friend_provider.dart';
import 'providers/friend_detail_provider.dart';
import 'widgets/friend_avatar.dart';
import 'widgets/trust_score_badge.dart';
import '../../../features/transactions/presentation/transaction_detail_screen.dart';

class FriendDetailScreen extends ConsumerWidget {
  final String friendId;

  const FriendDetailScreen({
    super.key,
    required this.friendId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final friendAsync = ref.watch(
      friendRepositoryProvider.select((repo) => repo.getFriends()),
    );
    final transactionsAsync = ref.watch(friendTransactionsProvider(friendId));
    final summaryAsync = ref.watch(friendSummaryProvider(friendId));
    final trustScoreAsync = ref.watch(friendTrustScoreProvider(friendId));

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: friendsAsync.when(
        data: (friends) {
          final friend = friends.firstWhere((f) => f.id == friendId);
          return _FriendDetailContent(
            friend: friend,
            transactionsAsync: transactionsAsync,
            summaryAsync: summaryAsync,
            trustScoreAsync: trustScoreAsync,
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('エラー: $error'),
        ),
      ),
    );
  }
}

class _FriendDetailContent extends ConsumerWidget {
  final Friend friend;
  final AsyncValue<List<Transaction>> transactionsAsync;
  final AsyncValue<Map<String, int>> summaryAsync;
  final AsyncValue<int> trustScoreAsync;

  const _FriendDetailContent({
    required this.friend,
    required this.transactionsAsync,
    required this.summaryAsync,
    required this.trustScoreAsync,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Avatar & Name
          _HeaderSection(
            friend: friend,
            trustScoreAsync: trustScoreAsync,
          )
              .animate()
              .fadeIn(duration: 200.ms)
              .slideY(begin: -0.1),
          const Gap(32),

          // Summary Cards
          summaryAsync.when(
            data: (summary) => _SummaryCards(summary: summary)
                .animate()
                .fadeIn(delay: 100.ms)
                .slideY(begin: 0.1),
            loading: () => const _SummaryCardsSkeleton(),
            error: (error, stack) => const SizedBox.shrink(),
          ),
          const Gap(32),

          // Transaction History Timeline
          Text(
            '取引履歴',
            style: Theme.of(context).textTheme.titleLarge,
          )
              .animate()
              .fadeIn(delay: 200.ms),
          const Gap(16),
          transactionsAsync.when(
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
                      ],
                    ),
                  ),
                );
              }
              return Column(
                children: transactions
                    .map((transaction) => _TransactionTimelineItem(
                          transaction: transaction,
                        ))
                    .toList(),
              )
                  .animate(interval: 50.ms)
                  .fadeIn()
                  .slideX(begin: 0.1);
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Text('エラー: $error'),
          ),
        ],
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  final Friend friend;
  final AsyncValue<int> trustScoreAsync;

  const _HeaderSection({
    required this.friend,
    required this.trustScoreAsync,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FriendAvatar(name: friend.name, size: 80)
            .animate()
            .scale(delay: 100.ms),
        const Gap(16),
        Text(
          friend.name,
          style: Theme.of(context).textTheme.displaySmall,
        ),
        if (friend.memo != null) ...[
          const Gap(8),
          Text(
            friend.memo!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
        ],
        const Gap(24),
        // Trust Score Circular Progress
        trustScoreAsync.when(
          data: (score) => _TrustScoreCircle(score: score),
          loading: () => const SizedBox(
            width: 100,
            height: 100,
            child: CircularProgressIndicator(),
          ),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _TrustScoreCircle extends StatelessWidget {
  final int score;

  const _TrustScoreCircle({required this.score});

  Color get _color {
    if (score >= 80) {
      return AppTheme.success;
    } else if (score >= 50) {
      return Colors.orange;
    } else {
      return AppTheme.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 100,
          height: 100,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: score / 100,
                strokeWidth: 8,
                backgroundColor: AppTheme.border,
                valueColor: AlwaysStoppedAnimation<Color>(_color),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$score',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: _color,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    'Trust Score',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Gap(8),
        TrustScoreBadge(score: score),
      ],
    )
        .animate()
        .scale(delay: 200.ms);
  }
}

class _SummaryCards extends StatelessWidget {
  final Map<String, int> summary;

  const _SummaryCards({required this.summary});

  @override
  Widget build(BuildContext context) {
    final balance = summary['balance']!;
    final isPositive = balance >= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '貸している',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const Gap(8),
                      Text(
                        CurrencyUtils.formatYen(summary['lent']!),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: AppTheme.success,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Gap(12),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '借りている',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const Gap(8),
                      Text(
                        CurrencyUtils.formatYen(summary['borrowed']!),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: AppTheme.accent,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const Gap(16),
        Card(
          color: isPositive
              ? AppTheme.accent.withOpacity(0.1)
              : AppTheme.error.withOpacity(0.1),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '差引',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  CurrencyUtils.formatYenWithSign(balance),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: isPositive ? AppTheme.accent : AppTheme.error,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryCardsSkeleton extends StatelessWidget {
  const _SummaryCardsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Card(child: Container(height: 100))),
            const Gap(12),
            Expanded(child: Card(child: Container(height: 100))),
          ],
        ),
        const Gap(16),
        Card(child: Container(height: 80)),
      ],
    );
  }
}

class _TransactionTimelineItem extends StatelessWidget {
  final Transaction transaction;

  const _TransactionTimelineItem({required this.transaction});

  String _getEmoji(String? memo) {
    if (memo == null) return '📝';
    final lowerMemo = memo.toLowerCase();
    if (lowerMemo.contains('ランチ') || lowerMemo.contains('lunch')) {
      return '🍱';
    } else if (lowerMemo.contains('飲み会') || lowerMemo.contains('飲み')) {
      return '🍺';
    } else if (lowerMemo.contains('タクシー') || lowerMemo.contains('taxi')) {
      return '🚕';
    } else if (lowerMemo.contains('チケット') || lowerMemo.contains('ticket')) {
      return '🎫';
    }
    return '📝';
  }

  @override
  Widget build(BuildContext context) {
    final isPending = transaction.status == TransactionStatus.pending;
    final isLent = transaction.type == TransactionType.lent;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          context.push(
            '/transactions/${transaction.id}',
            extra: transaction,
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: (isLent ? AppTheme.success : AppTheme.accent)
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    _getEmoji(transaction.memo),
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const Gap(16),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.memo ?? '取引',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Gap(4),
                    Text(
                      DateUtils.formatDate(transaction.createdAt),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    if (transaction.dueDate != null &&
                        transaction.dueDate!.isBefore(DateTime.now()) &&
                        isPending) ...[
                      const Gap(4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '期限超過',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.error,
                                fontSize: 10,
                              ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Amount
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    CurrencyUtils.formatYen(transaction.amount),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: isLent ? AppTheme.success : AppTheme.accent,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (isPending)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '未返済',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.orange,
                              fontSize: 10,
                            ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
