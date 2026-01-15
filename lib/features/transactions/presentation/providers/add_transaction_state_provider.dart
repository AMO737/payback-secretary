import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../models/transaction.dart';

part 'add_transaction_state_provider.g.dart';

@riverpod
class AddTransactionState extends _$AddTransactionState {
  @override
  _AddTransactionStateData build() {
    return _AddTransactionStateData(
      type: TransactionType.lent,
      friendId: null,
      amount: 0,
      description: null,
    );
  }

  void setType(TransactionType type) {
    state = state.copyWith(type: type);
  }

  void setFriendId(String? friendId) {
    state = state.copyWith(friendId: friendId);
  }

  void addDigit(String digit) {
    final currentAmount = state.amount;
    final newAmount = int.tryParse('$currentAmount$digit') ?? currentAmount;
    state = state.copyWith(amount: newAmount);
  }

  void addDoubleZero() {
    final currentAmount = state.amount;
    final newAmount = currentAmount * 100;
    state = state.copyWith(amount: newAmount);
  }

  void backspace() {
    final currentAmount = state.amount;
    if (currentAmount > 0) {
      final newAmount = (currentAmount ~/ 10);
      state = state.copyWith(amount: newAmount);
    }
  }

  void clear() {
    state = state.copyWith(amount: 0);
  }

  void setDescription(String? description) {
    state = state.copyWith(description: description);
  }

  void reset() {
    state = _AddTransactionStateData(
      type: TransactionType.lent,
      friendId: null,
      amount: 0,
      description: null,
    );
  }
}

class _AddTransactionStateData {
  final TransactionType type;
  final String? friendId;
  final int amount;
  final String? description;

  _AddTransactionStateData({
    required this.type,
    this.friendId,
    required this.amount,
    this.description,
  });

  _AddTransactionStateData copyWith({
    TransactionType? type,
    String? friendId,
    int? amount,
    String? description,
  }) {
    return _AddTransactionStateData(
      type: type ?? this.type,
      friendId: friendId ?? this.friendId,
      amount: amount ?? this.amount,
      description: description ?? this.description,
    );
  }
}
