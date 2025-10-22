import 'package:cloud_firestore/cloud_firestore.dart';

enum MeetingType {
  inPerson,
  virtual,
  hybrid,
}

class Meeting {
  final String id;
  final String title;
  final String? description;
  final DateTime startTime;
  final DateTime endTime;
  final List<String> participants;
  final String organizerId;
  final MeetingType type;
  final String? location;
  final String? meetingLink;
  final List<String> agenda;
  final bool aiScheduled;
  final String? aiContext;
  final DateTime createdAt;
  final DateTime updatedAt;

  Meeting({
    required this.id,
    required this.title,
    this.description,
    required this.startTime,
    required this.endTime,
    required this.participants,
    required this.organizerId,
    this.type = MeetingType.virtual,
    this.location,
    this.meetingLink,
    this.agenda = const [],
    this.aiScheduled = false,
    this.aiContext,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Meeting.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Meeting(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'],
      startTime: (data['startTime'] as Timestamp).toDate(),
      endTime: (data['endTime'] as Timestamp).toDate(),
      participants: List<String>.from(data['participants'] ?? []),
      organizerId: data['organizerId'] ?? '',
      type: MeetingType.values[data['type'] ?? 1],
      location: data['location'],
      meetingLink: data['meetingLink'],
      agenda: List<String>.from(data['agenda'] ?? []),
      aiScheduled: data['aiScheduled'] ?? false,
      aiContext: data['aiContext'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'participants': participants,
      'organizerId': organizerId,
      'type': type.index,
      'location': location,
      'meetingLink': meetingLink,
      'agenda': agenda,
      'aiScheduled': aiScheduled,
      'aiContext': aiContext,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
