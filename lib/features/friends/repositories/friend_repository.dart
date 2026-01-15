import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/friend.dart';
import '../../../models/transaction.dart';

part 'friend_repository.g.dart';

@riverpod
FriendRepository friendRepository(FriendRepositoryRef ref) {
  return FriendRepository();
}

class FriendRepository {
  final _supabase = Supabase.instance.client;

  String get _userId => _supabase.auth.currentUser!.id;

  Stream<List<Friend>> watchFriends() {
    return _supabase
        .from('friends')
        .stream(primaryKey: ['id'])
        .eq('user_id', _userId)
        .order('created_at', ascending: false)
        .map((data) => (data as List)
            .map((json) => Friend.fromJson(json))
            .toList());
  }

  Future<List<Friend>> getFriends() async {
    final response = await _supabase
        .from('friends')
        .select()
        .eq('user_id', _userId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => Friend.fromJson(json)).toList();
  }

  /// Trust Scoreを計算（0-100）
  /// 返済率と取引回数から算出
  Future<int> calculateTrustScore(String friendId) async {
    try {
      final transactionsResponse = await _supabase
          .from('transactions')
          .select()
          .eq('user_id', _userId)
          .eq('friend_id', friendId);

      final transactions = (transactionsResponse as List)
          .map((json) => Transaction.fromJson(json))
          .toList();

      if (transactions.isEmpty) {
        return 50; // デフォルトスコア
      }

      final totalTransactions = transactions.length;
      final completedTransactions = transactions
          .where((t) => t.status == TransactionStatus.completed)
          .length;

      // 返済率（50%の重み）
      final completionRate = totalTransactions > 0
          ? (completedTransactions / totalTransactions) * 100
          : 0.0;

      // 取引回数ボーナス（50%の重み、最大10回で100%）
      final transactionBonus = (totalTransactions / 10).clamp(0.0, 1.0) * 100;

      // 総合スコア
      final score = (completionRate * 0.5 + transactionBonus * 0.5).round();
      return score.clamp(0, 100);
    } catch (e) {
      return 50; // エラー時はデフォルト
    }
  }

  Future<Friend> createFriend({
    required String name,
    String? memo,
  }) async {
    final response = await _supabase.from('friends').insert({
      'user_id': _userId,
      'name': name,
      'memo': memo,
    }).select().single();

    return Friend.fromJson(response);
  }

  Future<Friend> updateFriend({
    required String friendId,
    String? name,
    String? memo,
  }) async {
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (memo != null) updates['memo'] = memo;

    final response = await _supabase
        .from('friends')
        .update(updates)
        .eq('id', friendId)
        .select()
        .single();

    return Friend.fromJson(response);
  }

  Future<void> deleteFriend(String friendId) async {
    await _supabase.from('friends').delete().eq('id', friendId);
  }
}
