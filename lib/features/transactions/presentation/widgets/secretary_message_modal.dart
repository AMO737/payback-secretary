import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../models/transaction.dart';

enum MessageTone {
  polite,
  casual,
  strict,
}

class SecretaryMessageModal extends ConsumerStatefulWidget {
  final Transaction transaction;

  const SecretaryMessageModal({
    super.key,
    required this.transaction,
  });

  @override
  ConsumerState<SecretaryMessageModal> createState() =>
      _SecretaryMessageModalState();
}

class _SecretaryMessageModalState
    extends ConsumerState<SecretaryMessageModal> {
  MessageTone _selectedTone = MessageTone.polite;

  String _generateMessage() {
    final transaction = widget.transaction;
    final amount = CurrencyUtils.formatYen(transaction.amount);
    final date = DateUtils.formatDate(transaction.createdAt);
    final memo = transaction.memo ?? '取引';
    final isLent = transaction.type == TransactionType.lent;
    final action = isLent ? 'お貸しした' : 'お借りした';

    switch (_selectedTone) {
      case MessageTone.polite:
        return '''お疲れ様です。

経理担当（貸しメモ君）より、未精算の件で連絡が入っております。

【取引内容】
日付: $date
内容: $memo
金額: $amount
${isLent ? '貸付' : '借入'}: $action

お手数ですが、ご確認のほどよろしくお願いいたします。

※このメッセージは自動生成されています。''';

      case MessageTone.casual:
        return '''やっほー！

貸しメモ君（秘書アプリ）が「そろそろ回収して」ってうるさいから連絡した笑

【取引内容】
日付: $date
内容: $memo
金額: $amount
${isLent ? '貸した' : '借りた'}: $action

いつもありがとう！よろしく〜

※このメッセージはアプリが勝手に生成したやつです😅''';

      case MessageTone.strict:
        return '''自動通知

以下の件について、期日が経過しております。
ご確認をお願いします。

━━━━━━━━━━━━━━━━━━━━
【取引情報】
日付: $date
内容: $memo
金額: $amount
種別: ${isLent ? '貸付' : '借入'}
━━━━━━━━━━━━━━━━━━━━

本件に関するご返答をお待ちしております。

※この通知は自動送信されています。''';
    }
  }

  void _handleCopy() {
    final message = _generateMessage();
    Clipboard.setData(ClipboardData(text: message));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('クリップボードにコピーしました'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _handleShare() async {
    final message = _generateMessage();
    await Share.share(message);
  }

  @override
  Widget build(BuildContext context) {
    final message = _generateMessage();

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle Bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Gap(24),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Icon(
                    Icons.auto_awesome,
                    color: AppTheme.accent,
                  )
                      .animate()
                      .shake(duration: 1000.ms, delay: 200.ms)
                      .then()
                      .shake(duration: 1000.ms, delay: 2000.ms),
                  const Gap(8),
                  Text(
                    '秘書メッセージ生成',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 200.ms)
                .slideY(begin: -0.1),
            const Gap(8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'アプリが代わりにメッセージを作成します',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            )
                .animate()
                .fadeIn(delay: 100.ms),
            const Gap(24),

            // Tone Selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _ToneSelector(
                selectedTone: _selectedTone,
                onToneSelected: (tone) {
                  setState(() => _selectedTone = tone);
                },
              ),
            )
                .animate()
                .fadeIn(delay: 200.ms)
                .slideY(begin: 0.1),
            const Gap(24),

            // Preview Area
            Flexible(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    message,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          height: 1.6,
                        ),
                  ),
                ),
              ),
            )
                .animate()
                .fadeIn(delay: 300.ms)
                .slideY(begin: 0.1),
            const Gap(24),

            // Action Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _handleCopy,
                      icon: const Icon(Icons.copy),
                      label: const Text('コピー'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _handleShare,
                      icon: const Icon(Icons.share),
                      label: const Text('シェア'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(delay: 400.ms)
                .slideY(begin: 0.1),
            const Gap(24),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 200.ms)
        .slideY(begin: 0.2);
  }
}

class _ToneSelector extends StatelessWidget {
  final MessageTone selectedTone;
  final Function(MessageTone) onToneSelected;

  const _ToneSelector({
    required this.selectedTone,
    required this.onToneSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'トーン',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const Gap(12),
        Row(
          children: [
            Expanded(
              child: _ToneChip(
                label: '丁寧',
                subtitle: '職場向け',
                icon: Icons.business_center,
                isSelected: selectedTone == MessageTone.polite,
                onTap: () => onToneSelected(MessageTone.polite),
              ),
            ),
            const Gap(8),
            Expanded(
              child: _ToneChip(
                label: 'カジュアル',
                subtitle: '友達向け',
                icon: Icons.emoji_emotions,
                isSelected: selectedTone == MessageTone.casual,
                onTap: () => onToneSelected(MessageTone.casual),
              ),
            ),
            const Gap(8),
            Expanded(
              child: _ToneChip(
                label: '事務的',
                subtitle: 'フォーマル',
                icon: Icons.description,
                isSelected: selectedTone == MessageTone.strict,
                onTap: () => onToneSelected(MessageTone.strict),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ToneChip extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToneChip({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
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
            children: [
              Icon(
                icon,
                color: isSelected ? AppTheme.accent : AppTheme.textSecondary,
                size: 24,
              ),
              const Gap(4),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isSelected
                          ? AppTheme.accent
                          : AppTheme.textPrimary,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                textAlign: TextAlign.center,
              ),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                      fontSize: 9,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .scale(
          begin: const Offset(1.0, 1.0),
          end: const Offset(0.95, 0.95),
          duration: 100.ms,
        )
        .then()
        .scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1.0, 1.0),
          duration: 100.ms,
        );
  }
}
