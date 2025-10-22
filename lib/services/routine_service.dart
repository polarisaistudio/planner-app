import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/routine.dart';
import 'auth_service.dart';

final routineServiceProvider = Provider<RoutineService>((ref) {
  final authService = ref.watch(authServiceProvider);
  return RoutineService(authService);
});

final routinesProvider = StreamProvider.family<List<RoutineItem>, DateTime>((ref, date) {
  final routineService = ref.watch(routineServiceProvider);
  final user = ref.watch(authStateProvider).value;

  if (user == null) return Stream.value([]);

  return routineService.getRoutinesForDate(user.uid, date);
});

final allRoutinesProvider = StreamProvider<List<RoutineItem>>((ref) {
  final routineService = ref.watch(routineServiceProvider);
  final user = ref.watch(authStateProvider).value;

  if (user == null) return Stream.value([]);

  return routineService.getAllRoutines(user.uid);
});

class RoutineService {
  final AuthService _authService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  RoutineService(this._authService);

  // Get routines for a specific date
  Stream<List<RoutineItem>> getRoutinesForDate(String userId, DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _firestore
        .collection('routines')
        .where('userId', isEqualTo: userId)
        .where('startTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('startTime', isLessThan: Timestamp.fromDate(endOfDay))
        .orderBy('startTime')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => RoutineItem.fromFirestore(doc)).toList());
  }

  // Get all routines for a user (including shared ones)
  Stream<List<RoutineItem>> getAllRoutines(String userId) {
    return _firestore
        .collection('routines')
        .where('userId', isEqualTo: userId)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => RoutineItem.fromFirestore(doc)).toList());
  }

  // Get shared routines
  Stream<List<RoutineItem>> getSharedRoutines(String userId) {
    return _firestore
        .collection('routines')
        .where('collaborators', arrayContains: userId)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => RoutineItem.fromFirestore(doc)).toList());
  }

  // Create a new routine
  Future<String> createRoutine(RoutineItem routine) async {
    final docRef = await _firestore
        .collection('routines')
        .add(routine.toFirestore());
    return docRef.id;
  }

  // Update a routine
  Future<void> updateRoutine(RoutineItem routine) async {
    await _firestore
        .collection('routines')
        .doc(routine.id)
        .update(routine.toFirestore());
  }

  // Update routine status
  Future<void> updateRoutineStatus(String routineId, RoutineStatus status) async {
    await _firestore.collection('routines').doc(routineId).update({
      'status': status.index,
      'updatedAt': Timestamp.now(),
    });
  }

  // Delete a routine
  Future<void> deleteRoutine(String routineId) async {
    await _firestore.collection('routines').doc(routineId).delete();
  }

  // Add collaborator to a routine
  Future<void> addCollaboratorToRoutine(String routineId, String collaboratorId) async {
    await _firestore.collection('routines').doc(routineId).update({
      'collaborators': FieldValue.arrayUnion([collaboratorId]),
      'updatedAt': Timestamp.now(),
    });
  }

  // Remove collaborator from a routine
  Future<void> removeCollaboratorFromRoutine(String routineId, String collaboratorId) async {
    await _firestore.collection('routines').doc(routineId).update({
      'collaborators': FieldValue.arrayRemove([collaboratorId]),
      'updatedAt': Timestamp.now(),
    });
  }

  // Get routine statistics
  Future<Map<String, int>> getRoutineStats(String userId, DateTime startDate, DateTime endDate) async {
    final snapshot = await _firestore
        .collection('routines')
        .where('userId', isEqualTo: userId)
        .where('startTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('startTime', isLessThan: Timestamp.fromDate(endDate))
        .get();

    int completed = 0;
    int skipped = 0;
    int pending = 0;

    for (var doc in snapshot.docs) {
      final routine = RoutineItem.fromFirestore(doc);
      switch (routine.status) {
        case RoutineStatus.completed:
          completed++;
          break;
        case RoutineStatus.skipped:
          skipped++;
          break;
        case RoutineStatus.pending:
          pending++;
          break;
        default:
          break;
      }
    }

    return {
      'completed': completed,
      'skipped': skipped,
      'pending': pending,
      'total': snapshot.docs.length,
    };
  }
}
