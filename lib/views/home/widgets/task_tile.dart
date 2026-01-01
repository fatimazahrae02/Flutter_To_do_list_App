import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../controllers/task_controller.dart';
import '../../../models/task_model.dart';

class TaskTile extends StatelessWidget {
  final TaskModel task;
  const TaskTile({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.read<TaskController>();
    final cs = Theme.of(context).colorScheme;

    final due = task.dueDate;
    final now = DateTime.now();
    final isOverdue = due != null && !task.done && due.isBefore(now);
    final dueText = due == null ? null : DateFormat("dd/MM/yyyy HH:mm").format(due);

    return Material(
      elevation: 10,
      shadowColor: Colors.black.withOpacity(.10),
      color: Colors.white.withOpacity(.92),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => ctrl.toggleDone(task),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Checkbox-like
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => ctrl.toggleDone(task),
                child: Container(
                  height: 22,
                  width: 22,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: task.done
                          ? cs.primary.withOpacity(.65)
                          : Colors.black.withOpacity(.25),
                      width: 2,
                    ),
                    color: task.done ? cs.primary.withOpacity(.15) : Colors.transparent,
                  ),
                  child: task.done
                      ? Icon(Icons.check, size: 16, color: cs.primary)
                      : null,
                ),
              ),
              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title + chips
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              decoration: task.done ? TextDecoration.lineThrough : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _Chip(
                          text: task.priority.name.toUpperCase(),
                          bg: _priorityColor(task.priority).withOpacity(.12),
                          fg: _priorityColor(task.priority),
                        ),
                      ],
                    ),

                    if ((task.description ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        task.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.black.withOpacity(.65)),
                      ),
                    ],

                    // Reminder
                    if (dueText != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.notifications_active_rounded,
                            size: 18,
                            color: isOverdue ? Colors.red : Colors.black.withOpacity(.55),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            dueText,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: isOverdue ? Colors.red : Colors.black.withOpacity(.65),
                            ),
                          ),
                          if (isOverdue) ...[
                            const SizedBox(width: 8),
                            _Chip(
                              text: "OVERDUE",
                              bg: Colors.red.withOpacity(.10),
                              fg: Colors.red,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 10),

              // Delete
              IconButton(
                tooltip: "Delete",
                icon: const Icon(Icons.delete_outline),
                onPressed: () => ctrl.delete(task.id),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Color _priorityColor(dynamic priority) {
    final name = priority.toString().toLowerCase();
    if (name.contains('high')) return Colors.red;
    if (name.contains('medium')) return Colors.orange;
    return Colors.green;
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;

  const _Chip({required this.text, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withOpacity(.25)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          color: fg,
          letterSpacing: .4,
        ),
      ),
    );
  }
}
