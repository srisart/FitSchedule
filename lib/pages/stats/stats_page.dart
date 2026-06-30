import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/stats/stats_cubit.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fit_schedule_app_bar.dart';
import '../../widgets/stat_card.dart';

class StatsPage extends StatefulWidget {
  final bool embedded;

  const StatsPage({super.key, this.embedded = false});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  StatsPeriod _period = StatsPeriod.month;

  @override
  void initState() {
    super.initState();
    context.read<StatsCubit>().loadStats(period: _period);
  }

  void _changePeriod(StatsPeriod period) {
    setState(() => _period = period);
    context.read<StatsCubit>().loadStats(period: period);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.embedded
          ? const FitScheduleAppBar(title: 'Statistik')
          : AppBar(title: const Text('Statistik')),
      body: BlocBuilder<StatsCubit, StatsState>(
        builder: (context, state) {
          if (state is StatsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is StatsError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          if (state is! StatsLoaded) {
            return const SizedBox.shrink();
          }

          final todayIndex = DateTime.now().weekday - 1;
          final maxFreq = state.weeklyFrequency.isEmpty
              ? 1
              : state.weeklyFrequency.reduce((a, b) => a > b ? a : b);

          return RefreshIndicator(
            onRefresh: () => context.read<StatsCubit>().loadStats(period: _period),
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _PeriodTabs(period: _period, onChanged: _changePeriod),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.15,
                  children: [
                    StatCard(
                      emoji: '🔥',
                      value: '${state.streak}',
                      label: 'Streak hari',
                      iconColor: AppColors.streakIcon,
                    ),
                    StatCard(
                      emoji: '⏱',
                      value: '${state.totalMinutes}',
                      label: 'Total menit',
                      iconColor: AppColors.primary,
                    ),
                    StatCard(
                      emoji: '💪',
                      value: '${state.totalSessions}',
                      label: 'Sesi selesai',
                      iconColor: AppColors.success,
                    ),
                    StatCard(
                      emoji: '🔥',
                      value: formatCalories(state.totalCalories),
                      label: 'Kalori',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _MiniChartCard(
                  title: 'Frekuensi latihan (minggu ini)',
                  child: Column(
                    children: [
                      SizedBox(
                        height: 80,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: List.generate(7, (i) {
                            final count = state.weeklyFrequency[i];
                            final heightFactor = maxFreq > 0 ? count / maxFreq : 0.0;
                            final isToday = i == todayIndex;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 2),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  height: count == 0 ? 0 : 80 * heightFactor,
                                  decoration: BoxDecoration(
                                    color: isToday ? AppColors.primary : AppColors.barLight,
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: List.generate(
                          7,
                          (i) => Expanded(
                            child: Text(
                              dayNamesShort[i],
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                _MiniChartCard(
                  title: 'Grup otot terfokus',
                  child: state.muscleGroupStats.isEmpty
                      ? const Text('Belum ada data latihan', style: TextStyle(fontSize: 12, color: AppColors.muted))
                      : Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: state.muscleGroupStats.map((stat) {
                            final group = stat['muscle_group'] as String;
                            final count = stat['count'] as int;
                            final total = state.muscleGroupStats.fold<int>(
                              0,
                              (s, e) => s + (e['count'] as int),
                            );
                            final pct = total > 0 ? (count / total * 100).round() : 0;
                            final style = muscleGroupChipStyles[group] ?? muscleGroupChipStyles['core']!;

                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: style.bg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${muscleGroupLabels[group] ?? group} $pct%',
                                style: TextStyle(fontSize: 11, color: style.fg, fontWeight: FontWeight.w500),
                              ),
                            );
                          }).toList(),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PeriodTabs extends StatelessWidget {
  final StatsPeriod period;
  final ValueChanged<StatsPeriod> onChanged;

  const _PeriodTabs({required this.period, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          _tab('Minggu ini', StatsPeriod.week),
          _tab('Bulan ini', StatsPeriod.month),
          _tab('Semua', StatsPeriod.allTime),
        ],
      ),
    );
  }

  Widget _tab(String label, StatsPeriod value) {
    final selected = period == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            boxShadow: selected
                ? [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 3, offset: const Offset(0, 1))]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: selected ? AppColors.primary : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniChartCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _MiniChartCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: wireframeCardDecoration(radius: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
