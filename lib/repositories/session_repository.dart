import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../models/session_model.dart';

/// Repository managing study/exchange sessions in Firestore
class SessionRepository {
  final FirebaseFirestore _firestore;

  SessionRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _sessionsCollection =>
      _firestore.collection(AppConstants.sessionsCollection);

  CollectionReference get _notificationsCollection =>
      _firestore.collection(AppConstants.notificationsCollection);

  Stream<List<SessionModel>> watchSessionsForExchange(String exchangeId) {
    return _sessionsCollection
        .where('exchangeId', isEqualTo: exchangeId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => SessionModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
      list.sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
      return list;
    });
  }

  Stream<List<SessionModel>> watchSessionsForExchanges(List<String> exchangeIds) {
    if (exchangeIds.isEmpty) {
      return Stream.value([]);
    }
    // Firestore supports 'whereIn' up to 10 items per query
    final chunked = exchangeIds.take(10).toList();
    return _sessionsCollection
        .where('exchangeId', whereIn: chunked)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => SessionModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
      list.sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
      return list;
    });
  }

  Future<void> proposeSession({
    required SessionModel session,
    required String partnerId,
    required String proposerName,
  }) async {
    final batch = _firestore.batch();
    final docRef = _sessionsCollection.doc(session.sessionId.isNotEmpty ? session.sessionId : null);

    final finalSession = SessionModel(
      sessionId: docRef.id,
      exchangeId: session.exchangeId,
      proposedBy: session.proposedBy,
      scheduledDate: session.scheduledDate,
      startTime: session.startTime,
      durationMinutes: session.durationMinutes,
      learningMethod: session.learningMethod,
      meetingLocation: session.meetingLocation,
      meetingLink: session.meetingLink,
      status: AppConstants.sessionProposed,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    batch.set(docRef, finalSession.toMap());

    final notifRef = _notificationsCollection.doc();
    batch.set(notifRef, {
      'notificationId': notifRef.id,
      'userId': partnerId,
      'title': 'New Session Proposed',
      'body': '$proposerName proposed an exchange session for ${session.startTime}.',
      'type': AppConstants.notifSessionProposed,
      'relatedId': docRef.id,
      'isRead': false,
      'createdAt': Timestamp.now(),
    });

    await batch.commit();
  }

  Future<void> confirmSession({
    required String sessionId,
    required String partnerId,
    required String studentName,
  }) async {
    final batch = _firestore.batch();
    batch.update(_sessionsCollection.doc(sessionId), {
      'status': AppConstants.sessionConfirmed,
      'updatedAt': Timestamp.now(),
    });

    final notifRef = _notificationsCollection.doc();
    batch.set(notifRef, {
      'notificationId': notifRef.id,
      'userId': partnerId,
      'title': 'Session Confirmed!',
      'body': '$studentName confirmed your scheduled learning session.',
      'type': AppConstants.notifSessionConfirmed,
      'relatedId': sessionId,
      'isRead': false,
      'createdAt': Timestamp.now(),
    });

    await batch.commit();
  }

  Future<void> rejectSession({
    required String sessionId,
    required String partnerId,
    required String studentName,
  }) async {
    final batch = _firestore.batch();
    batch.update(_sessionsCollection.doc(sessionId), {
      'status': AppConstants.sessionRejected,
      'updatedAt': Timestamp.now(),
    });

    final notifRef = _notificationsCollection.doc();
    batch.set(notifRef, {
      'notificationId': notifRef.id,
      'userId': partnerId,
      'title': 'Session Declined',
      'body': '$studentName declined the proposed learning session.',
      'type': AppConstants.notifSessionCancelled,
      'relatedId': sessionId,
      'isRead': false,
      'createdAt': Timestamp.now(),
    });

    await batch.commit();
  }

  Future<void> rescheduleSession({
    required String sessionId,
    required DateTime newDate,
    required String newTime,
    required String partnerId,
    required String studentName,
  }) async {
    final batch = _firestore.batch();
    batch.update(_sessionsCollection.doc(sessionId), {
      'scheduledDate': Timestamp.fromDate(newDate),
      'startTime': newTime,
      'status': AppConstants.sessionProposed,
      'updatedAt': Timestamp.now(),
    });

    final notifRef = _notificationsCollection.doc();
    batch.set(notifRef, {
      'notificationId': notifRef.id,
      'userId': partnerId,
      'title': 'Session Rescheduled',
      'body': '$studentName requested to reschedule the session to $newTime.',
      'type': AppConstants.notifSessionRescheduled,
      'relatedId': sessionId,
      'isRead': false,
      'createdAt': Timestamp.now(),
    });

    await batch.commit();
  }

  Future<void> cancelSession({
    required String sessionId,
    required String partnerId,
    required String studentName,
  }) async {
    final batch = _firestore.batch();
    batch.update(_sessionsCollection.doc(sessionId), {
      'status': AppConstants.sessionCancelled,
      'updatedAt': Timestamp.now(),
    });

    final notifRef = _notificationsCollection.doc();
    batch.set(notifRef, {
      'notificationId': notifRef.id,
      'userId': partnerId,
      'title': 'Session Cancelled',
      'body': '$studentName cancelled the learning session.',
      'type': AppConstants.notifSessionCancelled,
      'relatedId': sessionId,
      'isRead': false,
      'createdAt': Timestamp.now(),
    });

    await batch.commit();
  }
}
