import 'package:flutter/material.dart';

import '../services/database_helper.dart';
import '../models/subject.dart';

class AddEditSubjectScreen extends StatefulWidget {
  final Subject? subject; // null = naya subject, warna edit

  const AddEditSubjectScreen({super.key, this.subject});

  @override
  State<AddEditSubjectScreen> createState() => _AddEditSubjectScreenState();
}

class _AddEditSubjectScreenState extends State<AddEditSubjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  int selectedColor = 0;
  bool isSaving = false;

  bool get isEditing => widget.subject != null;

  @override
  void initState() {
    super.initState();
    // Edit ho raha hai to purana naam aur rang bhar do
    if (isEditing) {
      nameController.text = widget.subject!.name;
      selectedColor = widget.subject!.colorIndex;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> saveSubject() async {
    // Form ghalat hai to ruk jao (validator error dikhayega)
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    final subject = Subject(
      id: widget.subject?.id,
      name: nameController.text.trim(),
      colorIndex: selectedColor,
    );

    if (isEditing) {
      await DatabaseHelper.updateSubject(subject); // UPDATE
    } else {
      await DatabaseHelper.insertSubject(subject); // CREATE
    }

    if (!mounted) return;
    Navigator.pop(context, true); // true = kuch save hua
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Subject' : 'Add Subject'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Subject name',
                  hintText: 'e.g. Computer Networks',
                  prefixIcon: Icon(Icons.book),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a subject name';
                  }
                  if (value.trim().length > 30) {
                    return 'Name is too long (max 30 letters)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Choose a color',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Rang chunne ke gol buttons
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: List.generate(subjectColors.length, (index) {
                  final bool isSelected = index == selectedColor;
                  return GestureDetector(
                    onTap: () => setState(() => selectedColor = index),
                    child: CircleAvatar(
                      radius: 24,
                      backgroundColor: subjectColors[index],
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: isSaving ? null : saveSubject,
                  icon: const Icon(Icons.save),
                  label: Text(
                    isEditing ? 'Update Subject' : 'Save Subject',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
