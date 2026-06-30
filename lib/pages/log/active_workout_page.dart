import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../cubit/workout_log/workout_log_cubit.dart';
import '../../models/program_exercise.dart';
import '../../models/workout_log.dart';
import '../../models/workout_program.dart';
import '../../services/database_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fit_schedule_app_bar.dart';
import '../program/program_detail_page.dart';

class ActiveWorkoutPage extends StatefulWidget {
  final WorkoutProgram program;

  const ActiveWorkoutPage({super.key, required this.program});

  @override
  State<ActiveWorkoutPage> createState() => _ActiveWorkoutPageState();
}

class _ActiveWorkoutPageState extends State<ActiveWorkoutPage> {
  List<ProgramExercise> _exercises = [];
  int _currentIndex = 0;
  int _currentSet = 1;
  int _reps = 10;
  double _weight = 0;
  int _elapsedSeconds = 0;
  Timer? _timer;
  String? _logId;
  bool _loading = true;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _initWorkout();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_paused) setState(() => _elapsedSeconds++);
    });
  }

  Future<void> _initWorkout() async {
    final logCubit = context.read<WorkoutLogCubit>();
    final db = DatabaseService();
    final rows = await db.getProgramExercises(widget.program.id);
    final exercises = rows.map(ProgramExercise.fromMap).toList();

    if (exercises.isEmpty) {
      if (mounted) {
        setState(() {
          _exercises = [];
          _loading = false;
        });
      }
      return;
    }

    var existing = await logCubit.getLogForProgramToday(widget.program.id);

    if (existing == null) {
      final log = WorkoutLog(
        id: const Uuid().v4(),
        programId: widget.program.id,
        date: DateTime.now(),
        completed: false,
      );
      await logCubit.addLog(log);
      existing = log;
    }

    if (mounted) {
      setState(() {
        _exercises = exercises;
        _logId = existing!.id;
        _loading = false;
        _reps = exercises.first.reps ?? 10;
        _weight = exercises.first.weightKg ?? 0;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  ProgramExercise? get _current =>
      _exercises.isEmpty ? null : _exercises[_currentIndex];

  ProgramExercise? get _next =>
      _currentIndex + 1 < _exercises.length ? _exercises[_currentIndex + 1] : null;

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    if (_exercises.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: FitScheduleAppBar(
          title: widget.program.name,
          showBack: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('💪', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 16),
              Text(
                'Program belum memiliki latihan',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Tambahkan latihan ke program ini sebelum memulai workout.',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProgramDetailPage(program: widget.program),
                    ),
                  );
                },
                child: const Text('Tambah latihan'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      );
    }

    final current = _current!;
    final totalSets = current.sets ?? 1;
    final progress = (_currentIndex + (_currentSet / totalSets)) / _exercises.length;
    final isCardio = current.type == 'cardio';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: ColoredBox(
              color: AppColors.primary,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(Icons.close, color: Colors.white.withValues(alpha: 0.85)),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Text(
                          formatDuration(_elapsedSeconds),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            _paused ? Icons.play_arrow : Icons.pause,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                          onPressed: () => setState(() => _paused = !_paused),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: progress.clamp(0.0, 1.0),
                            backgroundColor: Colors.white.withValues(alpha: 0.3),
                            valueColor: const AlwaysStoppedAnimation(Colors.white),
                            minHeight: 5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_currentIndex + 1} dari ${_exercises.length} latihan',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  Text(
                    current.exerciseName ?? 'Latihan',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${muscleGroupLabels[current.muscleGroup ?? ''] ?? current.muscleGroup} · ${isCardio ? 'Cardio' : 'Strength'}',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  if (!isCardio) ...[
                    Text(
                      'Set $_currentSet dari $totalSets',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    _CounterRow(
                      value: '$_reps',
                      unit: 'reps',
                      onDecrement: () => setState(() => _reps = (_reps - 1).clamp(1, 99)),
                      onIncrement: () => setState(() => _reps = (_reps + 1).clamp(1, 99)),
                    ),
                    const SizedBox(height: 4),
                    const Text('repetisi', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                    const SizedBox(height: 16),
                    _CounterRow(
                      value: _weight.toStringAsFixed(0),
                      unit: 'kg',
                      onDecrement: () => setState(() => _weight = (_weight - 2.5).clamp(0, 500)),
                      onIncrement: () => setState(() => _weight = (_weight + 2.5).clamp(0, 500)),
                    ),
                    const SizedBox(height: 4),
                    const Text('berat', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                  ] else
                    Text(
                      'Durasi: ${((current.durationSec ?? 600) / 60).ceil()} menit',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _completeSet,
                    child: Text(isCardio ? 'Selesai latihan' : '✓ Set selesai'),
                  ),
                  if (_next != null) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 10),
                    const Text('Selanjutnya', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                    const SizedBox(height: 2),
                    Text(
                      _next!.exerciseName ?? '',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _completeSet() {
    final current = _current!;
    final totalSets = current.sets ?? 1;

    if (_currentSet < totalSets) {
      setState(() => _currentSet++);
      return;
    }

    if (_currentIndex + 1 < _exercises.length) {
      setState(() {
        _currentIndex++;
        _currentSet = 1;
        _reps = _exercises[_currentIndex].reps ?? 10;
        _weight = _exercises[_currentIndex].weightKg ?? 0;
      });
      return;
    }

    _finishWorkout();
  }

  Future<void> _finishWorkout() async {
    _timer?.cancel();
    final durationMin = (_elapsedSeconds / 60).ceil();
    final calories = durationMin * 8;

    final logCubit = context.read<WorkoutLogCubit>();
    final log = WorkoutLog(
      id: _logId!,
      programId: widget.program.id,
      date: DateTime.now(),
      durationMin: durationMin,
      calories: calories,
      completed: true,
    );

    await logCubit.updateLog(log);

    if (mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('🎉 Workout selesai!'),
          content: Text('Durasi: $durationMin menit\nKalori: ~$calories kcal'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: const Text('Selesai'),
            ),
          ],
        ),
      );
    }
  }
}

class _CounterRow extends StatelessWidget {
  final String value;
  final String unit;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _CounterRow({
    required this.value,
    required this.unit,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _CounterButton(icon: Icons.remove, onPressed: onDecrement),
        const SizedBox(width: 16),
        RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: AppColors.onSurface),
            children: [
              TextSpan(text: value),
              TextSpan(
                text: ' $unit',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        _CounterButton(icon: Icons.add, onPressed: onIncrement),
      ],
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _CounterButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      customBorder: const CircleBorder(),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primary, width: 1.5),
        ),
        child: Icon(icon, color: AppColors.primary, size: 18),
      ),
    );
  }
}
