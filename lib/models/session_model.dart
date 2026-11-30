import 'package:cloud_firestore/cloud_firestore.dart';

/// Session Model representing items in the `sessions` collection
class SessionModel {
  final String sessionId;
  final String exchangeId;
  final String proposedBy;
  final DateTime scheduledDate;
  final String startTime;
  final int durationMinutes;
  final String learningMethod; // 'Online' or 'In-Person'
  final String meetingLocation;
  final String meetingLink;
  final String status; // 'proposed', 'confirmed', 'rejected', 'cancelled', 'completed'
  final DateTime createdAt;
  final DateTime updatedAt;

  const SessionModel({
    required this.sessionId,
    required this.exchangeId,
    required this.proposedBy,
    required this.scheduledDate,
    required this.startTime,
    this.durationMinutes = 60,
    this.learningMethod = 'Online',
    this.meetingLocation = '',
    this.meetingLink = '',
    this.status = 'proposed',
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isProposed => status == 'proposed';
  bool get isConfirmed => status == 'confirmed';
  bool get isRejected => status == 'rejected';
  bool get isCancelled => status == 'cancelled';
  bool get isCompleted => status == 'completed';

  bool get isUpcoming =>
      (isConfirmed || isProposed) &&
      scheduledDate.isAfter(DateTime.now().subtract(const Duration(hours: 2)));

  Map<String, dynamic> toMap() {
    return {
      'sessionId': sessionId,
      'exchangeId': exchangeId,
      'proposedBy': proposedBy,
      'scheduledDate': Timestamp.fromDate(scheduledDate),
      'startTime': startTime,
      'durationMinutes': durationMinutes,
      'learningMethod': learningMethod,
      'meetingLocation': meetingLocation,
      'meetingLink': meetingLink,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory SessionModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      return DateTime.now();
    }

    return SessionModel(
      sessionId: docId,
      exchangeId: map['exchangeId'] as String? ?? '',
      proposedBy: map['proposedBy'] as String? ?? '',
      scheduledDate: parseDate(map['scheduledDate']),
      startTime: map['startTime'] as String? ?? '10:00 AM',
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 60,
      learningMethod: map['learningMethod'] as String? ?? 'Online',
      meetingLocation: map['meetingLocation'] as String? ?? '',
      meetingLink: map['meetingLink'] as String? ?? '',
      status: map['status'] as String? ?? 'proposed',
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
    );
  }

  SessionModel copyWith({
    DateTime? scheduledDate,
    String? startTime,
    int? durationMinutes,
    String? learningMethod,
    String? meetingLocation,
    String? meetingLink,
    String? status,
    DateTime? updatedAt,
  }) {
    return SessionModel(
      sessionId: sessionId,
      exchangeId: exchangeId,
      proposedBy: proposedBy,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      startTime: startTime ?? this.startTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      learningMethod: learningMethod ?? this.learningMethod,
      meetingLocation: meetingLocation ?? this.meetingLocation,
      meetingLink: meetingLink ?? this.meetingLink,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
