import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../state/habit_state.dart';
import '../utils/validators.dart';
import '../widgets/soft_card.dart';

class HabitFormPage extends StatefulWidget {
  const HabitFormPage({super.key, this.habit});

  /// null = tambah kebiasaan baru, terisi = ubah kebiasaan.
  final Habit? habit;

  @override
  State<HabitFormPage> createState() => _HabitFormPageState();
}

class _HabitFormPageState extends State<HabitFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late int _weeklyTarget;
  String? _reminderTime;

  bool get _isEdit => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _weeklyTarget = habit?.weeklyTarget ?? 5;
    _reminderTime = habit?.reminderTime;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  TimeOfDay _initialTime() {
    final raw = _reminderTime;
    if (raw != null) {
      final parts = raw.split(':');
      if (parts.length == 2) {
        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);
        if (hour != null && minute != null) {
          return TimeOfDay(hour: hour, minute: minute);
        }
      }
    }
    return const TimeOfDay(hour: 19, minute: 0);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _initialTime(),
    );
    if (picked == null || !mounted) return;
    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    setState(() => _reminderTime = '$hh:$mm');
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final state = context.read<HabitState>();
    final name = _nameController.text.trim();
    final existing = widget.habit;

    if (existing == null) {
      state.addHabit(
        name: name,
        weeklyTarget: _weeklyTarget,
        reminderTime: _reminderTime,
      );
    } else {
      state.updateHabit(
        existing.copyWith(
          name: name,
          weeklyTarget: _weeklyTarget,
          reminderTime: _reminderTime,
          clearReminder: _reminderTime == null,
        ),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Kebiasaan' : 'Kebiasaan Baru'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              TextFormField(
                key: const Key('habit_name'),
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama kebiasaan',
                  hintText: 'Contoh: Belajar 1 jam',
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
                validator: validateHabitName,
              ),
              const SizedBox(height: 20),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Target per minggu',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Berapa hari dalam seminggu?',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        for (var v = 1; v <= 7; v++)
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _weeklyTarget = v),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: v == _weeklyTarget
                                      ? scheme.primary
                                      : scheme.primary.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  '$v',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: v == _weeklyTarget
                                        ? scheme.onPrimary
                                        : scheme.primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SoftCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.alarm_rounded, color: scheme.primary),
                  ),
                  title: const Text(
                    'Pengingat',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(_reminderTime ?? 'Tidak ada'),
                  trailing: _reminderTime == null
                      ? const Icon(Icons.chevron_right_rounded)
                      : IconButton(
                          tooltip: 'Hapus pengingat',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(() => _reminderTime = null),
                        ),
                  onTap: _pickTime,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('habit_save'),
                  onPressed: _save,
                  child: const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}