import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class TrustScoreBadge extends StatelessWidget {
  final int score;

  const TrustScoreBadge({
    super.key,
    required this.score,
  });

  Color get _color {
    if (score >= 80) {
      return AppTheme.success;
    } else if (score >= 50) {
      return Colors.orange;
    } else {
      return AppTheme.error;
    }
  }

  String get _label {
    if (score >= 80) {
      return '高';
    } else if (score >= 50) {
      return '中';
    } else {
      return '低';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: _color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            _label,
            style: TextStyle(
              color: _color,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
