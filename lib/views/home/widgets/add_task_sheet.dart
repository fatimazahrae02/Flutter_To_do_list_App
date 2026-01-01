import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../controllers/task_controller.dart';
import '../../../models/task_priority.dart';

class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({super.key});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _titleC = TextEditingController();
  final _descC = TextEditingController();
  TaskPriority _priority = TaskPriority.low;

  DateTime? _dueDateTime;

  @override
  void dispose() {
    _titleC.dispose();
    _descC.dispose();
    super.dispose();
  }

  Future<void> _pickReminder() async {
    // Date
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      initialDate: _dueDateTime ?? DateTime.now(),
    );
    if (date == null) return;

    // Time
    final time = await showTimePicker(
      context: context,
      initialTime: _dueDateTime == null
          ? TimeOfDay.now()
          : TimeOfDay.fromDateTime(_dueDateTime!),
    );
    if (time == null) return;

    setState(() {
      _dueDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.read<TaskController>();

    final cs = Theme.of(context).colorScheme;
    final formatted = _dueDateTime == null
        ? "No reminder"
        : DateFormat("dd/MM/yyyy • HH:mm").format(_dueDateTime!);

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // handle + title
          Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: cs.primary.withOpacity(.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.add_task_rounded, color: cs.primary),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  "New Task",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                tooltip: "Close",
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 10),

          TextField(
            controller: _titleC,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: "Title",
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.title_rounded),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _descC,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: "Description (optional)",
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<TaskPriority>(
            value: _priority,
            decoration: const InputDecoration(
              labelText: "Priority",
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.flag_rounded),
            ),
            items: TaskPriority.values
                .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
                .toList(),
            onChanged: (v) => setState(() => _priority = v ?? TaskPriority.low),
          ),
          const SizedBox(height: 12),

          // Reminder picker
          InkWell(
            onTap: _pickReminder,
            borderRadius: BorderRadius.circular(14),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: "Reminder (date & time)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notifications_active_rounded),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      formatted,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _dueDateTime == null
                            ? Colors.black.withOpacity(.55)
                            : Colors.black.withOpacity(.85),
                      ),
                    ),
                  ),
                  if (_dueDateTime != null)
                    IconButton(
                      tooltip: "Clear reminder",
                      onPressed: () => setState(() => _dueDateTime = null),
                      icon: const Icon(Icons.close),
                    ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () async {
                final title = _titleC.text.trim();
                if (title.isEmpty) return;

                await ctrl.addTask(
                  title: title,
                  description: _descC.text.trim().isEmpty ? null : _descC.text.trim(),
                  priority: _priority,
                  dueDate: _dueDateTime,
                );

                if (context.mounted) Navigator.pop(context);
              },
              child: const Text("Create task"),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
