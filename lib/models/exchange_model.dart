import 'package:cloud_firestore/cloud_firestore.dart';

/// Exchange Model representing items in the `exchanges` collection
class ExchangeModel {
  final String exchangeId;
  final String requestId;
  final String studentOneId;
  final String studentTwoId;
  final Map<String, dynamic> studentOneSkill;
  final Map<String, dynamic> studentTwoSkill;
  final String status; // 'active', 'completed', 'cancelled'
  final bool studentOneCompleted;
  final bool studentTwoCompleted;
  final DateTime createdAt;
  final DateTime? completedAt;

  const ExchangeModel({
    required this.exchangeId,
    required this.requestId,
    required this.studentOneId,
    required this.studentTwoId,
    required this.studentOneSkill,
    required this.studentTwoSkill,
    this.status = 'active',
    this.studentOneCompleted = false,
    this.studentTwoCompleted = false,
    required this.createdAt,
    this.completedAt,
  });

  bool get isActive => status == 'active';
  bool get isCompleted => status == 'completed';

  bool isParticipant(String userId) =>
      userId == studentOneId || userId == studentTwoId;

  String getPartnerId(String currentUserId) {
    return currentUserId == studentOneId ? studentTwoId : studentOneId;
  }

  bool hasUserConfirmedCompletion(String userId) {
    if (userId == studentOneId) return studentOneCompleted;
    if (userId == studentTwoId) return studentTwoCompleted;
    return false;
  }

  Map<String, dynamic> toMap() {
    return {
      'exchangeId': exchangeId,
      'requestId': requestId,
      'studentOneId': studentOneId,
      'studentTwoId': studentTwoId,
      'studentOneSkill': studentOneSkill,
      'studentTwoSkill': studentTwoSkill,
      'status': status,
      'studentOneCompleted': studentOneCompleted,
      'studentTwoCompleted': studentTwoCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    };
  }

  factory ExchangeModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      return DateTime.now();
    }

    return ExchangeModel(
      exchangeId: docId,
      requestId: map['requestId'] as String? ?? '',
      studentOneId: map['studentOneId'] as String? ?? '',
      studentTwoId: map['studentTwoId'] as String? ?? '',
      studentOneSkill: Map<String, dynamic>.from(map['studentOneSkill'] as Map? ?? {}),
      studentTwoSkill: Map<String, dynamic>.from(map['studentTwoSkill'] as Map? ?? {}),
      status: map['status'] as String? ?? 'active',
      studentOneCompleted: map['studentOneCompleted'] as bool? ?? false,
      studentTwoCompleted: map['studentTwoCompleted'] as bool? ?? false,
      createdAt: parseDate(map['createdAt']),
      completedAt: map['completedAt'] != null ? parseDate(map['completedAt']) : null,
    );
  }

  ExchangeModel copyWith({
    String? status,
    bool? studentOneCompleted,
    bool? studentTwoCompleted,
    DateTime? completedAt,
  }) {
    return ExchangeModel(
      exchangeId: exchangeId,
      requestId: requestId,
      studentOneId: studentOneId,
      studentTwoId: studentTwoId,
      studentOneSkill: studentOneSkill,
      studentTwoSkill: studentTwoSkill,
      status: status ?? this.status,
      studentOneCompleted: studentOneCompleted ?? this.studentOneCompleted,
      studentTwoCompleted: studentTwoCompleted ?? this.studentTwoCompleted,
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
