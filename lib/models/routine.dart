import 'package:cloud_firestore/cloud_firestore.dart';

enum RoutineStatus {
  pending,
  completed,
  skipped,
  inProgress,
}

enum RecurrenceType {
  daily,
  weekly,
  monthly,
  custom,
}

class RoutineItem {
  final String id;
  final String title;
  final String? description;
  final DateTime startTime;
  final DateTime endTime;
  final RoutineStatus status;
  final String userId;
  final List<String> collaborators;
  final String? category;
  final int priority; // 1-5, 5 being highest
  final RecurrenceType recurrence;
  final List<int>? weekDays; // For weekly recurrence: 1=Monday, 7=Sunday
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? aiSuggested;
  final Map<String, dynamic>? metadata;

  RoutineItem({
    required this.id,
    required this.title,
    this.description,
    required this.startTime,
    required this.endTime,
    this.status = RoutineStatus.pending,
    required this.userId,
    this.collaborators = const [],
    this.category,
    this.priority = 3,
    this.recurrence = RecurrenceType.daily,
    this.weekDays,
    required this.createdAt,
    required this.updatedAt,
    this.aiSuggested,
    this.metadata,
  });

  factory RoutineItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RoutineItem(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'],
      startTime: (data['startTime'] as Timestamp).toDate(),
      endTime: (data['endTime'] as Timestamp).toDate(),
      status: RoutineStatus.values[data['status'] ?? 0],
      userId: data['userId'] ?? '',
      collaborators: List<String>.from(data['collaborators'] ?? []),
      category: data['category'],
      priority: data['priority'] ?? 3,
      recurrence: RecurrenceType.values[data['recurrence'] ?? 0],
      weekDays: data['weekDays'] != null ? List<int>.from(data['weekDays']) : null,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      aiSuggested: data['aiSuggested'],
      metadata: data['metadata'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'status': status.index,
      'userId': userId,
      'collaborators': collaborators,
      'category': category,
      'priority': priority,
      'recurrence': recurrence.index,
      'weekDays': weekDays,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'aiSuggested': aiSuggested,
      'metadata': metadata,
    };
  }

  RoutineItem copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    RoutineStatus? status,
    String? userId,
    List<String>? collaborators,
    String? category,
    int? priority,
    RecurrenceType? recurrence,
    List<int>? weekDays,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? aiSuggested,
    Map<String, dynamic>? metadata,
  }) {
    return RoutineItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      userId: userId ?? this.userId,
      collaborators: collaborators ?? this.collaborators,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      recurrence: recurrence ?? this.recurrence,
      weekDays: weekDays ?? this.weekDays,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      aiSuggested: aiSuggested ?? this.aiSuggested,
      metadata: metadata ?? this.metadata,
    );
  }

  Duration get duration => endTime.difference(startTime);

  bool get isCompleted => status == RoutineStatus.completed;
  bool get isPending => status == RoutineStatus.pending;
  bool get isOverdue => DateTime.now().isAfter(endTime) && !isCompleted;
}
