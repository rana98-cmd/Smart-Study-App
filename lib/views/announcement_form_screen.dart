import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/announcement_controller.dart';
import '../models/announcement_model.dart';
import '../utils/app_constants.dart';
import '../utils/app_snackbar.dart';
import '../utils/validators.dart';
import 'widgets/common_widgets.dart';

/// Post a new announcement, or edit one when [existing] is given (teachers only).
class AnnouncementFormScreen extends StatefulWidget {
  final AnnouncementModel? existing;

  const AnnouncementFormScreen({super.key, this.existing});

  @override
  State<AnnouncementFormScreen> createState() => _AnnouncementFormScreenState();
}

class _AnnouncementFormScreenState extends State<AnnouncementFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  final AnnouncementController _controller = Get.find<AnnouncementController>();

  String _category = AppConstants.categoryGeneral;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    if (item != null) {
      _titleController.text = item.title;
      _messageController.text = item.message;
      _category = item.category;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final item = AnnouncementModel(
      id: widget.existing?.id,
      title: _titleController.text.trim(),
      message: _messageController.text.trim(),
      category: _category,
      createdAt: widget.existing?.createdAt,
    );

    final ok = await _controller.save(item);
    if (!ok || !mounted) return;

    Navigator.of(context).pop();
    AppSnackbar.success(
      _isEditing ? 'Announcement updated. Students notified.' : 'Announcement posted. Students notified.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Announcement' : 'New Announcement')),
      body: ConstrainedBody(
        maxWidth: 700,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.announcementCategories.map((category) {
                  final color = announcementColor(category);
                  return ChoiceChip(
                    label: Text(category),
                    selected: _category == category,
                    selectedColor: color.withValues(alpha: 0.2),
                    onSelected: (_) => setState(() => _category = category),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g. Mid-term results are out',
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => Validators.maxLength(v, 'Title', 80),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _messageController,
                minLines: 4,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Message',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (v) => Validators.maxLength(v, 'Message', 1000),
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
                      : const Icon(Icons.send),
                  label: Text(_isEditing ? 'Update & Notify' : 'Post & Notify Students'),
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
