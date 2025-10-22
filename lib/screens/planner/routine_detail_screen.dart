import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/routine.dart';
import '../../services/routine_service.dart';
import 'add_routine_screen.dart';

class RoutineDetailScreen extends ConsumerWidget {
  final RoutineItem routine;

  const RoutineDetailScreen({super.key, required this.routine});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormat = DateFormat('MMM d, yyyy');
    final timeFormat = DateFormat('HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Routine Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddRoutineScreen(
                    selectedDate: routine.startTime,
                    existingRoutine: routine,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Routine'),
                  content: const Text('Are you sure you want to delete this routine?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await ref.read(routineServiceProvider).deleteRoutine(routine.id);
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    routine.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (routine.description != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      routine.description!,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Date'),
                  subtitle: Text(dateFormat.format(routine.startTime)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.access_time),
                  title: const Text('Time'),
                  subtitle: Text(
                    '${timeFormat.format(routine.startTime)} - ${timeFormat.format(routine.endTime)}',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.timelapse),
                  title: const Text('Duration'),
                  subtitle: Text('${routine.duration.inMinutes} minutes'),
                ),
                if (routine.category != null) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.category),
                    title: const Text('Category'),
                    subtitle: Text(routine.category!),
                  ),
                ],
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.priority_high),
                  title: const Text('Priority'),
                  subtitle: Text('Level ${routine.priority} / 5'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.repeat),
                  title: const Text('Recurrence'),
                  subtitle: Text(routine.recurrence.name.toUpperCase()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    routine.isCompleted
                        ? Icons.check_circle
                        : Icons.pending,
                    color: routine.isCompleted ? Colors.green : Colors.orange,
                  ),
                  title: const Text('Status'),
                  subtitle: Text(routine.status.name.toUpperCase()),
                ),
                if (routine.isOverdue) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.warning, color: Colors.red),
                    title: const Text('Overdue'),
                    subtitle: const Text('This routine was not completed on time'),
                  ),
                ],
                if (routine.aiSuggested != null) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.auto_awesome, color: Colors.purple),
                    title: const Text('AI Suggested'),
                    subtitle: Text('Generated by ${routine.aiSuggested}'),
                  ),
                ],
              ],
            ),
          ),
          if (routine.collaborators.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Collaborators',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ...routine.collaborators.map((id) => ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.person),
                          ),
                          title: Text('User $id'),
                          dense: true,
                        )),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () async {
              final newStatus = routine.isCompleted
                  ? RoutineStatus.pending
                  : RoutineStatus.completed;
              await ref
                  .read(routineServiceProvider)
                  .updateRoutineStatus(routine.id, newStatus);
            },
            icon: Icon(routine.isCompleted ? Icons.cancel : Icons.check),
            label: Text(routine.isCompleted ? 'Mark as Incomplete' : 'Mark as Complete'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}
