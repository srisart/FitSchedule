import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StreakChip extends StatelessWidget {
  final int streak;

  const StreakChip({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.streakBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.streakBorder),
      ),
      child: Row(
        children: [
          Icon(Icons.local_fire_department, color: AppColors.streakIcon, size: 20),
          const SizedBox(width: 8),
          Text.rich(
            TextSpan(
              style: const TextStyle(fontSize: 13, color: AppColors.streakText),
              children: [
                const TextSpan(text: 'Streak '),
                TextSpan(
                  text: '$streak hari',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const TextSpan(text: ' berturut-turut!'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
