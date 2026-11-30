import 'package:cloud_firestore/cloud_firestore.dart';

/// Exchange Request Model representing items in the `exchangeRequests` collection
class ExchangeRequestModel {
  final String requestId;
  final String senderId;
  final String receiverId;
  final String offeredSkillId;
  final String requestedSkillId;
  final String offeredSkillName;
  final String requestedSkillName;
  final String senderName;
  final String senderUniversity;
  final String receiverName;
  final String message;
  final String status; // 'pending', 'accepted', 'rejected', 'cancelled', 'completed'
  final DateTime createdAt;
  final DateTime updatedAt;

  const ExchangeRequestModel({
    required this.requestId,
    required this.senderId,
    required this.receiverId,
    required this.offeredSkillId,
    required this.requestedSkillId,
    this.offeredSkillName = '',
    this.requestedSkillName = '',
    this.senderName = '',
    this.senderUniversity = '',
    this.receiverName = '',
    this.message = '',
    this.status = 'pending',
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';
  bool get isCancelled => status == 'cancelled';
  bool get isCompleted => status == 'completed';

  Map<String, dynamic> toMap() {
    return {
      'requestId': requestId,
      'senderId': senderId,
      'receiverId': receiverId,
      'offeredSkillId': offeredSkillId,
      'requestedSkillId': requestedSkillId,
      'offeredSkillName': offeredSkillName,
      'requestedSkillName': requestedSkillName,
      'senderName': senderName,
      'senderUniversity': senderUniversity,
      'receiverName': receiverName,
      'message': message,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory ExchangeRequestModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      return DateTime.now();
    }

    return ExchangeRequestModel(
      requestId: docId,
      senderId: map['senderId'] as String? ?? '',
      receiverId: map['receiverId'] as String? ?? '',
      offeredSkillId: map['offeredSkillId'] as String? ?? '',
      requestedSkillId: map['requestedSkillId'] as String? ?? '',
      offeredSkillName: map['offeredSkillName'] as String? ?? '',
      requestedSkillName: map['requestedSkillName'] as String? ?? '',
      senderName: map['senderName'] as String? ?? '',
      senderUniversity: map['senderUniversity'] as String? ?? '',
      receiverName: map['receiverName'] as String? ?? '',
      message: map['message'] as String? ?? '',
      status: map['status'] as String? ?? 'pending',
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
    );
  }

  ExchangeRequestModel copyWith({
    String? status,
    DateTime? updatedAt,
  }) {
    return ExchangeRequestModel(
      requestId: requestId,
      senderId: senderId,
      receiverId: receiverId,
      offeredSkillId: offeredSkillId,
      requestedSkillId: requestedSkillId,
      offeredSkillName: offeredSkillName,
      requestedSkillName: requestedSkillName,
      senderName: senderName,
      senderUniversity: senderUniversity,
      receiverName: receiverName,
      message: message,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
