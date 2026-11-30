import 'package:cloud_firestore/cloud_firestore.dart';

/// Student User Model representing the `users` collection
class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String? profileImage;
  final String university;
  final String department;
  final String semester;
  final String bio;
  final String availability;
  final String preferredLearningMethod;
  final String location;
  final String role; // 'student' or 'admin'
  final bool isEmailVerified;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    this.profileImage,
    required this.university,
    required this.department,
    required this.semester,
    this.bio = '',
    this.availability = 'Flexible',
    this.preferredLearningMethod = 'Both',
    this.location = '',
    this.role = 'student',
    this.isEmailVerified = false,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isAdmin => role == 'admin';

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) return 'S';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  /// Calculates profile completion percentage (0 - 100)
  int get profileCompletionPercentage {
    int score = 0;
    if (fullName.isNotEmpty) score += 20;
    if (university.isNotEmpty) score += 15;
    if (department.isNotEmpty) score += 15;
    if (semester.isNotEmpty) score += 10;
    if (bio.trim().isNotEmpty) score += 15;
    if (profileImage != null && profileImage!.isNotEmpty) score += 15;
    if (location.trim().isNotEmpty) score += 10;
    return score.clamp(0, 100);
  }

  bool get isProfileComplete => profileCompletionPercentage >= 80;

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'profileImage': profileImage,
      'university': university,
      'department': department,
      'semester': semester,
      'bio': bio,
      'availability': availability,
      'preferredLearningMethod': preferredLearningMethod,
      'location': location,
      'role': role,
      'isEmailVerified': isEmailVerified,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      return DateTime.now();
    }

    return UserModel(
      uid: docId,
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      profileImage: map['profileImage'] as String?,
      university: map['university'] as String? ?? '',
      department: map['department'] as String? ?? '',
      semester: map['semester'] as String? ?? '',
      bio: map['bio'] as String? ?? '',
      availability: map['availability'] as String? ?? 'Flexible',
      preferredLearningMethod: map['preferredLearningMethod'] as String? ?? 'Both',
      location: map['location'] as String? ?? '',
      role: map['role'] as String? ?? 'student',
      isEmailVerified: map['isEmailVerified'] as bool? ?? false,
      isActive: map['isActive'] as bool? ?? true,
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
    );
  }

  UserModel copyWith({
    String? fullName,
    String? email,
    String? profileImage,
    String? university,
    String? department,
    String? semester,
    String? bio,
    String? availability,
    String? preferredLearningMethod,
    String? location,
    String? role,
    bool? isEmailVerified,
    bool? isActive,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      university: university ?? this.university,
      department: department ?? this.department,
      semester: semester ?? this.semester,
      bio: bio ?? this.bio,
      availability: availability ?? this.availability,
      preferredLearningMethod: preferredLearningMethod ?? this.preferredLearningMethod,
      location: location ?? this.location,
      role: role ?? this.role,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
