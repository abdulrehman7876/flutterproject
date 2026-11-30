import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../models/exchange_model.dart';
import '../models/exchange_request_model.dart';

/// Repository managing the lifecycle of Exchange Requests and Active Exchanges
class ExchangeRepository {
  final FirebaseFirestore _firestore;

  ExchangeRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _requestsCollection =>
      _firestore.collection(AppConstants.exchangeRequestsCollection);

  CollectionReference get _exchangesCollection =>
      _firestore.collection(AppConstants.exchangesCollection);

  CollectionReference get _conversationsCollection =>
      _firestore.collection(AppConstants.conversationsCollection);

  CollectionReference get _notificationsCollection =>
      _firestore.collection(AppConstants.notificationsCollection);

  /// Sends an exchange request with duplicate & self-request safeguards
  Future<void> sendExchangeRequest(ExchangeRequestModel request) async {
    if (request.senderId == request.receiverId) {
      throw 'You cannot send a skill exchange request to yourself.';
    }

    // Check for existing pending request between these two students
    final existingQuery = await _requestsCollection
        .where('senderId', isEqualTo: request.senderId)
        .where('receiverId', isEqualTo: request.receiverId)
        .where('status', isEqualTo: AppConstants.requestPending)
        .get();

    if (existingQuery.docs.isNotEmpty) {
      throw 'You already have a pending exchange request with this student.';
    }

    final docRef = _requestsCollection.doc(request.requestId.isNotEmpty ? request.requestId : null);
    final finalRequest = ExchangeRequestModel(
      requestId: docRef.id,
      senderId: request.senderId,
      receiverId: request.receiverId,
      offeredSkillId: request.offeredSkillId,
      requestedSkillId: request.requestedSkillId,
      offeredSkillName: request.offeredSkillName,
      requestedSkillName: request.requestedSkillName,
      senderName: request.senderName,
      senderUniversity: request.senderUniversity,
      receiverName: request.receiverName,
      message: request.message,
      status: AppConstants.requestPending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final batch = _firestore.batch();
    batch.set(docRef, finalRequest.toMap());

    // Send notification to receiver
    final notifRef = _notificationsCollection.doc();
    batch.set(notifRef, {
      'notificationId': notifRef.id,
      'userId': request.receiverId,
      'title': 'New Exchange Request!',
      'body': '${request.senderName} wants to exchange "${request.offeredSkillName}" for "${request.requestedSkillName}".',
      'type': AppConstants.notifNewRequest,
      'relatedId': docRef.id,
      'isRead': false,
      'createdAt': Timestamp.now(),
    });

    await batch.commit();
  }

  Stream<List<ExchangeRequestModel>> watchIncomingRequests(String userId) {
    return _requestsCollection
        .where('receiverId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                ExchangeRequestModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  Stream<List<ExchangeRequestModel>> watchOutgoingRequests(String userId) {
    return _requestsCollection
        .where('senderId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                ExchangeRequestModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  Future<void> acceptExchangeRequest(ExchangeRequestModel request) async {
    final batch = _firestore.batch();

    // 1. Update request status
    batch.update(_requestsCollection.doc(request.requestId), {
      'status': AppConstants.requestAccepted,
      'updatedAt': Timestamp.now(),
    });

    // 2. Create Active Exchange record
    final exchangeRef = _exchangesCollection.doc();
    final exchange = ExchangeModel(
      exchangeId: exchangeRef.id,
      requestId: request.requestId,
      studentOneId: request.senderId,
      studentTwoId: request.receiverId,
      studentOneSkill: {
        'skillId': request.offeredSkillId,
        'skillName': request.offeredSkillName,
      },
      studentTwoSkill: {
        'skillId': request.requestedSkillId,
        'skillName': request.requestedSkillName,
      },
      status: AppConstants.exchangeActive,
      studentOneCompleted: false,
      studentTwoCompleted: false,
      createdAt: DateTime.now(),
    );
    batch.set(exchangeRef, exchange.toMap());

    // 3. Create or prepare direct conversation
    final convRef = _conversationsCollection.doc();
    batch.set(convRef, {
      'conversationId': convRef.id,
      'participantIds': [request.senderId, request.receiverId],
      'exchangeId': exchangeRef.id,
      'lastMessage': 'Exchange accepted! Say hello to your skill partner.',
      'lastSenderId': request.receiverId,
      'lastMessageAt': Timestamp.now(),
      'unreadCounts': {request.senderId: 1, request.receiverId: 0},
      'createdAt': Timestamp.now(),
    });

    // 4. Create notification for the sender
    final notifRef = _notificationsCollection.doc();
    batch.set(notifRef, {
      'notificationId': notifRef.id,
      'userId': request.senderId,
      'title': 'Exchange Request Accepted!',
      'body': '${request.receiverName} accepted your skill exchange request! Start chatting now.',
      'type': AppConstants.notifRequestAccepted,
      'relatedId': exchangeRef.id,
      'isRead': false,
      'createdAt': Timestamp.now(),
    });

    await batch.commit();
  }

  Future<void> rejectExchangeRequest(ExchangeRequestModel request) async {
    final batch = _firestore.batch();
    batch.update(_requestsCollection.doc(request.requestId), {
      'status': AppConstants.requestRejected,
      'updatedAt': Timestamp.now(),
    });

    final notifRef = _notificationsCollection.doc();
    batch.set(notifRef, {
      'notificationId': notifRef.id,
      'userId': request.senderId,
      'title': 'Exchange Request Update',
      'body': '${request.receiverName} is currently unable to accept your exchange request.',
      'type': AppConstants.notifRequestRejected,
      'relatedId': request.requestId,
      'isRead': false,
      'createdAt': Timestamp.now(),
    });

    await batch.commit();
  }

  Future<void> cancelExchangeRequest(String requestId) async {
    await _requestsCollection.doc(requestId).update({
      'status': AppConstants.requestCancelled,
      'updatedAt': Timestamp.now(),
    });
  }

  Stream<List<ExchangeModel>> watchActiveExchanges(String userId) {
    return _exchangesCollection
        .where('status', isEqualTo: AppConstants.exchangeActive)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ExchangeModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .where((ex) => ex.isParticipant(userId))
            .toList());
  }

  Stream<List<ExchangeModel>> watchCompletedExchanges(String userId) {
    return _exchangesCollection
        .where('status', isEqualTo: AppConstants.exchangeCompleted)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ExchangeModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .where((ex) => ex.isParticipant(userId))
            .toList());
  }

  Future<ExchangeModel?> getExchange(String exchangeId) async {
    final doc = await _exchangesCollection.doc(exchangeId).get();
    if (!doc.exists || doc.data() == null) return null;
    return ExchangeModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  /// Request or confirm exchange completion (requires both students to confirm)
  Future<void> requestExchangeCompletion(String exchangeId, String currentUserId) async {
    final doc = await _exchangesCollection.doc(exchangeId).get();
    if (!doc.exists || doc.data() == null) throw 'Exchange not found';

    final exchange = ExchangeModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    final isStudentOne = currentUserId == exchange.studentOneId;
    final partnerId = exchange.getPartnerId(currentUserId);

    final bool newStudentOne = isStudentOne ? true : exchange.studentOneCompleted;
    final bool newStudentTwo = !isStudentOne ? true : exchange.studentTwoCompleted;
    final bool bothCompleted = newStudentOne && newStudentTwo;

    final batch = _firestore.batch();
    batch.update(_exchangesCollection.doc(exchangeId), {
      'studentOneCompleted': newStudentOne,
      'studentTwoCompleted': newStudentTwo,
      if (bothCompleted) 'status': AppConstants.exchangeCompleted,
      if (bothCompleted) 'completedAt': Timestamp.now(),
    });

    final notifRef = _notificationsCollection.doc();
    batch.set(notifRef, {
      'notificationId': notifRef.id,
      'userId': partnerId,
      'title': bothCompleted ? 'Exchange Completed!' : 'Completion Confirmation Requested',
      'body': bothCompleted
          ? 'Both of you confirmed completion! Please leave a review.'
          : 'Your skill partner marked this exchange as finished. Confirm to complete!',
      'type': AppConstants.notifExchangeCompleted,
      'relatedId': exchangeId,
      'isRead': false,
      'createdAt': Timestamp.now(),
    });

    await batch.commit();
  }
}
