import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/exercise/exercise_cubit.dart';
import '../../models/exercise.dart';
import '../../theme/app_theme.dart';
import 'add_exercise_page.dart';

class ExerciseListPage extends StatefulWidget {
  final void Function(Exercise)? onSelect;

  const ExerciseListPage({super.key, this.onSelect});

  @override
  State<ExerciseListPage> createState() => _ExerciseListPageState();
}

class _ExerciseListPageState extends State<ExerciseListPage> {
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    context.read<ExerciseCubit>().loadExercises();
  }

  @override
  Widget build(BuildContext context) {
    final isSelectMode = widget.onSelect != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isSelectMode ? 'Pilih Latihan' : 'Latihan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddExercisePage()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                _FilterChip(
                  label: 'Semua',
                  selected: _filter == 'all',
                  onTap: () => setState(() => _filter = 'all'),
                ),
                ...muscleGroupLabels.entries.map(
                  (e) => _FilterChip(
                    label: e.value,
                    selected: _filter == e.key,
                    onTap: () => setState(() => _filter = e.key),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<ExerciseCubit, ExerciseState>(
              builder: (context, state) {
                if (state is ExerciseLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is ExerciseError) {
                  return Center(child: Text('Error: ${state.message}'));
                }
                if (state is! ExerciseLoaded) {
                  return const SizedBox.shrink();
                }

                final exercises = _filter == 'all'
                    ? state.exercises
                    : state.exercises
                        .where((e) => e.muscleGroup == _filter)
                        .toList();

                if (exercises.isEmpty) {
                  return const Center(child: Text('Tidak ada latihan'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: exercises.length,
                  itemBuilder: (context, index) {
                    final exercise = exercises[index];
                    final color = muscleGroupColors[exercise.muscleGroup] ??
                        AppColors.primary;

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.15),
                        child: Icon(Icons.fitness_center, color: color, size: 20),
                      ),
                      title: Text(exercise.name),
                      subtitle: Text(
                        '${muscleGroupLabels[exercise.muscleGroup] ?? exercise.muscleGroup} · ${exercise.type == 'cardio' ? 'Cardio' : 'Strength'}',
                      ),
                      trailing: exercise.isCustom
                          ? IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => context
                                  .read<ExerciseCubit>()
                                  .deleteExercise(exercise.id),
                            )
                          : const Icon(Icons.chevron_right),
                      onTap: isSelectMode
                          ? () => widget.onSelect!(exercise)
                          : null,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary.withValues(alpha: 0.2),
        checkmarkColor: AppColors.primary,
      ),
    );
  }
}
