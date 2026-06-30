import 'package:flutter/material.dart';
import '../models/program_exercise.dart';
import '../theme/app_theme.dart';

class ExerciseRow extends StatelessWidget {
  final ProgramExercise item;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const ExerciseRow({
    super.key,
    required this.item,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final group = item.muscleGroup ?? 'chest';
    final chipStyle = muscleGroupChipStyles[group] ?? muscleGroupChipStyles['chest']!;
    final muscleLabel = muscleGroupLabels[group] ?? group;
    final typeLabel = item.type == 'cardio' ? 'Cardio' : 'Strength';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: chipStyle.bg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _muscleIcon(group),
                size: 16,
                color: chipStyle.fg,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.exerciseName ?? 'Latihan',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurface,
                    ),
                  ),
                  Text(
                    '$muscleLabel · $typeLabel',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            if (item.displayDetail.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.badgeTodayBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.displayDetail,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            if (onDelete != null) ...[
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.muted),
                onPressed: onDelete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                tooltip: 'Hapus latihan',
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _muscleIcon(String group) {
    switch (group) {
      case 'back':
        return Icons.arrow_downward;
      case 'legs':
        return Icons.directions_run;
      case 'cardio':
        return Icons.favorite;
      default:
        return Icons.arrow_upward;
    }
  }
}
