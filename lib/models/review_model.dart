import 'package:cloud_firestore/cloud_firestore.dart';

/// Review Model representing items in the `reviews` collection
class ReviewModel {
  final String reviewId;
  final String exchangeId;
  final String reviewerId;
  final String reviewerName;
  final String? reviewerPhoto;
  final String revieweeId;
  final double rating; // 1.0 to 5.0
  final String comment;
  final DateTime createdAt;

  const ReviewModel({
    required this.reviewId,
    required this.exchangeId,
    required this.reviewerId,
    required this.reviewerName,
    this.reviewerPhoto,
    required this.revieweeId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'reviewId': reviewId,
      'exchangeId': exchangeId,
      'reviewerId': reviewerId,
      'reviewerName': reviewerName,
      'reviewerPhoto': reviewerPhoto,
      'revieweeId': revieweeId,
      'rating': rating,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ReviewModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      return DateTime.now();
    }

    return ReviewModel(
      reviewId: docId,
      exchangeId: map['exchangeId'] as String? ?? '',
      reviewerId: map['reviewerId'] as String? ?? '',
      reviewerName: map['reviewerName'] as String? ?? 'Anonymous Student',
      reviewerPhoto: map['reviewerPhoto'] as String?,
      revieweeId: map['revieweeId'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 5.0,
      comment: map['comment'] as String? ?? '',
      createdAt: parseDate(map['createdAt']),
    );
  }
}
