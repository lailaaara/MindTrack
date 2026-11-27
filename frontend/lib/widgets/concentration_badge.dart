import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class ConcentrationBadge extends StatelessWidget {
  final int level; // 1 to 5
  final bool showLabel;

  const ConcentrationBadge({
    super.key,
    required this.level,
    this.showLabel = true,
  });

  Color get _color {
    if (level >= 4) return AppColors.success;
    if (level == 3) return AppColors.warning;
    return AppColors.error;
  }

  String get _text {
    switch (level) {
      case 5:
        return 'Konsentrasi Penuh';
      case 4:
        return 'Tinggi';
      case 3:
        return 'Sedang';
      case 2:
        return 'Rendah';
      case 1:
        return 'Terdistraksi';
      default:
        return 'Tingkat $level';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withAlpha(28),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withAlpha(70), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$level/5',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _color,
            ),
          ),
          if (showLabel) ...[
            const SizedBox(width: 4),
            Text(
              '• $_text',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _color,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
