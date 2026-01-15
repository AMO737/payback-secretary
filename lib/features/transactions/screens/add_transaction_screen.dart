import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/transaction.dart';
import '../../friends/providers/friend_provider.dart';
import '../repositories/transaction_repository.dart';
import '../providers/transaction_provider.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _memoController = TextEditingController();
  String? _selectedFriendId;
  TransactionType _selectedType = TransactionType.lent;
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedFriendId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('友達を選択してください')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(transactionRepositoryProvider);
      await repository.createTransaction(
        friendId: _selectedFriendId!,
        type: _selectedType,
        amount: int.parse(_amountController.text),
        memo: _memoController.text.isEmpty ? null : _memoController.text,
      );

      ref.invalidate(transactionSummaryProvider);
      ref.invalidate(recentTransactionsProvider);

      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('取引を追加しました')),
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
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final friendsAsync = ref.watch(friendsProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('取引を追加'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Transaction Type
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '種類',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Gap(12),
                      SegmentedButton<TransactionType>(
                        segments: const [
                          ButtonSegment(
                            value: TransactionType.lent,
                            label: Text('貸した'),
                            icon: Icon(Icons.arrow_upward),
                          ),
                          ButtonSegment(
                            value: TransactionType.borrowed,
                            label: Text('借りた'),
                            icon: Icon(Icons.arrow_downward),
                          ),
                        ],
                        selected: {_selectedType},
                        onSelectionChanged: (Set<TransactionType> newSelection) {
                          setState(() {
                            _selectedType = newSelection.first;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const Gap(16),
              // Friend Selection
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '友達',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Gap(12),
                      friendsAsync.when(
                        data: (friends) {
                          if (friends.isEmpty) {
                            return OutlinedButton.icon(
                              onPressed: () => context.push('/friends/add'),
                              icon: const Icon(Icons.add),
                              label: const Text('友達を追加'),
                            );
                          }
                          return DropdownButtonFormField<String>(
                            value: _selectedFriendId,
                            decoration: const InputDecoration(
                              hintText: '友達を選択',
                            ),
                            items: friends.map((friend) {
                              return DropdownMenuItem(
                                value: friend.id,
                                child: Text(friend.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() => _selectedFriendId = value);
                            },
                            validator: (value) {
                              if (value == null) {
                                return '友達を選択してください';
                              }
                              return null;
                            },
                          );
                        },
                        loading: () => const CircularProgressIndicator(),
                        error: (error, stack) => Text('エラー: $error'),
                      ),
                    ],
                  ),
                ),
              ),
              const Gap(16),
              // Amount
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '金額',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Gap(12),
                      TextFormField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: '0',
                          prefixText: '¥',
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '金額を入力してください';
                          }
                          final amount = int.tryParse(value);
                          if (amount == null || amount <= 0) {
                            return '有効な金額を入力してください';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const Gap(16),
              // Memo
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'メモ（任意）',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Gap(12),
                      TextFormField(
                        controller: _memoController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: '取引の詳細を記録',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Gap(32),
              ElevatedButton(
                onPressed: _isLoading ? null : _handleSubmit,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('追加する'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
