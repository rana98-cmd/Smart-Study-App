import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/schedule_controller.dart';
import '../models/class_schedule_model.dart';
import '../utils/app_date_utils.dart';
import '../utils/app_snackbar.dart';
import '../utils/validators.dart';
import 'widgets/common_widgets.dart';

/// Add a class to the timetable, or edit one when [existing] is given (teachers only).
class ScheduleFormScreen extends StatefulWidget {
  final ClassScheduleModel? existing;
  final int initialDay;

  const ScheduleFormScreen({super.key, this.existing, this.initialDay = 1});

  @override
  State<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends State<ScheduleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _roomController = TextEditingController();
  final _teacherController = TextEditingController();
  final ScheduleController _controller = Get.find<ScheduleController>();

  late int _day;
  TimeOfDay _start = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 10, minute: 30);

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _day = widget.initialDay;
    final item = widget.existing;
    if (item != null) {
      _subjectController.text = item.subject;
      _roomController.text = item.room;
      _teacherController.text = item.teacher;
      _day = item.day;
      _start = _parse(item.startTime);
      _end = _parse(item.endTime);
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _roomController.dispose();
    _teacherController.dispose();
    super.dispose();
  }

  TimeOfDay _parse(String hhmm) {
    final parts = hhmm.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts.first) ?? 9,
      minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
    );
  }

  String _toHhmm(TimeOfDay t) => AppDateUtils.toHhmm(t.hour, t.minute);

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = picked;
      } else {
        _end = picked;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_toHhmm(_end).compareTo(_toHhmm(_start)) <= 0) {
      AppSnackbar.error('End time must be after start time');
      return;
    }

    final item = ClassScheduleModel(
      id: widget.existing?.id,
      subject: _subjectController.text.trim(),
      day: _day,
      startTime: _toHhmm(_start),
      endTime: _toHhmm(_end),
      room: _roomController.text.trim(),
      teacher: _teacherController.text.trim(),
    );

    final ok = await _controller.save(item);
    if (!ok || !mounted) return;

    Navigator.of(context).pop();
    AppSnackbar.success(
      _isEditing ? 'Class updated. Students notified.' : 'Class added. Students notified.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Class' : 'Add Class')),
      body: ConstrainedBody(
        maxWidth: 700,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _subjectController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  hintText: 'e.g. Data Structures',
                  prefixIcon: Icon(Icons.book_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => Validators.maxLength(v, 'Subject', 50),
              ),
              const SizedBox(height: 20),
              const Text('Day', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (int day = 1; day <= 7; day++)
                    ChoiceChip(
                      label: Text(AppDateUtils.shortDay(day)),
                      selected: _day == day,
                      onSelected: (_) => setState(() => _day = day),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickTime(true),
                      icon: const Icon(Icons.play_circle_outline),
                      label: Text('Start ${AppDateUtils.hhmmTo12h(_toHhmm(_start))}'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickTime(false),
                      icon: const Icon(Icons.stop_circle_outlined),
                      label: Text('End ${AppDateUtils.hhmmTo12h(_toHhmm(_end))}'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _roomController,
                decoration: const InputDecoration(
                  labelText: 'Room (optional)',
                  hintText: 'e.g. Lab 3',
                  prefixIcon: Icon(Icons.meeting_room_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _teacherController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Teacher (optional)',
                  hintText: 'e.g. Ali Sher Kashif',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 28),
              Obx(
                () => FilledButton.icon(
                  onPressed: _controller.isSaving.value ? null : _save,
                  icon: _controller.isSaving.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save),
                  label: Text(_isEditing ? 'Update & Notify' : 'Save & Notify Students'),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
