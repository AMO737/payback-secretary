import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../repositories/friend_repository.dart';
import '../../../models/friend.dart';

part 'friend_provider.g.dart';

@riverpod
Stream<List<Friend>> friendsStream(FriendsStreamRef ref) {
  final repository = ref.watch(friendRepositoryProvider);
  return repository.watchFriends();
}

@riverpod
Future<List<Friend>> friends(FriendsRef ref) async {
  final repository = ref.watch(friendRepositoryProvider);
  return repository.getFriends();
}

@riverpod
Future<int> friendTrustScore(
  FriendTrustScoreRef ref,
  String friendId,
) async {
  final repository = ref.watch(friendRepositoryProvider);
  return repository.calculateTrustScore(friendId);
}
