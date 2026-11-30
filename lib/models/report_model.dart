import 'package:cloud_firestore/cloud_firestore.dart';

/// Report Model representing items in the `reports` collection
class ReportModel {
  final String reportId;
  final String reporterId;
  final String reportedUserId;
  final String reportedContentId;
  final String reason;
  final String description;
  final String status; // 'pending', 'reviewed', 'dismissed', 'resolved'
  final DateTime createdAt;

  const ReportModel({
    required this.reportId,
    required this.reporterId,
    required this.reportedUserId,
    this.reportedContentId = '',
    required this.reason,
    this.description = '',
    this.status = 'pending',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'reportId': reportId,
      'reporterId': reporterId,
      'reportedUserId': reportedUserId,
      'reportedContentId': reportedContentId,
      'reason': reason,
      'description': description,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ReportModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      return DateTime.now();
    }

    return ReportModel(
      reportId: docId,
      reporterId: map['reporterId'] as String? ?? '',
      reportedUserId: map['reportedUserId'] as String? ?? '',
      reportedContentId: map['reportedContentId'] as String? ?? '',
      reason: map['reason'] as String? ?? 'Inappropriate Behavior',
      description: map['description'] as String? ?? '',
      status: map['status'] as String? ?? 'pending',
      createdAt: parseDate(map['createdAt']),
    );
  }

  ReportModel copyWith({
    String? status,
  }) {
    return ReportModel(
      reportId: reportId,
      reporterId: reporterId,
      reportedUserId: reportedUserId,
      reportedContentId: reportedContentId,
      reason: reason,
      description: description,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}

/// Blocked User Model representing relationships in the `blockedUsers` collection
class BlockedUserModel {
  final String id;
  final String blockerId;
  final String blockedUserId;
  final DateTime createdAt;

  const BlockedUserModel({
    required this.id,
    required this.blockerId,
    required this.blockedUserId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'blockerId': blockerId,
      'blockedUserId': blockedUserId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory BlockedUserModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      return DateTime.now();
    }

    return BlockedUserModel(
      id: docId,
      blockerId: map['blockerId'] as String? ?? '',
      blockedUserId: map['blockedUserId'] as String? ?? '',
      createdAt: parseDate(map['createdAt']),
    );
  }
}
