import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_utils.dart';
import '../../../core/utils/date_utils.dart';
import '../../../models/transaction.dart';
import '../repositories/transaction_repository.dart';
import '../providers/transaction_provider.dart';
import 'widgets/secretary_message_modal.dart';

class TransactionDetailScreen extends ConsumerStatefulWidget {
  final Transaction transaction;

  const TransactionDetailScreen({
    super.key,
    required this.transaction,
  });

  @override
  ConsumerState<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState
    extends ConsumerState<TransactionDetailScreen> {
  late ConfettiController _confettiController;
  bool _isSettling = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _handleSettle() async {
    if (_isSettling) return;

    setState(() => _isSettling = true);

    try {
      final repository = ref.read(transactionRepositoryProvider);
      await repository.updateTransactionStatus(
        widget.transaction.id,
        TransactionStatus.completed,
      );

      // 紙吹雪エフェクト
      _confettiController.play();

      // Providerを無効化
      ref.invalidate(transactionListProvider);
      ref.invalidate(transactionSummaryProvider);
      ref.invalidate(recentTransactionsListProvider);

      // 少し待ってから戻る
      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('返済完了を記録しました'),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSettling = false);
      }
    }
  }

  void _handleRemind() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SecretaryMessageModal(
        transaction: widget.transaction,
      ),
    );
  }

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
    final transaction = widget.transaction;
    final isPending = transaction.status == TransactionStatus.pending;
    final isLent = transaction.type == TransactionType.lent;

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
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: (isLent ? AppTheme.success : AppTheme.accent)
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: Text(
                              _getEmoji(transaction.memo),
                              style: const TextStyle(fontSize: 40),
                            ),
                          ),
                        )
                            .animate()
                            .scale(delay: 100.ms),
                        const Gap(16),
                        Text(
                          CurrencyUtils.formatYen(transaction.amount),
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                color: isLent
                                    ? AppTheme.success
                                    : AppTheme.accent,
                                fontWeight: FontWeight.bold,
                              ),
                        )
                            .animate()
                            .fadeIn(delay: 200.ms),
                        const Gap(8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isPending
                                ? Colors.orange.withOpacity(0.1)
                                : AppTheme.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            isPending ? '未返済' : '返済済み',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: isPending
                                      ? Colors.orange
                                      : AppTheme.success,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        )
                            .animate()
                            .fadeIn(delay: 300.ms),
                      ],
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(duration: 200.ms)
                    .slideY(begin: -0.1),
                const Gap(24),

                // Details
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '詳細',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Gap(16),
                        _DetailRow(
                          label: '種類',
                          value: isLent ? '貸した' : '借りた',
                          icon: Icons.swap_vert,
                        ),
                        const Gap(12),
                        _DetailRow(
                          label: '日付',
                          value: DateUtils.formatDate(transaction.createdAt),
                          icon: Icons.calendar_today,
                        ),
                        if (transaction.dueDate != null) ...[
                          const Gap(12),
                          _DetailRow(
                            label: '期限',
                            value: DateUtils.formatDate(transaction.dueDate!),
                            icon: Icons.event,
                            isOverdue: transaction.dueDate!.isBefore(DateTime.now()) &&
                                isPending,
                          ),
                        ],
                        if (transaction.memo != null) ...[
                          const Gap(12),
                          _DetailRow(
                            label: 'メモ',
                            value: transaction.memo!,
                            icon: Icons.note,
                          ),
                        ],
                      ],
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 100.ms)
                    .slideY(begin: 0.1),
              ],
            ),
          ),

          // Confetti Overlay
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: 1.57, // 下方向
              maxBlastForce: 5,
              minBlastForce: 2,
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              gravity: 0.1,
            ),
          ),

          // Action Buttons (Bottom)
          if (isPending)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  border: Border(
                    top: BorderSide(color: AppTheme.border),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          onPressed: _isSettling ? null : _handleSettle,
                          icon: _isSettling
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Icon(Icons.check_circle),
                          label: Text(
                            _isSettling ? '処理中...' : '返済完了',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.success,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const Gap(12),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton.icon(
                          onPressed: _handleRemind,
                          icon: const Icon(Icons.message),
                          label: Text(
                            '秘書に任せる',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.accent,
                            side: BorderSide(color: AppTheme.accent),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .fadeIn(delay: 200.ms)
                  .slideY(begin: 0.1),
            ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isOverdue;

  const _DetailRow({
    required this.label,
    required this.value,
    required this.icon,
    this.isOverdue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.textSecondary),
        const Gap(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
              const Gap(4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isOverdue ? AppTheme.error : AppTheme.textPrimary,
                      fontWeight: isOverdue ? FontWeight.w600 : FontWeight.normal,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
