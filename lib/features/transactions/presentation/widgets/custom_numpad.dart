import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class CustomNumpad extends StatelessWidget {
  final Function(String) onKeyPressed;
  final VoidCallback? onBackspace;
  final VoidCallback? onClear;

  const CustomNumpad({
    super.key,
    required this.onKeyPressed,
    this.onBackspace,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          _buildRow(['1', '2', '3']),
          const SizedBox(height: 12),
          _buildRow(['4', '5', '6']),
          const SizedBox(height: 12),
          _buildRow(['7', '8', '9']),
          const SizedBox(height: 12),
          _buildBottomRow(),
        ],
      ),
    );
  }

  Widget _buildRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((key) => _buildKey(key)).toList(),
    );
  }

  Widget _buildBottomRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildKey('00', flex: 1),
        const SizedBox(width: 12),
        _buildKey('0', flex: 1),
        const SizedBox(width: 12),
        _buildActionKey(
          icon: Icons.backspace_outlined,
          onTap: onBackspace,
          flex: 1,
        ),
      ],
    );
  }

  Widget _buildKey(String key, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: _NumpadButton(
        label: key,
        onTap: () => onKeyPressed(key),
      ),
    );
  }

  Widget _buildActionKey({
    required IconData icon,
    required VoidCallback? onTap,
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: _NumpadButton(
        icon: icon,
        onTap: onTap ?? () {},
        isAction: true,
      ),
    );
  }
}

class _NumpadButton extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool isAction;

  const _NumpadButton({
    this.label,
    this.icon,
    required this.onTap,
    this.isAction = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: isAction
                ? AppTheme.error.withOpacity(0.1)
                : AppTheme.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isAction
                  ? AppTheme.error.withOpacity(0.3)
                  : AppTheme.border,
            ),
          ),
          child: Center(
            child: label != null
                ? Text(
                    label!,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                  )
                : Icon(
                    icon,
                    color: isAction ? AppTheme.error : AppTheme.textPrimary,
                    size: 24,
                  ),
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
