import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class WeeklyCalendar extends StatelessWidget {
  final DateTime selectedDate;
  final Set<int> activeWeekdays;
  final Set<DateTime> completedDates;
  final ValueChanged<DateTime> onDateSelected;

  const WeeklyCalendar({
    super.key,
    required this.selectedDate,
    required this.activeWeekdays,
    required this.completedDates,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final startOfWeek = today.subtract(Duration(days: today.weekday - 1));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: wireframeCardDecoration(radius: 10),
      child: Row(
        children: List.generate(7, (i) {
          final date = startOfWeek.add(Duration(days: i));
          final isToday = _sameDay(date, today);
          final isActive = activeWeekdays.contains(date.weekday);
          final isCompleted = completedDates.any((d) => _sameDay(d, date));

          return Expanded(
            child: GestureDetector(
              onTap: () => onDateSelected(date),
              behavior: HitTestBehavior.opaque,
              child: Column(
                children: [
                  Text(
                    dayNamesShort[i],
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.muted,
                      fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isToday ? AppColors.primary : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${date.day}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isToday ? Colors.white : AppColors.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (isCompleted)
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    )
                  else if (isActive)
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    )
                  else
                    const SizedBox(height: 5),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
