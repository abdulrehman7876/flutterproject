import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../models/report_model.dart';

/// Repository managing community safety, reporting, blocking, and admin moderation
class ModerationRepository {
  final FirebaseFirestore _firestore;

  ModerationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _reportsCollection =>
      _firestore.collection(AppConstants.reportsCollection);

  CollectionReference get _blockedCollection =>
      _firestore.collection(AppConstants.blockedUsersCollection);

  CollectionReference get _usersCollection =>
      _firestore.collection(AppConstants.usersCollection);

  Future<void> reportUser(ReportModel report) async {
    final docRef = _reportsCollection.doc(report.reportId.isNotEmpty ? report.reportId : null);
    final finalReport = ReportModel(
      reportId: docRef.id,
      reporterId: report.reporterId,
      reportedUserId: report.reportedUserId,
      reportedContentId: report.reportedContentId,
      reason: report.reason,
      description: report.description,
      status: 'pending',
      createdAt: DateTime.now(),
    );
    await docRef.set(finalReport.toMap());
  }

  Future<void> blockUser(String blockerId, String blockedUserId) async {
    if (blockerId == blockedUserId) return;
    final docId = '${blockerId}_$blockedUserId';
    await _blockedCollection.doc(docId).set({
      'blockerId': blockerId,
      'blockedUserId': blockedUserId,
      'createdAt': Timestamp.now(),
    });
  }

  Future<void> unblockUser(String blockerId, String blockedUserId) async {
    final docId = '${blockerId}_$blockedUserId';
    await _blockedCollection.doc(docId).delete();
  }

  Stream<List<BlockedUserModel>> watchBlockedUsers(String blockerId) {
    return _blockedCollection
        .where('blockerId', isEqualTo: blockerId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                BlockedUserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  Future<bool> isUserBlocked(String blockerId, String targetUserId) async {
    final docId = '${blockerId}_$targetUserId';
    final doc = await _blockedCollection.doc(docId).get();
    return doc.exists;
  }

  // Admin moderation features
  Stream<List<ReportModel>> watchReports() {
    return _reportsCollection.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => ReportModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> updateReportStatus(String reportId, String status) async {
    await _reportsCollection.doc(reportId).update({'status': status});
  }

  Future<void> suspendUser(String userId, bool suspend) async {
    await _usersCollection.doc(userId).update({
      'isActive': !suspend,
      'updatedAt': Timestamp.now(),
    });
  }
}
