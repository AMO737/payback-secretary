import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/transaction.dart';
import '../repositories/transaction_repository.dart';
import '../providers/transaction_provider.dart';
import 'providers/add_transaction_state_provider.dart';
import 'widgets/custom_numpad.dart';
import 'widgets/amount_display.dart';
import 'widgets/friend_selector.dart';
import 'widgets/context_chips.dart';
import 'widgets/secretary_dialog.dart';
import '../../../features/friends/presentation/widgets/add_friend_dialog.dart';
import '../../../features/friends/providers/friend_provider.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState
    extends ConsumerState<AddTransactionScreen> {
  bool _isLoading = false;

  Future<void> _handleSubmit() async {
    final state = ref.read(addTransactionStateProvider);
    
    if (state.friendId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('取引相手を選択してください')),
      );
      return;
    }

    if (state.amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('金額を入力してください')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(transactionRepositoryProvider);
      await repository.createTransaction(
        friendId: state.friendId!,
        type: state.type,
        amount: state.amount,
        memo: state.description,
      );

      // 成功時の秘書風ダイアログ
      await SecretaryDialog.show(
        context,
        '承知いたしました。記録しました。',
      );

      // 状態をリセット
      ref.read(addTransactionStateProvider.notifier).reset();

      // Providerを無効化して再取得
      ref.invalidate(transactionSummaryProvider);
      ref.invalidate(recentTransactionsListProvider);
      ref.invalidate(transactionListProvider);

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showAddFriendDialog() {
    showDialog(
      context: context,
      builder: (context) => AddFriendDialog(
        onAdded: () {
          ref.invalidate(friendsStreamProvider);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addTransactionStateProvider);
    final stateNotifier = ref.read(addTransactionStateProvider.notifier);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('取引を記録'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Transaction Type Toggle
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          children: [
                            Expanded(
                              child: _TypeToggleButton(
                                label: '貸した',
                                isSelected: state.type == TransactionType.lent,
                                color: AppTheme.accent,
                                onTap: () =>
                                    stateNotifier.setType(TransactionType.lent),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _TypeToggleButton(
                                label: '借りた',
                                isSelected:
                                    state.type == TransactionType.borrowed,
                                color: AppTheme.error,
                                onTap: () => stateNotifier.setType(
                                    TransactionType.borrowed),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 200.ms)
                        .slideY(begin: -0.1),
                    const Gap(24),

                    // Friend Selector
                    FriendSelector(
                      selectedFriendId: state.friendId,
                      onFriendSelected: (friendId) =>
                          stateNotifier.setFriendId(friendId),
                      onAddFriend: _showAddFriendDialog,
                    )
                        .animate()
                        .fadeIn(delay: 100.ms)
                        .slideY(begin: 0.1),
                    const Gap(24),

                    // Amount Display
                    AmountDisplay(amount: state.amount)
                        .animate()
                        .fadeIn(delay: 200.ms)
                        .scale(),
                    const Gap(24),

                    // Custom Numpad
                    CustomNumpad(
                      onKeyPressed: (key) {
                        if (key == '00') {
                          stateNotifier.addDoubleZero();
                        } else {
                          stateNotifier.addDigit(key);
                        }
                      },
                      onBackspace: () => stateNotifier.backspace(),
                      onClear: () => stateNotifier.clear(),
                    )
                        .animate()
                        .fadeIn(delay: 300.ms)
                        .slideY(begin: 0.1),
                    const Gap(24),

                    // Context Chips
                    ContextChips(
                      selectedContext: state.description,
                      onContextSelected: (context) =>
                          stateNotifier.setDescription(context),
                    )
                        .animate()
                        .fadeIn(delay: 400.ms)
                        .slideY(begin: 0.1),
                  ],
                ),
              ),
            ),

            // Record Button
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                border: Border(
                  top: BorderSide(color: AppTheme.border),
                ),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: state.type == TransactionType.lent
                          ? AppTheme.accent
                          : AppTheme.error,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            '記録する',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                  ),
                ),
              ),
            )
                .animate()
                .fadeIn(delay: 500.ms)
                .slideY(begin: 0.1),
          ],
        ),
      ),
    );
  }
}

class _TypeToggleButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _TypeToggleButton({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? color : AppTheme.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: isSelected ? color : AppTheme.textSecondary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
