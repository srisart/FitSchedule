import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubit/exercise/exercise_cubit.dart';
import 'cubit/stats/stats_cubit.dart';
import 'cubit/workout_log/workout_log_cubit.dart';
import 'cubit/workout_program/workout_program_cubit.dart';
import 'pages/home_page.dart';
import 'services/database_init.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDatabaseFactory();
  await NotificationService.init();
  runApp(const FitScheduleApp());
}

class FitScheduleApp extends StatelessWidget {
  const FitScheduleApp({super.key});

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService();

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => WorkoutProgramCubit(db)..loadPrograms()),
        BlocProvider(create: (_) => WorkoutLogCubit(db)..loadTodayLogs()),
        BlocProvider(create: (_) => ExerciseCubit(db)),
        BlocProvider(create: (_) => StatsCubit(db)),
      ],
      child: MaterialApp(
        title: 'FitSchedule',
        theme: buildAppTheme(),
        home: const HomePage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
