import 'package:cloud_firestore/cloud_firestore.dart';

/// Conversation Model representing items in the `conversations` collection
class ConversationModel {
  final String conversationId;
  final List<String> participantIds;
  final String exchangeId;
  final String lastMessage;
  final String lastSenderId;
  final DateTime lastMessageAt;
  final Map<String, int> unreadCounts;
  final DateTime createdAt;

  const ConversationModel({
    required this.conversationId,
    required this.participantIds,
    this.exchangeId = '',
    this.lastMessage = '',
    this.lastSenderId = '',
    required this.lastMessageAt,
    this.unreadCounts = const {},
    required this.createdAt,
  });

  String getOtherParticipant(String currentUserId) {
    return participantIds.firstWhere(
      (id) => id != currentUserId,
      orElse: () => '',
    );
  }

  int getUnreadCountFor(String userId) {
    return unreadCounts[userId] ?? 0;
  }

  Map<String, dynamic> toMap() {
    return {
      'conversationId': conversationId,
      'participantIds': participantIds,
      'exchangeId': exchangeId,
      'lastMessage': lastMessage,
      'lastSenderId': lastSenderId,
      'lastMessageAt': Timestamp.fromDate(lastMessageAt),
      'unreadCounts': unreadCounts,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ConversationModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      return DateTime.now();
    }

    final rawCounts = map['unreadCounts'] as Map? ?? {};
    final unreadMap = <String, int>{};
    rawCounts.forEach((k, v) {
      unreadMap[k.toString()] = (v as num).toInt();
    });

    return ConversationModel(
      conversationId: docId,
      participantIds: List<String>.from(map['participantIds'] as List? ?? []),
      exchangeId: map['exchangeId'] as String? ?? '',
      lastMessage: map['lastMessage'] as String? ?? '',
      lastSenderId: map['lastSenderId'] as String? ?? '',
      lastMessageAt: parseDate(map['lastMessageAt']),
      unreadCounts: unreadMap,
      createdAt: parseDate(map['createdAt']),
    );
  }

  ConversationModel copyWith({
    String? lastMessage,
    String? lastSenderId,
    DateTime? lastMessageAt,
    Map<String, int>? unreadCounts,
  }) {
    return ConversationModel(
      conversationId: conversationId,
      participantIds: participantIds,
      exchangeId: exchangeId,
      lastMessage: lastMessage ?? this.lastMessage,
      lastSenderId: lastSenderId ?? this.lastSenderId,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCounts: unreadCounts ?? this.unreadCounts,
      createdAt: createdAt,
    );
  }
}
