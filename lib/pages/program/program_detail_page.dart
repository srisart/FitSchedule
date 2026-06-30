import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../cubit/exercise/exercise_cubit.dart';
import '../../models/exercise.dart';
import '../../models/program_exercise.dart';
import '../../models/workout_program.dart';
import '../../theme/app_theme.dart';
import '../../widgets/exercise_row.dart';
import '../../widgets/fit_schedule_app_bar.dart';
import '../../widgets/section_title.dart';
import '../exercise/exercise_list_page.dart';
import '../log/active_workout_page.dart';

class ProgramDetailPage extends StatefulWidget {
  final WorkoutProgram program;

  const ProgramDetailPage({super.key, required this.program});

  @override
  State<ProgramDetailPage> createState() => _ProgramDetailPageState();
}

class _ProgramDetailPageState extends State<ProgramDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<ExerciseCubit>().loadProgramExercises(widget.program.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: FitScheduleAppBar(
        title: widget.program.name,
        showBack: true,
        actions: [
          IconButton(
            icon: Icon(Icons.edit_outlined, color: Colors.white.withValues(alpha: 0.9)),
            onPressed: () {},
            tooltip: 'Edit program',
          ),
        ],
      ),
      body: BlocBuilder<ExerciseCubit, ExerciseState>(
        builder: (context, state) {
          if (state is ExerciseLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ExerciseError) {
            return Center(child: Text('Error: ${state.message}'));
          }

          final items = state is ProgramExerciseLoaded ? state.items : <ProgramExercise>[];

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: wireframeCardDecoration(radius: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Jadwal aktif',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: widget.program.activeDays.map((d) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.badgeTodayBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            dayNames[d - 1],
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionTitle('Daftar latihan (${items.length})'),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      const Text('💪', style: TextStyle(fontSize: 40)),
                      const SizedBox(height: 12),
                      Text('Belum ada latihan', style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                )
              else
                ...items.map(
                  (item) => ExerciseRow(
                    item: item,
                    onDelete: () => context
                        .read<ExerciseCubit>()
                        .deleteProgramExercise(item.id, widget.program.id),
                  ),
                ),
              const Divider(height: 24),
              InkWell(
                onTap: _addExercise,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Center(
                    child: Text(
                      '+ Tambah latihan',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: items.isEmpty
                    ? null
                    : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ActiveWorkoutPage(program: widget.program),
                          ),
                        ),
                child: const Text('Mulai workout'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addExercise() async {
    final exercise = await Navigator.push<Exercise>(
      context,
      MaterialPageRoute(
        builder: (_) => ExerciseListPage(onSelect: (e) => Navigator.pop(context, e)),
      ),
    );

    if (exercise == null || !mounted) return;

    final config = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _ExerciseConfigSheet(exercise: exercise),
    );

    if (config == null || !mounted) return;

    final state = context.read<ExerciseCubit>().state;
    final orderIndex = state is ProgramExerciseLoaded ? state.items.length : 0;

    final item = ProgramExercise(
      id: const Uuid().v4(),
      programId: widget.program.id,
      exerciseId: exercise.id,
      sets: config['sets'] as int?,
      reps: config['reps'] as int?,
      durationSec: config['durationSec'] as int?,
      weightKg: config['weightKg'] as double?,
      orderIndex: orderIndex,
      exerciseName: exercise.name,
      muscleGroup: exercise.muscleGroup,
      type: exercise.type,
    );

    await context.read<ExerciseCubit>().addProgramExercise(item);
    if (mounted) {
      context.read<ExerciseCubit>().loadProgramExercises(widget.program.id);
    }
  }
}

class _ExerciseConfigSheet extends StatefulWidget {
  final Exercise exercise;

  const _ExerciseConfigSheet({required this.exercise});

  @override
  State<_ExerciseConfigSheet> createState() => _ExerciseConfigSheetState();
}

class _ExerciseConfigSheetState extends State<_ExerciseConfigSheet> {
  int sets = 3;
  int reps = 10;
  int durationSec = 600;
  double weightKg = 0;

  @override
  Widget build(BuildContext context) {
    final isCardio = widget.exercise.type == 'cardio';

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.exercise.name, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.lg),
          if (isCardio) ...[
            Text('Durasi: ${durationSec ~/ 60} menit'),
            Slider(
              value: durationSec.toDouble(),
              min: 60,
              max: 3600,
              divisions: 59,
              onChanged: (v) => setState(() => durationSec = v.round()),
            ),
          ] else ...[
            Text('Set: $sets'),
            Slider(value: sets.toDouble(), min: 1, max: 10, divisions: 9, onChanged: (v) => setState(() => sets = v.round())),
            Text('Reps: $reps'),
            Slider(value: reps.toDouble(), min: 1, max: 30, divisions: 29, onChanged: (v) => setState(() => reps = v.round())),
            Text('Berat (kg): ${weightKg.toStringAsFixed(1)}'),
            Slider(value: weightKg, min: 0, max: 200, divisions: 40, onChanged: (v) => setState(() => weightKg = v)),
          ],
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context, {
                'sets': isCardio ? null : sets,
                'reps': isCardio ? null : reps,
                'durationSec': isCardio ? durationSec : null,
                'weightKg': isCardio ? null : weightKg,
              }),
              child: const Text('Tambahkan ke program'),
            ),
          ),
        ],
      ),
    );
  }
}
