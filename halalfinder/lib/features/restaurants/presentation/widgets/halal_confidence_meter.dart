import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';

class HalalConfidenceMeter extends StatelessWidget {
  final int score;
  const HalalConfidenceMeter({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    final color = _color(score);
    final label = _label(score);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_user, color: color, size: 18),
              const SizedBox(width: 8),
              Text(
                'Halal Trust Score',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const Spacer(),
              Text(
                '$score%',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: score / 100,
              backgroundColor: color.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Color _color(int score) {
    if (score >= AppConstants.halalHighConfidence) return AppColors.halalGreen;
    if (score >= AppConstants.halalMediumConfidence) return AppColors.warning;
    return AppColors.error;
  }

  String _label(int score) {
    if (score >= AppConstants.halalHighConfidence) {
      return 'Highly trusted by community and admin verification';
    }
    if (score >= AppConstants.halalMediumConfidence) {
      return 'Moderately trusted — community reported as halal';
    }
    return 'Low confidence — needs more verification';
  }
}
