import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/task_controller.dart';
import '../../core/routes/app_router.dart';
import '../../models/task_model.dart';
import 'widgets/add_task_sheet.dart';
import 'widgets/task_tile.dart';
import 'widgets/stats_header.dart';

enum TaskFilter { all, active, done }

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _searchC = TextEditingController();
  TaskFilter _filter = TaskFilter.all;

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  void _openAddTaskSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => const AddTaskSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskCtrl = context.read<TaskController>();
    final authCtrl = context.read<AuthController>();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Tasks"),
        actions: [
          IconButton(
            tooltip: "Settings",
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, AppRouter.settings),
          ),
          IconButton(
            tooltip: "Logout",
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authCtrl.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, AppRouter.login);
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        tooltip: "Add task",
        onPressed: _openAddTaskSheet,
        icon: const Icon(Icons.add),
        label: const Text("New task"),
      ),
      body: Stack(
        children: [
          // Background (soft)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  cs.primary.withOpacity(.08),
                  cs.secondary.withOpacity(.06),
                  Theme.of(context).scaffoldBackgroundColor,
                ],
              ),
            ),
          ),

          StreamBuilder<List<TaskModel>>(
            stream: taskCtrl.watchTasks(),
            builder: (context, snap) {
              // ✅ plus joli qu’un spinner au milieu
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(child: Text("Error: ${snap.error}"));
              }

              final tasks = snap.data ?? [];

              // Filter + search
              final query = _searchC.text.trim().toLowerCase();
              final filtered = tasks.where((t) {
                final inSearch = query.isEmpty
                    ? true
                    : (t.title.toLowerCase().contains(query) ||
                        (t.description ?? '').toLowerCase().contains(query));

                final inFilter = switch (_filter) {
                  TaskFilter.all => true,
                  TaskFilter.active => !t.done, // ✅ ici
                  TaskFilter.done => t.done,     // ✅ ici
                };

                return inSearch && inFilter;
              }).toList();

              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
                    children: [
                      _SearchBar(
                        controller: _searchC,
                        onChanged: (_) => setState(() {}),
                        onClear: () {
                          _searchC.clear();
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 12),

                      _FilterChips(
                        value: _filter,
                        onChanged: (v) => setState(() => _filter = v),
                      ),
                      const SizedBox(height: 12),

                      _CardShell(child: StatsHeader(tasks: tasks)),
                      const SizedBox(height: 12),

                      if (tasks.isEmpty)
                        _EmptyState(
                          title: "No tasks yet",
                          subtitle: "Create your first task and stay organized ✨",
                          buttonText: "Create a task",
                          onPressed: _openAddTaskSheet,
                        )
                      else if (filtered.isEmpty)
                        _EmptyState(
                          title: "No results",
                          subtitle: "Try another keyword or change the filter.",
                          buttonText: "Reset",
                          onPressed: () {
                            _searchC.clear();
                            setState(() => _filter = TaskFilter.all);
                          },
                        )
                      else
                        Column(
                          children: [
                            _SectionTitle(
                              title: "Tasks",
                              trailing: Text(
                                "${filtered.length} item(s)",
                                style: TextStyle(
                                  color: Colors.black.withOpacity(.55),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, i) =>
                                  TaskTile(task: filtered[i]),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/* ================= UI PARTS ================= */

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: "Search tasks...",
        prefixIcon: const Icon(Icons.search),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: "Clear",
                onPressed: onClear,
                icon: const Icon(Icons.close),
              ),
        filled: true,
        fillColor: Colors.white.withOpacity(.90),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  final TaskFilter value;
  final ValueChanged<TaskFilter> onChanged;

  const _FilterChips({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: const Text("All"),
          selected: value == TaskFilter.all,
          onSelected: (_) => onChanged(TaskFilter.all),
        ),
        ChoiceChip(
          label: const Text("Active"),
          selected: value == TaskFilter.active,
          onSelected: (_) => onChanged(TaskFilter.active),
        ),
        ChoiceChip(
          label: const Text("Done"),
          selected: value == TaskFilter.done,
          onSelected: (_) => onChanged(TaskFilter.done),
        ),
      ],
    );
  }
}

class _CardShell extends StatelessWidget {
  final Widget child;
  const _CardShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 10,
      shadowColor: Colors.black.withOpacity(.10),
      color: Colors.white.withOpacity(.92),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: child,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const _SectionTitle({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const Spacer(),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback onPressed;

  const _EmptyState({
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return _CardShell(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Column(
          children: [
            Container(
              height: 56,
              width: 56,
              decoration: BoxDecoration(
                color: cs.primary.withOpacity(.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.inbox_rounded, color: cs.primary, size: 30),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black.withOpacity(.60)),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 46,
              child: ElevatedButton.icon(
                onPressed: onPressed,
                icon: const Icon(Icons.add),
                label: Text(buttonText),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
