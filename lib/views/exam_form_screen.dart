import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/exam_controller.dart';
import '../models/exam_model.dart';
import '../utils/app_date_utils.dart';
import '../utils/app_snackbar.dart';
import '../utils/validators.dart';
import 'widgets/common_widgets.dart';

/// Add an exam, or edit one when [existing] is given (teachers only).
class ExamFormScreen extends StatefulWidget {
  final ExamModel? existing;

  const ExamFormScreen({super.key, this.existing});

  @override
  State<ExamFormScreen> createState() => _ExamFormScreenState();
}

class _ExamFormScreenState extends State<ExamFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _roomController = TextEditingController();
  final _notesController = TextEditingController();
  final ExamController _controller = Get.find<ExamController>();

  DateTime? _date;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    if (item != null) {
      _subjectController.text = item.subject;
      _roomController.text = item.room;
      _notesController.text = item.notes;
      _date = item.date;
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _roomController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = DateTime(now.year - 1);
    final last = DateTime(now.year + 2);
    var initial = _date ?? now.add(const Duration(days: 14));
    if (initial.isBefore(first) || initial.isAfter(last)) initial = now;

    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: _date != null
          ? TimeOfDay.fromDateTime(_date!)
          : const TimeOfDay(hour: 9, minute: 0),
    );
    if (time == null) return;

    setState(() {
      _date = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_date == null) {
      AppSnackbar.error('Please choose the exam date and time');
      return;
    }

    final item = ExamModel(
      id: widget.existing?.id,
      subject: _subjectController.text.trim(),
      date: _date!,
      room: _roomController.text.trim(),
      notes: _notesController.text.trim(),
    );

    final ok = await _controller.save(item);
    if (!ok || !mounted) return;

    Navigator.of(context).pop();
    AppSnackbar.success(
      _isEditing ? 'Exam updated. Students notified.' : 'Exam added. Students notified.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Exam' : 'Add Exam')),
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
                  hintText: 'e.g. Operating Systems (Final)',
                  prefixIcon: Icon(Icons.book_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => Validators.maxLength(v, 'Subject', 60),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.event),
                label: Text(
                  _date == null ? 'Choose date and time' : AppDateUtils.dateTime(_date!),
                ),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _roomController,
                decoration: const InputDecoration(
                  labelText: 'Room / Hall (optional)',
                  hintText: 'e.g. Exam Hall A',
                  prefixIcon: Icon(Icons.meeting_room_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Syllabus / notes (optional)',
                  hintText: 'e.g. Chapters 1-5, bring calculator',
                  alignLabelWithHint: true,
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
