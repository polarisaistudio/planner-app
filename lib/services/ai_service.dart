import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/routine.dart';
import '../models/meeting.dart';

final aiServiceProvider = Provider<AIService>((ref) => AIService());

class AIService {
  late final GenerativeModel _model;

  AIService() {
    // Initialize with your API key (should be stored securely)
    const apiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
    if (apiKey.isNotEmpty) {
      _model = GenerativeModel(
        model: 'gemini-pro',
        apiKey: apiKey,
      );
    }
  }

  // Suggest optimal schedule based on user's routines and preferences
  Future<List<RoutineItem>> suggestDailySchedule({
    required DateTime date,
    required List<RoutineItem> existingRoutines,
    required Map<String, dynamic> userPreferences,
  }) async {
    try {
      final prompt = '''
You are a smart scheduling assistant. Based on the following information, suggest an optimized daily schedule:

Date: ${date.toString()}
Existing Routines: ${existingRoutines.map((r) => '${r.title} (${r.startTime.hour}:${r.startTime.minute} - ${r.endTime.hour}:${r.endTime.minute})').join(', ')}
User Preferences: $userPreferences

Please suggest 3-5 new routine items that would help optimize the user's day, considering:
1. Work-life balance
2. Breaks between activities
3. Peak productivity hours
4. Personal preferences

Format each suggestion as:
Title | Description | Start Hour | Start Minute | Duration in Minutes | Priority (1-5) | Category

Example:
Morning Exercise | 30 minutes cardio workout | 7 | 0 | 30 | 4 | Health
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      // Parse the response and create RoutineItem suggestions
      final suggestions = _parseScheduleSuggestions(
        response.text ?? '',
        date,
      );

      return suggestions;
    } catch (e) {
      print('AI Service Error: $e');
      return [];
    }
  }

  // Suggest meeting times that work for multiple participants
  Future<List<DateTime>> suggestMeetingTimes({
    required List<String> participantIds,
    required Duration duration,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final prompt = '''
Analyze the schedules of ${participantIds.length} participants and suggest 3 optimal meeting times between:
Start: ${startDate.toString()}
End: ${endDate.toString()}
Duration: ${duration.inMinutes} minutes

Consider:
1. Standard working hours (9 AM - 6 PM)
2. Avoiding lunch hours (12 PM - 1 PM)
3. Buffer time between meetings
4. Time zone considerations

Return meeting times in format: YYYY-MM-DD HH:MM
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      // Parse suggested times
      return _parseMeetingTimes(response.text ?? '');
    } catch (e) {
      print('AI Service Error: $e');
      return [];
    }
  }

  // Generate meeting agenda based on meeting title and context
  Future<List<String>> generateMeetingAgenda({
    required String meetingTitle,
    required String? context,
    required List<String> participants,
  }) async {
    try {
      final prompt = '''
Generate a professional meeting agenda for:
Title: $meetingTitle
Context: ${context ?? 'General discussion'}
Participants: ${participants.length} people

Create 5-7 agenda items that are:
1. Specific and actionable
2. Time-bound
3. Relevant to the meeting purpose

Format each item as a single line.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      return _parseAgendaItems(response.text ?? '');
    } catch (e) {
      print('AI Service Error: $e');
      return [];
    }
  }

  // Analyze routine completion patterns and provide insights
  Future<Map<String, dynamic>> analyzeRoutinePatterns({
    required List<RoutineItem> routines,
  }) async {
    try {
      final completionRate = routines.where((r) => r.isCompleted).length /
          (routines.isEmpty ? 1 : routines.length);

      final prompt = '''
Analyze the following routine completion data:
Total routines: ${routines.length}
Completed: ${routines.where((r) => r.isCompleted).length}
Completion rate: ${(completionRate * 100).toStringAsFixed(1)}%

Categories: ${routines.map((r) => r.category).toSet().join(', ')}

Provide:
1. Key insights about the user's productivity patterns
2. Suggestions for improvement
3. Recommended adjustments to routine timing or structure

Keep it concise (3-5 bullet points).
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      return {
        'completionRate': completionRate,
        'insights': response.text ?? 'No insights available',
        'totalRoutines': routines.length,
        'completedRoutines': routines.where((r) => r.isCompleted).length,
      };
    } catch (e) {
      print('AI Service Error: $e');
      return {
        'completionRate': 0.0,
        'insights': 'Unable to generate insights',
        'totalRoutines': 0,
        'completedRoutines': 0,
      };
    }
  }

  // Smart task prioritization
  Future<List<RoutineItem>> prioritizeTasks(List<RoutineItem> tasks) async {
    try {
      final prompt = '''
Prioritize the following tasks based on urgency, importance, and deadlines:
${tasks.map((t) => '${t.title} - Due: ${t.endTime}, Priority: ${t.priority}').join('\n')}

Return the tasks in prioritized order (most important first).
Format: Just the task titles, one per line.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      // Reorder tasks based on AI suggestions
      return _reorderTasks(tasks, response.text ?? '');
    } catch (e) {
      print('AI Service Error: $e');
      return tasks;
    }
  }

  // Helper methods to parse AI responses
  List<RoutineItem> _parseScheduleSuggestions(String response, DateTime date) {
    final suggestions = <RoutineItem>[];
    final lines = response.split('\n');

    for (final line in lines) {
      if (line.contains('|')) {
        try {
          final parts = line.split('|').map((e) => e.trim()).toList();
          if (parts.length >= 6) {
            final startTime = DateTime(
              date.year,
              date.month,
              date.day,
              int.parse(parts[2]),
              int.parse(parts[3]),
            );
            final duration = int.parse(parts[4]);

            suggestions.add(RoutineItem(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              title: parts[0],
              description: parts[1],
              startTime: startTime,
              endTime: startTime.add(Duration(minutes: duration)),
              userId: '',
              priority: int.parse(parts[5]),
              category: parts.length > 6 ? parts[6] : null,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
              aiSuggested: 'gemini-pro',
            ));
          }
        } catch (e) {
          continue;
        }
      }
    }

    return suggestions;
  }

  List<DateTime> _parseMeetingTimes(String response) {
    final times = <DateTime>[];
    final lines = response.split('\n');

    for (final line in lines) {
      try {
        final dateTimeRegex = RegExp(r'\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}');
        final match = dateTimeRegex.firstMatch(line);
        if (match != null) {
          times.add(DateTime.parse(match.group(0)!.replaceAll(' ', 'T')));
        }
      } catch (e) {
        continue;
      }
    }

    return times;
  }

  List<String> _parseAgendaItems(String response) {
    return response
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .map((line) => line.trim())
        .toList();
  }

  List<RoutineItem> _reorderTasks(List<RoutineItem> tasks, String response) {
    final orderedTitles = response
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .map((line) => line.trim().toLowerCase())
        .toList();

    final reordered = <RoutineItem>[];
    for (final title in orderedTitles) {
      final task = tasks.firstWhere(
        (t) => t.title.toLowerCase().contains(title) || title.contains(t.title.toLowerCase()),
        orElse: () => tasks.first,
      );
      if (!reordered.contains(task)) {
        reordered.add(task);
      }
    }

    // Add any remaining tasks
    for (final task in tasks) {
      if (!reordered.contains(task)) {
        reordered.add(task);
      }
    }

    return reordered;
  }
}
