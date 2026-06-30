import 'package:flutter/material.dart';
import '../models/workout_program.dart';
import '../theme/app_theme.dart';

class WorkoutCard extends StatelessWidget {
  final WorkoutProgram program;
  final int exerciseCount;
  final int estimatedMinutes;
  final bool isCompleted;
  final bool inProgress;
  final VoidCallback onStart;
  final VoidCallback? onViewHistory;
  final VoidCallback? onAddExercises;

  const WorkoutCard({
    super.key,
    required this.program,
    required this.exerciseCount,
    required this.estimatedMinutes,
    required this.isCompleted,
    required this.inProgress,
    required this.onStart,
    this.onViewHistory,
    this.onAddExercises,
  });

  @override
  Widget build(BuildContext context) {
    final progress = isCompleted
        ? 1.0
        : inProgress
            ? 0.5
            : 0.0;
    final completedCount = isCompleted
        ? exerciseCount
        : inProgress
            ? (exerciseCount / 2).ceil()
            : 0;
    final hasExercises = exerciseCount > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(12),
      decoration: wireframeCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  program.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              _StatusBadge(
                isCompleted: isCompleted,
                inProgress: inProgress,
                hasExercises: hasExercises,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            hasExercises
                ? '$exerciseCount latihan · $estimatedMinutes menit'
                : 'Belum ada latihan',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (hasExercises && (inProgress || isCompleted)) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppColors.progressTrack,
                valueColor: AlwaysStoppedAnimation(
                  isCompleted ? AppColors.success : AppColors.primary,
                ),
                minHeight: 5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$completedCount/$exerciseCount latihan',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 10),
          if (isCompleted)
            OutlinedButton(
              onPressed: onViewHistory,
              child: const Text('Lihat riwayat'),
            )
          else if (!hasExercises)
            ElevatedButton(
              onPressed: onAddExercises,
              child: const Text('Tambah latihan'),
            )
          else
            ElevatedButton(
              onPressed: onStart,
              child: Text(inProgress ? 'Lanjutkan' : 'Mulai workout'),
            ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isCompleted;
  final bool inProgress;
  final bool hasExercises;

  const _StatusBadge({
    required this.isCompleted,
    required this.inProgress,
    required this.hasExercises,
  });

  @override
  Widget build(BuildContext context) {
    if (isCompleted) {
      return _badge('Selesai', AppColors.badgeDoneBg, AppColors.successDark);
    }
    if (inProgress) {
      return _badge('Berjalan', AppColors.badgeTodayBg, AppColors.primaryDark);
    }
    if (!hasExercises) {
      return _badge('Kosong', AppColors.background, AppColors.muted);
    }
    return _badge('Hari ini', AppColors.badgeTodayBg, AppColors.primaryDark);
  }

  Widget _badge(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: fg),
      ),
    );
  }
}
