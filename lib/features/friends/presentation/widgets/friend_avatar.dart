import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class FriendAvatar extends StatelessWidget {
  final String name;
  final double size;

  const FriendAvatar({
    super.key,
    required this.name,
    this.size = 48,
  });

  String get _initial {
    if (name.isEmpty) return '?';
    return name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.accent.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          _initial,
          style: TextStyle(
            color: AppTheme.accent,
            fontSize: size * 0.4,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
