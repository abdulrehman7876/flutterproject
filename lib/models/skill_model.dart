import 'package:cloud_firestore/cloud_firestore.dart';

/// Skill Model representing items in the `skills` collection
class SkillModel {
  final String skillId;
  final String userId;
  final String skillName;
  final String category;
  final String description;
  final String proficiencyLevel; // 'Beginner', 'Intermediate', 'Advanced'
  final String skillType; // 'teaching' or 'learning'
  final DateTime createdAt;

  const SkillModel({
    required this.skillId,
    required this.userId,
    required this.skillName,
    required this.category,
    this.description = '',
    required this.proficiencyLevel,
    required this.skillType,
    required this.createdAt,
  });

  bool get isTeaching => skillType == 'teaching';
  bool get isLearning => skillType == 'learning';

  Map<String, dynamic> toMap() {
    return {
      'skillId': skillId,
      'userId': userId,
      'skillName': skillName,
      'category': category,
      'description': description,
      'proficiencyLevel': proficiencyLevel,
      'skillType': skillType,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory SkillModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      return DateTime.now();
    }

    return SkillModel(
      skillId: docId,
      userId: map['userId'] as String? ?? '',
      skillName: map['skillName'] as String? ?? '',
      category: map['category'] as String? ?? 'Other',
      description: map['description'] as String? ?? '',
      proficiencyLevel: map['proficiencyLevel'] as String? ?? 'Beginner',
      skillType: map['skillType'] as String? ?? 'teaching',
      createdAt: parseDate(map['createdAt']),
    );
  }

  SkillModel copyWith({
    String? skillName,
    String? category,
    String? description,
    String? proficiencyLevel,
    String? skillType,
  }) {
    return SkillModel(
      skillId: skillId,
      userId: userId,
      skillName: skillName ?? this.skillName,
      category: category ?? this.category,
      description: description ?? this.description,
      proficiencyLevel: proficiencyLevel ?? this.proficiencyLevel,
      skillType: skillType ?? this.skillType,
      createdAt: createdAt,
    );
  }
}
