import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class ContextChips extends StatelessWidget {
  final String? selectedContext;
  final Function(String) onContextSelected;

  const ContextChips({
    super.key,
    this.selectedContext,
    required this.onContextSelected,
  });

  static const List<Map<String, String>> contexts = [
    {'label': 'ランチ', 'emoji': '🍱'},
    {'label': '飲み会', 'emoji': '🍺'},
    {'label': 'タクシー', 'emoji': '🚕'},
    {'label': 'チケット', 'emoji': '🎫'},
    {'label': 'その他', 'emoji': '📝'},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'よくある項目',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: contexts.map((ctx) {
              final isSelected = selectedContext == ctx['label'];
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _ContextChip(
                  label: ctx['label']!,
                  emoji: ctx['emoji']!,
                  isSelected: isSelected,
                  onTap: () => onContextSelected(ctx['label']!),
                )
                    .animate()
                    .fadeIn(delay: (contexts.indexOf(ctx) * 50).ms)
                    .scale(),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _ContextChip extends StatelessWidget {
  final String label;
  final String emoji;
  final bool isSelected;
  final VoidCallback onTap;

  const _ContextChip({
    required this.label,
    required this.emoji,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.accent.withOpacity(0.1)
              : AppTheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? AppTheme.accent : AppTheme.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isSelected
                        ? AppTheme.accent
                        : AppTheme.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
