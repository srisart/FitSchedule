import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/workout_log/workout_log_cubit.dart';
import '../../models/workout_log.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fit_schedule_app_bar.dart';

class HistoryPage extends StatefulWidget {
  final DateTime? initialDate;
  final bool embedded;

  const HistoryPage({super.key, this.initialDate, this.embedded = false});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  void _loadLogs() {
    if (widget.initialDate != null) {
      context.read<WorkoutLogCubit>().loadLogsForDate(widget.initialDate!);
    } else {
      context.read<WorkoutLogCubit>().loadAllLogs();
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.initialDate != null
        ? 'Riwayat ${formatDateIndonesian(widget.initialDate!)}'
        : 'Riwayat';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.embedded
          ? FitScheduleAppBar(title: title)
          : AppBar(
              title: Text(title),
            ),
      body: BlocBuilder<WorkoutLogCubit, WorkoutLogState>(
        builder: (context, state) {
          if (state is WorkoutLogLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is WorkoutLogError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          if (state is! WorkoutLogLoaded || state.logs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('📭', style: TextStyle(fontSize: 40)),
                  const SizedBox(height: 12),
                  Text('Belum ada riwayat', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    'Selesaikan workout untuk melihat riwayat di sini.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: state.logs.length,
            itemBuilder: (context, index) => _LogTile(log: state.logs[index]),
          );
        },
      ),
    );
  }
}

class _LogTile extends StatelessWidget {
  final WorkoutLog log;

  const _LogTile({required this.log});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: wireframeCardDecoration(radius: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: log.completed
                  ? AppColors.badgeDoneBg
                  : AppColors.streakBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              log.completed ? Icons.check : Icons.pending_outlined,
              color: log.completed ? AppColors.successDark : AppColors.streakIcon,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.programName ?? 'Workout',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  formatDateIndonesian(log.date),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
                if (log.durationMin != null)
                  Text(
                    '${log.durationMin} menit · ${log.calories ?? 0} kcal',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
              ],
            ),
          ),
          if (log.completed)
            const Icon(Icons.check_circle, color: AppColors.success, size: 20)
          else
            const Text(
              'Belum selesai',
              style: TextStyle(fontSize: 10, color: AppColors.muted),
            ),
        ],
      ),
    );
  }
}
