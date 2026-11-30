import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../models/skill_model.dart';

/// Repository managing skills (Teaching & Learning) in Firestore
class SkillRepository {
  final FirebaseFirestore _firestore;

  SkillRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _skillsCollection =>
      _firestore.collection(AppConstants.skillsCollection);

  /// Adds a skill while preventing duplicate skill names for the same user and type
  Future<void> addSkill(SkillModel skill) async {
    final existing = await _skillsCollection
        .where('userId', isEqualTo: skill.userId)
        .where('skillType', isEqualTo: skill.skillType)
        .get();

    final isDuplicate = existing.docs.any((doc) {
      final name = (doc.data() as Map<String, dynamic>)['skillName'] as String?;
      return name != null && name.trim().toLowerCase() == skill.skillName.trim().toLowerCase();
    });

    if (isDuplicate) {
      throw 'You have already added "${skill.skillName}" to your ${skill.skillType} skills.';
    }

    final docRef = _skillsCollection.doc(skill.skillId.isNotEmpty ? skill.skillId : null);
    final skillWithId = SkillModel(
      skillId: docRef.id,
      userId: skill.userId,
      skillName: skill.skillName.trim(),
      category: skill.category,
      description: skill.description.trim(),
      proficiencyLevel: skill.proficiencyLevel,
      skillType: skill.skillType,
      createdAt: skill.createdAt,
    );
    await docRef.set(skillWithId.toMap());
  }

  Future<void> updateSkill(SkillModel skill) async {
    await _skillsCollection.doc(skill.skillId).update(skill.toMap());
  }

  Future<void> deleteSkill(String skillId) async {
    await _skillsCollection.doc(skillId).delete();
  }

  Stream<List<SkillModel>> watchUserSkills(String userId) {
    return _skillsCollection
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SkillModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  Future<List<SkillModel>> getUserSkills(String userId) async {
    final snapshot = await _skillsCollection.where('userId', isEqualTo: userId).get();
    return snapshot.docs
        .map((doc) => SkillModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<List<SkillModel>> getTeachingSkills(String userId) async {
    final snapshot = await _skillsCollection
        .where('userId', isEqualTo: userId)
        .where('skillType', isEqualTo: 'teaching')
        .get();
    return snapshot.docs
        .map((doc) => SkillModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<List<SkillModel>> getLearningSkills(String userId) async {
    final snapshot = await _skillsCollection
        .where('userId', isEqualTo: userId)
        .where('skillType', isEqualTo: 'learning')
        .get();
    return snapshot.docs
        .map((doc) => SkillModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Stream<List<SkillModel>> watchAllSkills() {
    return _skillsCollection.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => SkillModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Future<List<SkillModel>> getAllSkills() async {
    final snapshot = await _skillsCollection.get();
    return snapshot.docs
        .map((doc) => SkillModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  /// Calculates top popular skills across all users
  Future<List<String>> getPopularSkills() async {
    final snapshot = await _skillsCollection.get();
    final counts = <String, int>{};
    for (final doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final name = data['skillName'] as String?;
      if (name != null && name.trim().isNotEmpty) {
        final normalized = name.trim();
        counts[normalized] = (counts[normalized] ?? 0) + 1;
      }
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.map((e) => e.key).take(8).toList();
  }
}
