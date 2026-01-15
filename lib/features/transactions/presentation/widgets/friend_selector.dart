import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../models/friend.dart';
import '../../../friends/presentation/widgets/friend_avatar.dart';
import '../../../friends/providers/friend_provider.dart';

class FriendSelector extends ConsumerWidget {
  final String? selectedFriendId;
  final Function(String?) onFriendSelected;
  final VoidCallback onAddFriend;

  const FriendSelector({
    super.key,
    this.selectedFriendId,
    required this.onFriendSelected,
    required this.onAddFriend,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final friendsStream = ref.watch(friendsStreamProvider);

    return friendsStream.when(
      data: (friends) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '取引相手',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const Gap(12),
            SizedBox(
              height: 80,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  // 新規追加ボタン
                  _AddFriendButton(onTap: onAddFriend)
                      .animate()
                      .fadeIn(duration: 200.ms)
                      .scale(),
                  const Gap(12),
                  // 友達リスト
                  ...friends.map((friend) {
                    final isSelected = friend.id == selectedFriendId;
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _FriendItem(
                        friend: friend,
                        isSelected: isSelected,
                        onTap: () => onFriendSelected(friend.id),
                      )
                          .animate()
                          .fadeIn(delay: (friends.indexOf(friend) * 50).ms)
                          .scale(),
                    );
                  }),
                ],
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox(
        height: 80,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => const SizedBox.shrink(),
    );
  }
}

class _FriendItem extends StatelessWidget {
  final Friend friend;
  final bool isSelected;
  final VoidCallback onTap;

  const _FriendItem({
    required this.friend,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 70,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.accent.withOpacity(0.1)
              : AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.accent : AppTheme.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FriendAvatar(name: friend.name, size: 40),
            const Gap(4),
            Text(
              friend.name,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isSelected
                        ? AppTheme.accent
                        : AppTheme.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _AddFriendButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddFriendButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 70,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.border,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.accent.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add,
                color: AppTheme.accent,
                size: 24,
              ),
            ),
            const Gap(4),
            Text(
              '追加',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.accent,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
