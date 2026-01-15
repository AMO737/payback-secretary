import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/friend.dart';
import '../providers/friend_provider.dart';
import '../repositories/friend_repository.dart';
import 'widgets/friend_avatar.dart';
import 'widgets/trust_score_badge.dart';
import 'widgets/add_friend_dialog.dart';

class FriendListScreen extends ConsumerWidget {
  const FriendListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final friendsStream = ref.watch(friendsStreamProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('友達一覧'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddFriendDialog(context, ref),
          ),
        ],
      ),
      body: friendsStream.when(
        data: (friends) {
          if (friends.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outlined,
                    size: 64,
                    color: AppTheme.textSecondary,
                  )
                      .animate()
                      .fadeIn(duration: 300.ms)
                      .scale(delay: 100.ms),
                  const Gap(16),
                  Text(
                    '友達が登録されていません',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  )
                      .animate()
                      .fadeIn(delay: 200.ms),
                  const Gap(8),
                  Text(
                    '右上の「＋」ボタンから追加してください',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                      .animate()
                      .fadeIn(delay: 300.ms),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: friends.length,
            itemBuilder: (context, index) {
              final friend = friends[index];
              return _FriendListItem(friend: friend)
                  .animate()
                  .fadeIn(delay: (index * 50).ms)
                  .slideX(begin: 0.1, end: 0);
            },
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
                  ref.invalidate(friendsStreamProvider);
                },
                child: const Text('再試行'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddFriendDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AddFriendDialog(
        onAdded: () {
          ref.invalidate(friendsStreamProvider);
        },
      ),
    );
  }
}

class _FriendListItem extends ConsumerWidget {
  final Friend friend;

  const _FriendListItem({required this.friend});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trustScoreAsync = ref.watch(
      friendTrustScoreProvider(friend.id),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: FriendAvatar(name: friend.name),
        title: Text(
          friend.name,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: friend.memo != null
            ? Text(
                friend.memo!,
                style: Theme.of(context).textTheme.bodySmall,
              )
            : null,
        trailing: trustScoreAsync.when(
          data: (score) => TrustScoreBadge(score: score),
          loading: () => const SizedBox(
            width: 40,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          error: (_, __) => const SizedBox.shrink(),
        ),
        onTap: () {
          context.push('/friends/${friend.id}');
        },
      ),
    );
  }
}
