import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/workout_program/workout_program_cubit.dart';
import '../../models/workout_program.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fit_schedule_app_bar.dart';
import 'add_program_page.dart';
import 'program_detail_page.dart';

class ProgramListPage extends StatelessWidget {
  final bool embedded;

  const ProgramListPage({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: embedded
          ? const FitScheduleAppBar(title: 'Program')
          : AppBar(title: const Text('Program Workout')),
      body: Stack(
        children: [
          BlocBuilder<WorkoutProgramCubit, WorkoutProgramState>(
            builder: (context, state) {
              if (state is WorkoutProgramLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is WorkoutProgramError) {
                return Center(child: Text('Error: ${state.message}'));
              }
              if (state is! WorkoutProgramLoaded || state.programs.isEmpty) {
                return _buildEmpty(context);
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                itemCount: state.programs.length,
                itemBuilder: (context, index) {
                  final program = state.programs[index];
                  return _ProgramTile(
                    program: program,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProgramDetailPage(program: program),
                      ),
                    ),
                    onDelete: () => _confirmDelete(context, program),
                  );
                },
              );
            },
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton(
              onPressed: () => _openAddProgram(context),
              child: const Icon(Icons.add),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📋', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              'Mulai perjalananmu!',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Buat program workout pertamamu sekarang.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _openAddProgram(context),
              child: const Text('+ Buat program'),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddProgram(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddProgramPage()),
    );
  }

  void _confirmDelete(BuildContext context, WorkoutProgram program) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Program'),
        content: Text('Yakin ingin menghapus "${program.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              context.read<WorkoutProgramCubit>().deleteProgram(program.id);
              Navigator.pop(ctx);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _ProgramTile extends StatelessWidget {
  final WorkoutProgram program;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ProgramTile({
    required this.program,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: wireframeCardDecoration(radius: 10),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.badgeTodayBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.fitness_center, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(program.name, style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    formatActiveDays(program.activeDays),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.muted, size: 20),
              onPressed: onDelete,
            ),
            const Icon(Icons.chevron_right, color: AppColors.muted, size: 20),
          ],
        ),
      ),
    );
  }
}
