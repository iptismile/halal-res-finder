import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/restaurant.dart';

class HalalBadge extends StatelessWidget {
  final HalalStatus status;
  final bool small;

  const HalalBadge({super.key, required this.status, this.small = false});

  @override
  Widget build(BuildContext context) {
    final config = _config(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6 : 10,
        vertical: small ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: config['bg'] as Color,
        borderRadius: BorderRadius.circular(small ? 6 : 8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            config['icon'] as IconData,
            size: small ? 10 : 13,
            color: config['color'] as Color,
          ),
          const SizedBox(width: 3),
          Text(
            config['label'] as String,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: small ? 10 : 12,
              fontWeight: FontWeight.w700,
              color: config['color'] as Color,
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _config(HalalStatus status) {
    switch (status) {
      case HalalStatus.adminVerified:
        return {
          'label': 'Halal ✓',
          'icon': Icons.verified,
          'color': AppColors.halalGreen,
          'bg': AppColors.halalBadgeBg,
        };
      case HalalStatus.communityTrusted:
        return {
          'label': 'Trusted',
          'icon': Icons.people,
          'color': const Color(0xFF0284C7),
          'bg': const Color(0xFFE0F2FE),
        };
      case HalalStatus.reported:
        return {
          'label': 'Reported',
          'icon': Icons.warning_amber,
          'color': AppColors.warning,
          'bg': const Color(0xFFFEF3C7),
        };
      default:
        return {
          'label': 'Unverified',
          'icon': Icons.help_outline,
          'color': AppColors.textHint,
          'bg': const Color(0xFFF3F4F6),
        };
    }
  }
}
