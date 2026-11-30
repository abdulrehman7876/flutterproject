import 'package:cloud_firestore/cloud_firestore.dart';

/// Message Model representing items in the `messages` subcollection
class MessageModel {
  final String messageId;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final bool isRead;

  const MessageModel({
    required this.messageId,
    required this.senderId,
    required this.text,
    required this.createdAt,
    this.isRead = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'messageId': messageId,
      'senderId': senderId,
      'text': text,
      'createdAt': Timestamp.fromDate(createdAt),
      'isRead': isRead,
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      return DateTime.now();
    }

    return MessageModel(
      messageId: docId,
      senderId: map['senderId'] as String? ?? '',
      text: map['text'] as String? ?? '',
      createdAt: parseDate(map['createdAt']),
      isRead: map['isRead'] as bool? ?? false,
    );
  }

  MessageModel copyWith({
    bool? isRead,
  }) {
    return MessageModel(
      messageId: messageId,
      senderId: senderId,
      text: text,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
    );
  }
}
