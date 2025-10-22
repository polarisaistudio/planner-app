import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/ai_service.dart';
import '../../services/routine_service.dart';
import '../../services/auth_service.dart';
import '../../models/routine.dart';

class AIAssistantScreen extends ConsumerStatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  ConsumerState<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends ConsumerState<AIAssistantScreen> {
  bool _isGenerating = false;
  List<RoutineItem> _aiSuggestions = [];
  Map<String, dynamic>? _insights;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Assistant'),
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
                  Row(
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Smart Scheduling',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Let AI help you optimize your daily schedule based on your patterns and preferences.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _isGenerating ? null : _generateSchedule,
                    icon: _isGenerating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.lightbulb),
                    label: const Text('Generate Schedule Suggestions'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_aiSuggestions.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'AI Suggestions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ..._aiSuggestions.map((suggestion) => Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(
                        Icons.auto_awesome,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    title: Text(suggestion.title),
                    subtitle: Text(
                      '${suggestion.startTime.hour}:${suggestion.startTime.minute.toString().padLeft(2, '0')} - ${suggestion.endTime.hour}:${suggestion.endTime.minute.toString().padLeft(2, '0')}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.add_circle),
                      onPressed: () => _addSuggestion(suggestion),
                    ),
                  ),
                )),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.insights,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Productivity Insights',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Analyze your routine completion patterns and get personalized recommendations.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _isGenerating ? null : _analyzePatterns,
                    icon: _isGenerating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.analytics),
                    label: const Text('Analyze My Patterns'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_insights != null) ...[
            const SizedBox(height: 16),
            Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Insights',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatItem(
                          label: 'Completion Rate',
                          value: '${(_insights!['completionRate'] * 100).toStringAsFixed(0)}%',
                          icon: Icons.check_circle,
                        ),
                        _StatItem(
                          label: 'Total Routines',
                          value: '${_insights!['totalRoutines']}',
                          icon: Icons.list,
                        ),
                        _StatItem(
                          label: 'Completed',
                          value: '${_insights!['completedRoutines']}',
                          icon: Icons.done_all,
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Text(
                      _insights!['insights'],
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.meeting_room),
              title: const Text('Smart Meeting Scheduler'),
              subtitle: const Text('Find optimal meeting times for your team'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Meeting scheduler coming soon!'),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.priority_high),
              title: const Text('Task Prioritization'),
              subtitle: const Text('AI-powered task ranking'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Task prioritization coming soon!'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateSchedule() async {
    setState(() => _isGenerating = true);

    try {
      final user = ref.read(authStateProvider).value;
      if (user == null) return;

      final allRoutinesAsync = ref.read(allRoutinesProvider);
      final routines = await allRoutinesAsync.first;

      final suggestions = await ref.read(aiServiceProvider).suggestDailySchedule(
            date: DateTime.now(),
            existingRoutines: routines,
            userPreferences: {},
          );

      setState(() {
        _aiSuggestions = suggestions;
      });

      if (suggestions.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No suggestions available. Configure your API key.'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  Future<void> _analyzePatterns() async {
    setState(() => _isGenerating = true);

    try {
      final user = ref.read(authStateProvider).value;
      if (user == null) return;

      final allRoutinesAsync = ref.read(allRoutinesProvider);
      final routines = await allRoutinesAsync.first;

      final insights = await ref.read(aiServiceProvider).analyzeRoutinePatterns(
            routines: routines,
          );

      setState(() {
        _insights = insights;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  Future<void> _addSuggestion(RoutineItem suggestion) async {
    try {
      final user = ref.read(authStateProvider).value;
      if (user == null) return;

      final routineWithUser = suggestion.copyWith(userId: user.uid);
      await ref.read(routineServiceProvider).createRoutine(routineWithUser);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Routine added to your schedule')),
        );
      }

      setState(() {
        _aiSuggestions.remove(suggestion);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 32),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
