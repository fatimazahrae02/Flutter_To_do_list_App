import 'package:flutter/material.dart';
import '../../../models/task_model.dart';

class StatsHeader extends StatelessWidget {
  final List<TaskModel> tasks;
  const StatsHeader({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;
    final done = tasks.where((t) => t.done).length;
    final active = total - done;
    final progress = total == 0 ? 0.0 : (done / total);

    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              "Overview",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            Text(
              total == 0 ? "No tasks" : "${(progress * 100).round()}% done",
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.black.withOpacity(.55),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Progress bar
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: cs.primary.withOpacity(.12),
          ),
        ),

        const SizedBox(height: 14),

        // Cards
        LayoutBuilder(
          builder: (context, c) {
            final isNarrow = c.maxWidth < 520;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _StatCard(
                  width: isNarrow ? c.maxWidth : (c.maxWidth - 12) / 2,
                  title: "Total",
                  value: "$total",
                  icon: Icons.list_alt_rounded,
                  tint: cs.primary,
                ),
                _StatCard(
                  width: isNarrow ? c.maxWidth : (c.maxWidth - 12) / 2,
                  title: "Done",
                  value: "$done",
                  icon: Icons.check_circle_rounded,
                  tint: Colors.green,
                ),
                _StatCard(
                  width: isNarrow ? c.maxWidth : (c.maxWidth - 12) / 2,
                  title: "Active",
                  value: "$active",
                  icon: Icons.pending_actions_rounded,
                  tint: Colors.orange,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final double width;
  final String title;
  final String value;
  final IconData icon;
  final Color tint;

  const _StatCard({
    required this.width,
    required this.title,
    required this.value,
    required this.icon,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.black.withOpacity(.04),
        border: Border.all(color: Colors.black.withOpacity(.06)),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: tint.withOpacity(.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: tint),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.black.withOpacity(.55),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
