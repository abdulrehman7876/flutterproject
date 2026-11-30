import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

/// Repository managing real-time chat conversations & messages in Firestore
class MessagingRepository {
  final FirebaseFirestore _firestore;

  MessagingRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _conversationsCollection =>
      _firestore.collection(AppConstants.conversationsCollection);

  CollectionReference get _notificationsCollection =>
      _firestore.collection(AppConstants.notificationsCollection);

  Stream<List<ConversationModel>> watchConversations(String userId) {
    return _conversationsCollection
        .where('participantIds', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) =>
              ConversationModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
      list.sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
      return list;
    });
  }

  Stream<List<MessageModel>> watchMessages(String conversationId) {
    return _conversationsCollection
        .doc(conversationId)
        .collection(AppConstants.messagesSubcollection)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                MessageModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String recipientId,
    required String senderName,
    required String text,
  }) async {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) return;

    final batch = _firestore.batch();

    // 1. Add message to subcollection
    final msgRef = _conversationsCollection
        .doc(conversationId)
        .collection(AppConstants.messagesSubcollection)
        .doc();

    final message = MessageModel(
      messageId: msgRef.id,
      senderId: senderId,
      text: trimmedText,
      createdAt: DateTime.now(),
      isRead: false,
    );
    batch.set(msgRef, message.toMap());

    // 2. Update parent conversation metadata & unread counters
    final convRef = _conversationsCollection.doc(conversationId);
    batch.update(convRef, {
      'lastMessage': trimmedText,
      'lastSenderId': senderId,
      'lastMessageAt': Timestamp.now(),
      'unreadCounts.$recipientId': FieldValue.increment(1),
    });

    // 3. Send notification to recipient
    final notifRef = _notificationsCollection.doc();
    batch.set(notifRef, {
      'notificationId': notifRef.id,
      'userId': recipientId,
      'title': 'New Message from $senderName',
      'body': trimmedText.length > 80 ? '${trimmedText.substring(0, 80)}...' : trimmedText,
      'type': AppConstants.notifNewMessage,
      'relatedId': conversationId,
      'isRead': false,
      'createdAt': Timestamp.now(),
    });

    await batch.commit();
  }

  Future<void> markMessagesAsRead(String conversationId, String currentUserId) async {
    await _conversationsCollection.doc(conversationId).update({
      'unreadCounts.$currentUserId': 0,
    });
  }

  Future<ConversationModel> getOrCreateConversation({
    required String currentUserId,
    required String partnerId,
    String exchangeId = '',
  }) async {
    final query = await _conversationsCollection
        .where('participantIds', arrayContains: currentUserId)
        .get();

    for (final doc in query.docs) {
      final conv = ConversationModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      if (conv.participantIds.contains(partnerId)) {
        return conv;
      }
    }

    // Otherwise create a new conversation
    final newDoc = _conversationsCollection.doc();
    final newConv = ConversationModel(
      conversationId: newDoc.id,
      participantIds: [currentUserId, partnerId],
      exchangeId: exchangeId,
      lastMessage: '',
      lastSenderId: currentUserId,
      lastMessageAt: DateTime.now(),
      unreadCounts: {currentUserId: 0, partnerId: 0},
      createdAt: DateTime.now(),
    );
    await newDoc.set(newConv.toMap());
    return newConv;
  }
}
