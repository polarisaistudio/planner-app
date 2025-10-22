import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../models/routine.dart';
import '../../services/routine_service.dart';
import '../../services/auth_service.dart';
import 'add_routine_screen.dart';
import 'routine_detail_screen.dart';

final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

class DailyPlannerScreen extends ConsumerWidget {
  const DailyPlannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final routinesAsync = ref.watch(routinesProvider(selectedDate));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Planner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: () {
              ref.read(selectedDateProvider.notifier).state = DateTime.now();
            },
            tooltip: 'Go to today',
          ),
        ],
      ),
      body: Column(
        children: [
          _CalendarWidget(selectedDate: selectedDate),
          const Divider(height: 1),
          Expanded(
            child: routinesAsync.when(
              data: (routines) => routines.isEmpty
                  ? _EmptyState(date: selectedDate)
                  : _RoutinesList(routines: routines),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Text('Error: $error'),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AddRoutineScreen(selectedDate: selectedDate),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Routine'),
      ),
    );
  }
}

class _CalendarWidget extends ConsumerWidget {
  final DateTime selectedDate;

  const _CalendarWidget({required this.selectedDate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TableCalendar(
      firstDay: DateTime.now().subtract(const Duration(days: 365)),
      lastDay: DateTime.now().add(const Duration(days: 365)),
      focusedDay: selectedDate,
      selectedDayPredicate: (day) => isSameDay(day, selectedDate),
      calendarFormat: CalendarFormat.week,
      onDaySelected: (selectedDay, focusedDay) {
        ref.read(selectedDateProvider.notifier).state = selectedDay;
      },
      calendarStyle: CalendarStyle(
        selectedDecoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          shape: BoxShape.circle,
        ),
        todayDecoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
          shape: BoxShape.circle,
        ),
      ),
      headerStyle: const HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
      ),
    );
  }
}

class _RoutinesList extends ConsumerWidget {
  final List<RoutineItem> routines;

  const _RoutinesList({required this.routines});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completedCount = routines.where((r) => r.isCompleted).length;
    final totalCount = routines.length;
    final completionRate = totalCount > 0 ? completedCount / totalCount : 0.0;

    return Column(
      children: [
        if (totalCount > 0)
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Progress: $completedCount / $totalCount',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: completionRate,
                        backgroundColor: Colors.grey[300],
                        minHeight: 8,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  '${(completionRate * 100).toStringAsFixed(0)}%',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: routines.length,
            itemBuilder: (context, index) {
              final routine = routines[index];
              return _RoutineCard(routine: routine);
            },
          ),
        ),
      ],
    );
  }
}

class _RoutineCard extends ConsumerWidget {
  final RoutineItem routine;

  const _RoutineCard({required this.routine});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeFormat = DateFormat('HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => RoutineDetailScreen(routine: routine),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Checkbox(
                value: routine.isCompleted,
                onChanged: (value) {
                  final newStatus = value == true
                      ? RoutineStatus.completed
                      : RoutineStatus.pending;
                  ref
                      .read(routineServiceProvider)
                      .updateRoutineStatus(routine.id, newStatus);
                },
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      routine.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            decoration: routine.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${timeFormat.format(routine.startTime)} - ${timeFormat.format(routine.endTime)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (routine.category != null) ...[
                          const SizedBox(width: 12),
                          Chip(
                            label: Text(routine.category!),
                            labelStyle: Theme.of(context).textTheme.labelSmall,
                            padding: EdgeInsets.zero,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ],
                      ],
                    ),
                    if (routine.aiSuggested != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              size: 14,
                              color: Colors.purple[400],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'AI Suggested',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: Colors.purple[400],
                                  ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              _PriorityIndicator(priority: routine.priority),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityIndicator extends StatelessWidget {
  final int priority;

  const _PriorityIndicator({required this.priority});

  @override
  Widget build(BuildContext context) {
    Color color;
    if (priority >= 4) {
      color = Colors.red;
    } else if (priority >= 3) {
      color = Colors.orange;
    } else {
      color = Colors.green;
    }

    return Container(
      width: 4,
      height: 40,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final DateTime date;

  const _EmptyState({required this.date});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_available,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No routines for ${DateFormat('MMMM d').format(date)}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to add your first routine',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
        ],
      ),
    );
  }
}
