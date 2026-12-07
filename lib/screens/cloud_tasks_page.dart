import 'package:flutter/material.dart';

import '../services/cloud_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/edit_value_dialog.dart';
import '../widgets/section_card.dart';

class CloudTasksPage extends StatefulWidget {
  const CloudTasksPage({super.key});

  @override
  State<CloudTasksPage> createState() => _CloudTasksPageState();
}

class _CloudTasksPageState extends State<CloudTasksPage> {
  bool _syncing = false;

  Future<void> _add() async {
    final title = await showEditValueDialog(
      context,
      title: 'New task',
      hint: 'What do you need to do?',
    );
    if (title != null && title.trim().isNotEmpty) {
      await AppState.instance.addTask(title);
    }
  }

  Future<void> _sync() async {
    final state = AppState.instance;
    if (state.tasks.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Add a task first.')));
      return;
    }
    setState(() => _syncing = true);
    try {
      final result = await CloudService.syncTasks(state.tasks);
      await state.markAllSynced();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: result.isFirebase ? Colors.green.shade700 : Colors.orange.shade800,
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Sync failed: $e')));
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cloud Tasks')),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        backgroundColor: AppColors.maroon,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final tasks = AppState.instance.tasks;
          return Column(
            children: [
              Expanded(
                child: tasks.isEmpty
                    ? const Center(
                        child: Text('No tasks yet. Tap + to add one.',
                            style: TextStyle(color: AppColors.subtext)),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        children: [
                          for (final t in tasks) ...[
                            SectionCard(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Checkbox(
                                  value: t.done,
                                  activeColor: AppColors.maroon,
                                  onChanged: (_) =>
                                      AppState.instance.toggleTask(t),
                                ),
                                title: Text(
                                  t.title,
                                  style: TextStyle(
                                    fontSize: 18,
                                    decoration: t.done
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                subtitle: Row(
                                  children: [
                                    Icon(
                                      t.synced
                                          ? Icons.cloud_done
                                          : Icons.cloud_off,
                                      size: 16,
                                      color: t.synced
                                          ? Colors.green
                                          : AppColors.outline,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(t.synced ? 'Synced' : 'Not synced'),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () =>
                                      AppState.instance.deleteTask(t),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: FilledButton.icon(
                    onPressed: _syncing ? null : _sync,
                    icon: _syncing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.cloud_upload),
                    label: Text(_syncing ? 'Syncing...' : 'Sync to Cloud'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
