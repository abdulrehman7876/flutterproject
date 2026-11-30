import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../models/review_model.dart';

/// Repository managing peer reviews and 5-star ratings in Firestore
class ReviewRepository {
  final FirebaseFirestore _firestore;

  ReviewRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _reviewsCollection =>
      _firestore.collection(AppConstants.reviewsCollection);

  CollectionReference get _notificationsCollection =>
      _firestore.collection(AppConstants.notificationsCollection);

  Future<void> addReview(ReviewModel review) async {
    // Prevent duplicate review by same reviewer for same exchange
    final existing = await _reviewsCollection
        .where('exchangeId', isEqualTo: review.exchangeId)
        .where('reviewerId', isEqualTo: review.reviewerId)
        .get();

    if (existing.docs.isNotEmpty) {
      throw 'You have already submitted a review for this exchange.';
    }

    final batch = _firestore.batch();
    final docRef = _reviewsCollection.doc(review.reviewId.isNotEmpty ? review.reviewId : null);

    final finalReview = ReviewModel(
      reviewId: docRef.id,
      exchangeId: review.exchangeId,
      reviewerId: review.reviewerId,
      reviewerName: review.reviewerName,
      reviewerPhoto: review.reviewerPhoto,
      revieweeId: review.revieweeId,
      rating: review.rating,
      comment: review.comment,
      createdAt: DateTime.now(),
    );

    batch.set(docRef, finalReview.toMap());

    // Send notification to reviewee
    final notifRef = _notificationsCollection.doc();
    batch.set(notifRef, {
      'notificationId': notifRef.id,
      'userId': review.revieweeId,
      'title': 'New Review Received! ⭐',
      'body': '${review.reviewerName} rated you ${review.rating.toStringAsFixed(1)} stars.',
      'type': AppConstants.notifNewReview,
      'relatedId': docRef.id,
      'isRead': false,
      'createdAt': Timestamp.now(),
    });

    await batch.commit();
  }

  Stream<List<ReviewModel>> watchStudentReviews(String studentId) {
    return _reviewsCollection
        .where('revieweeId', isEqualTo: studentId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => ReviewModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<List<ReviewModel>> getStudentReviews(String studentId) async {
    final snapshot = await _reviewsCollection
        .where('revieweeId', isEqualTo: studentId)
        .get();
    final list = snapshot.docs
        .map((doc) => ReviewModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<bool> hasReviewed(String exchangeId, String reviewerId) async {
    final query = await _reviewsCollection
        .where('exchangeId', isEqualTo: exchangeId)
        .where('reviewerId', isEqualTo: reviewerId)
        .get();
    return query.docs.isNotEmpty;
  }

  Future<double> getAverageRating(String studentId) async {
    final reviews = await getStudentReviews(studentId);
    if (reviews.isEmpty) return 0.0;
    final total = reviews.fold<double>(0.0, (acc, r) => acc + r.rating);
    return total / reviews.length;
  }
}
