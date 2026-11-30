import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../models/user_model.dart';

/// Repository managing student user profiles in Firestore
class UserRepository {
  final FirebaseFirestore _firestore;

  UserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _usersCollection =>
      _firestore.collection(AppConstants.usersCollection);

  Future<void> createUser(UserModel user) async {
    await _usersCollection.doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _usersCollection.doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Stream<UserModel?> watchUser(String uid) {
    return _usersCollection.doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    });
  }

  Future<void> updateUser(UserModel user) async {
    await _usersCollection.doc(user.uid).update(user.toMap());
  }

  Future<void> updateProfileImage(String uid, String imageUrl) async {
    await _usersCollection.doc(uid).update({
      'profileImage': imageUrl,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<void> updateEmailVerified(String uid, bool isVerified) async {
    await _usersCollection.doc(uid).update({
      'isEmailVerified': isVerified,
      'updatedAt': Timestamp.now(),
    });
  }

  Stream<List<UserModel>> watchAllStudents({String? excludeUid}) {
    return _usersCollection
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
      if (excludeUid != null) {
        list.removeWhere((u) => u.uid == excludeUid);
      }
      return list;
    });
  }

  Future<List<UserModel>> getAllStudents({String? excludeUid}) async {
    final snapshot = await _usersCollection.where('isActive', isEqualTo: true).get();
    final list = snapshot.docs
        .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
    if (excludeUid != null) {
      list.removeWhere((u) => u.uid == excludeUid);
    }
    return list;
  }

  Future<void> deleteUserData(String uid) async {
    final batch = _firestore.batch();

    // 1. Delete user profile doc
    batch.delete(_usersCollection.doc(uid));

    // 2. Delete user's skills
    final skillsSnapshot = await _firestore
        .collection(AppConstants.skillsCollection)
        .where('userId', isEqualTo: uid)
        .get();
    for (final doc in skillsSnapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }
}
