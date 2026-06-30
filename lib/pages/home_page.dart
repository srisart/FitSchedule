import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/workout_log/workout_log_cubit.dart';
import '../cubit/workout_program/workout_program_cubit.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import '../widgets/section_title.dart';
import '../widgets/streak_chip.dart';
import '../widgets/weekly_calendar.dart';
import '../widgets/workout_card.dart';
import 'log/active_workout_page.dart';
import 'log/history_page.dart';
import 'program/program_detail_page.dart';
import 'program/program_list_page.dart';
import 'stats/stats_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _navIndex = 0;
  DateTime _selectedDate = DateTime.now();
  int _streak = 0;

  @override
  void initState() {
    super.initState();
    _loadStreak();
  }

  Future<void> _loadStreak() async {
    if (!mounted) return;
    final logCubit = context.read<WorkoutLogCubit>();
    final streak = await logCubit.fetchStreak();
    if (mounted) setState(() => _streak = streak);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _navIndex,
        children: [
          _buildHomeTab(),
          const ProgramListPage(embedded: true),
          const HistoryPage(embedded: true),
          const StatsPage(embedded: true),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
        ),
        child: BottomNavigationBar(
          currentIndex: _navIndex,
          onTap: (i) => setState(() => _navIndex = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.assignment_outlined), activeIcon: Icon(Icons.assignment), label: 'Program'),
            BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
            BottomNavigationBarItem(icon: Icon(Icons.bar_chart_outlined), activeIcon: Icon(Icons.bar_chart), label: 'Statistik'),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeTab() {
    return ColoredBox(
      color: AppColors.background,
      child: RefreshIndicator(
        onRefresh: () async {
          if (!mounted) return;
          final programCubit = context.read<WorkoutProgramCubit>();
          final logCubit = context.read<WorkoutLogCubit>();
          await programCubit.loadPrograms();
          await logCubit.loadTodayLogs();
          await _loadStreak();
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              title: const Text(
                'FitSchedule',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 18,
                ),
              ),
              actions: [
                IconButton(
                  icon: Icon(Icons.notifications_outlined, color: Colors.white.withValues(alpha: 0.9)),
                  onPressed: () {},
                ),
                IconButton(
                  icon: Icon(Icons.account_circle_outlined, color: Colors.white.withValues(alpha: 0.9)),
                  onPressed: () {},
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BlocBuilder<WorkoutProgramCubit, WorkoutProgramState>(
                      builder: (context, programState) {
                        final activeDays = programState is WorkoutProgramLoaded
                            ? programState.programs.expand((p) => p.activeDays).toSet()
                            : <int>{};

                        return BlocBuilder<WorkoutLogCubit, WorkoutLogState>(
                          builder: (context, logState) {
                            final completedDates = logState is WorkoutLogLoaded
                                ? logState.logs
                                    .where((l) => l.completed)
                                    .map((l) => DateTime(l.date.year, l.date.month, l.date.day))
                                    .toSet()
                                : <DateTime>{};

                            return WeeklyCalendar(
                              selectedDate: _selectedDate,
                              activeWeekdays: activeDays,
                              completedDates: completedDates,
                              onDateSelected: (date) {
                                setState(() {
                                  _selectedDate = date;
                                  _navIndex = 2;
                                });
                                context.read<WorkoutLogCubit>().loadLogsForDate(date);
                              },
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    const SectionTitle('Workout hari ini'),
                    _buildTodayWorkouts(),
                    if (_streak > 0) ...[
                      const SizedBox(height: 12),
                      StreakChip(streak: _streak),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayWorkouts() {
    return BlocBuilder<WorkoutProgramCubit, WorkoutProgramState>(
      builder: (context, programState) {
        if (programState is WorkoutProgramLoading) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (programState is WorkoutProgramError) {
          return Text('Error: ${programState.message}');
        }
        if (programState is! WorkoutProgramLoaded) {
          return const SizedBox.shrink();
        }

        final todayPrograms = context.read<WorkoutProgramCubit>().getTodayPrograms();

        if (todayPrograms.isEmpty) {
          return _buildEmptyState();
        }

        return BlocBuilder<WorkoutLogCubit, WorkoutLogState>(
          builder: (context, logState) {
            final logs = logState is WorkoutLogLoaded ? logState.logs : [];

            return FutureBuilder<List<_ProgramMeta>>(
              future: _loadProgramMeta(todayPrograms.map((p) => p.id).toList()),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final metaMap = {for (final m in snapshot.data!) m.programId: m};

                return Column(
                  children: todayPrograms.map((program) {
                    final log = logs.where((l) => l.programId == program.id).firstOrNull;
                    final meta = metaMap[program.id];
                    final isCompleted = log?.completed == true;
                    final inProgress = log != null && !log.completed;

                    final exerciseCount = meta?.exerciseCount ?? 0;

                    return WorkoutCard(
                      program: program,
                      exerciseCount: exerciseCount,
                      estimatedMinutes: meta?.estimatedMinutes ?? 30,
                      isCompleted: isCompleted,
                      inProgress: inProgress,
                      onStart: () async {
                        if (exerciseCount == 0) return;
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ActiveWorkoutPage(program: program),
                          ),
                        );
                        if (context.mounted) {
                          context.read<WorkoutLogCubit>().loadTodayLogs();
                          _loadStreak();
                        }
                      },
                      onAddExercises: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProgramDetailPage(program: program),
                          ),
                        );
                      },
                      onViewHistory: () {
                        setState(() => _navIndex = 2);
                        context.read<WorkoutLogCubit>().loadAllLogs();
                      },
                    );
                  }).toList(),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Column(
        children: [
          const Text('🛋️', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 12),
          Text(
            'Hari ini hari istirahat!',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Nikmati pemulihan penuh.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => setState(() => _navIndex = 1),
            child: const Text('Lihat semua program'),
          ),
        ],
      ),
    );
  }

  Future<List<_ProgramMeta>> _loadProgramMeta(List<String> programIds) async {
    final db = DatabaseService();
    final results = <_ProgramMeta>[];
    for (final id in programIds) {
      final count = await db.getProgramExerciseCount(id);
      final exercises = await db.getProgramExercises(id);
      var minutes = 0;
      for (final e in exercises) {
        if (e['type'] == 'cardio') {
          minutes += ((e['duration_sec'] as int?) ?? 600) ~/ 60;
        } else {
          minutes += ((e['sets'] as int?) ?? 3) * 2;
        }
      }
      results.add(_ProgramMeta(
        programId: id,
        exerciseCount: count,
        estimatedMinutes: minutes > 0 ? minutes : 30,
      ));
    }
    return results;
  }
}

class _ProgramMeta {
  final String programId;
  final int exerciseCount;
  final int estimatedMinutes;

  _ProgramMeta({
    required this.programId,
    required this.exerciseCount,
    required this.estimatedMinutes,
  });
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    if (it.moveNext()) return it.current;
    return null;
  }
}
