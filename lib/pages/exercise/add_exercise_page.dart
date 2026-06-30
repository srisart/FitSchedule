import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../cubit/exercise/exercise_cubit.dart';
import '../../models/exercise.dart';
import '../../theme/app_theme.dart';

class AddExercisePage extends StatefulWidget {
  const AddExercisePage({super.key});

  @override
  State<AddExercisePage> createState() => _AddExercisePageState();
}

class _AddExercisePageState extends State<AddExercisePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _muscleGroup = 'chest';
  String _type = 'strength';

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Latihan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Latihan',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Grup Otot', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: muscleGroupLabels.entries.map((e) {
                return ChoiceChip(
                  label: Text(e.value),
                  selected: _muscleGroup == e.key,
                  onSelected: (_) => setState(() => _muscleGroup = e.key),
                  selectedColor: AppColors.primary.withValues(alpha: 0.2),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Tipe', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'strength', label: Text('Strength')),
                ButtonSegment(value: 'cardio', label: Text('Cardio')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: _save,
              child: const Text('Simpan Latihan'),
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final exercise = Exercise(
      id: const Uuid().v4(),
      name: _nameController.text.trim(),
      muscleGroup: _muscleGroup,
      type: _type,
      isCustom: true,
    );

    context.read<ExerciseCubit>().addExercise(exercise);
    Navigator.pop(context);
  }
}
