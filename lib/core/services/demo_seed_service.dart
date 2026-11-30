import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/skill_model.dart';
import '../../models/user_model.dart';
import '../constants/app_constants.dart';

/// Service that seeds realistic pre-registered demo students and their skills
/// into Cloud Firestore so the Home & Explore screens are populated right away.
class DemoSeedService {
  DemoSeedService._();

  static bool _hasAttemptedAutoSeed = false;

  /// Automatically seeds demo students once per app session if no other
  /// students exist in Firestore yet.
  static Future<void> seedIfEmpty({String? currentUid}) async {
    if (_hasAttemptedAutoSeed) return;
    _hasAttemptedAutoSeed = true;

    try {
      final firestore = FirebaseFirestore.instance;
      // Check if at least one demo student already exists
      final existingDemo = await firestore
          .collection(AppConstants.usersCollection)
          .doc('demo_sarah')
          .get();

      if (!existingDemo.exists) {
        await seedDemoStudents();
      }
    } catch (_) {
      // Silently ignore if offline or unauthenticated; user can retry from Settings
    }
  }

  /// Inserts 6 pre-registered sample university students and their skills
  /// into Firestore using deterministic IDs (idempotent: skips existing docs).
  static Future<int> seedDemoStudents() async {
    final firestore = FirebaseFirestore.instance;
    final now = DateTime.now();
    int createdCount = 0;

    final demoStudents = <UserModel>[
      UserModel(
        uid: 'demo_sarah',
        fullName: 'Sarah Jenkins',
        email: 'sarah.jenkins@stanford.edu',
        university: 'Stanford University',
        department: 'Computer Science',
        semester: 'Semester 5',
        bio:
            'Passionate Flutter & mobile app developer. Love building cross-platform apps and looking to learn UI/UX design!',
        availability: 'Weekends',
        preferredLearningMethod: 'Online',
        location: 'Palo Alto Campus',
        role: AppConstants.roleStudent,
        isEmailVerified: true,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      UserModel(
        uid: 'demo_alex',
        fullName: 'Alex Chen',
        email: 'alex.chen@mit.edu',
        university: 'MIT',
        department: 'Media Arts & Design',
        semester: 'Semester 6',
        bio:
            'UI/UX designer & Figma mentor on campus. Eager to learn Flutter so I can turn my wireframes into live mobile apps!',
        availability: 'Weekdays Evening',
        preferredLearningMethod: 'Both',
        location: 'Building 14',
        role: AppConstants.roleStudent,
        isEmailVerified: true,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      UserModel(
        uid: 'demo_fatima',
        fullName: 'Fatima Zahra',
        email: 'fatima.zahra@nust.edu.pk',
        university: 'NUST',
        department: 'Software Engineering',
        semester: 'Semester 4',
        bio:
            'Full-stack web developer working with React and Node.js. Want to master Python for Machine Learning projects.',
        availability: 'Flexible',
        preferredLearningMethod: 'Online',
        location: 'SEECS Block',
        role: AppConstants.roleStudent,
        isEmailVerified: true,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now,
      ),
      UserModel(
        uid: 'demo_hamza',
        fullName: 'Hamza Malik',
        email: 'hamza.malik@nu.edu.pk',
        university: 'FAST-NUCES',
        department: 'Artificial Intelligence',
        semester: 'Semester 7',
        bio:
            'AI & Data Science student. Happy to teach Python and Pandas in exchange for Digital Marketing or Public Speaking.',
        availability: 'Weekends',
        preferredLearningMethod: 'In-Person',
        location: 'Main Library',
        role: AppConstants.roleStudent,
        isEmailVerified: true,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now,
      ),
      UserModel(
        uid: 'demo_emily',
        fullName: 'Emily Watson',
        email: 'emily.watson@berkeley.edu',
        university: 'UC Berkeley',
        department: 'Business Administration',
        semester: 'Semester 5',
        bio:
            'Marketing major & student startup founder. Can teach SEO and pitching; looking for Graphic Design & Video Editing.',
        availability: 'Weekdays Afternoon',
        preferredLearningMethod: 'Both',
        location: 'Haas Courtyard',
        role: AppConstants.roleStudent,
        isEmailVerified: true,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
      ),
      UserModel(
        uid: 'demo_omar',
        fullName: 'Omar Farooq',
        email: 'omar.farooq@lums.edu.pk',
        university: 'LUMS',
        department: 'Electrical Engineering',
        semester: 'Semester 6',
        bio:
            'Photographer and video editor for the campus media society. Want to learn Web Development and JavaScript.',
        availability: 'Weekdays Evening',
        preferredLearningMethod: 'Online',
        location: 'SDSB Wing',
        role: AppConstants.roleStudent,
        isEmailVerified: true,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    final demoSkills = <SkillModel>[
      // Sarah
      SkillModel(
        skillId: 'demo_skill_sarah_1',
        userId: 'demo_sarah',
        skillName: 'Flutter',
        category: 'Mobile Development',
        description: 'Cross-platform mobile apps with Riverpod & Firebase.',
        proficiencyLevel: 'Advanced',
        skillType: 'teaching',
        createdAt: now,
      ),
      SkillModel(
        skillId: 'demo_skill_sarah_2',
        userId: 'demo_sarah',
        skillName: 'Dart',
        category: 'Programming',
        description: 'OOP, async/await, and clean state architecture.',
        proficiencyLevel: 'Advanced',
        skillType: 'teaching',
        createdAt: now,
      ),
      SkillModel(
        skillId: 'demo_skill_sarah_3',
        userId: 'demo_sarah',
        skillName: 'UI/UX Design',
        category: 'UI/UX Design',
        description: 'Want to learn mobile wireframing and Figma components.',
        proficiencyLevel: 'Beginner',
        skillType: 'learning',
        createdAt: now,
      ),

      // Alex
      SkillModel(
        skillId: 'demo_skill_alex_1',
        userId: 'demo_alex',
        skillName: 'Figma',
        category: 'UI/UX Design',
        description: 'Auto-layout, design systems, and interactive prototypes.',
        proficiencyLevel: 'Advanced',
        skillType: 'teaching',
        createdAt: now,
      ),
      SkillModel(
        skillId: 'demo_skill_alex_2',
        userId: 'demo_alex',
        skillName: 'Graphic Design',
        category: 'Graphic Design',
        description: 'Typography, branding, posters, and vector art.',
        proficiencyLevel: 'Intermediate',
        skillType: 'teaching',
        createdAt: now,
      ),
      SkillModel(
        skillId: 'demo_skill_alex_3',
        userId: 'demo_alex',
        skillName: 'Flutter',
        category: 'Mobile Development',
        description: 'Want to build real Android apps from my Figma designs.',
        proficiencyLevel: 'Beginner',
        skillType: 'learning',
        createdAt: now,
      ),

      // Fatima
      SkillModel(
        skillId: 'demo_skill_fatima_1',
        userId: 'demo_fatima',
        skillName: 'React',
        category: 'Web Development',
        description: 'Modern React hooks, routing, and responsive UI.',
        proficiencyLevel: 'Intermediate',
        skillType: 'teaching',
        createdAt: now,
      ),
      SkillModel(
        skillId: 'demo_skill_fatima_2',
        userId: 'demo_fatima',
        skillName: 'Python',
        category: 'Programming',
        description: 'Looking to learn Python for Machine Learning.',
        proficiencyLevel: 'Beginner',
        skillType: 'learning',
        createdAt: now,
      ),

      // Hamza
      SkillModel(
        skillId: 'demo_skill_hamza_1',
        userId: 'demo_hamza',
        skillName: 'Python',
        category: 'Programming',
        description: 'Data structures, automation, and clean Pythonic code.',
        proficiencyLevel: 'Advanced',
        skillType: 'teaching',
        createdAt: now,
      ),
      SkillModel(
        skillId: 'demo_skill_hamza_2',
        userId: 'demo_hamza',
        skillName: 'Data Science',
        category: 'Data Science',
        description: 'Pandas, NumPy, and data visualization.',
        proficiencyLevel: 'Intermediate',
        skillType: 'teaching',
        createdAt: now,
      ),
      SkillModel(
        skillId: 'demo_skill_hamza_3',
        userId: 'demo_hamza',
        skillName: 'Digital Marketing',
        category: 'Digital Marketing',
        description: 'Want to learn SEO and product launch marketing.',
        proficiencyLevel: 'Beginner',
        skillType: 'learning',
        createdAt: now,
      ),

      // Emily
      SkillModel(
        skillId: 'demo_skill_emily_1',
        userId: 'demo_emily',
        skillName: 'Digital Marketing',
        category: 'Digital Marketing',
        description: 'SEO, social media growth, and content strategy.',
        proficiencyLevel: 'Advanced',
        skillType: 'teaching',
        createdAt: now,
      ),
      SkillModel(
        skillId: 'demo_skill_emily_2',
        userId: 'demo_emily',
        skillName: 'Public Speaking',
        category: 'Communication Skills',
        description: 'Startup pitching and confident presentations.',
        proficiencyLevel: 'Advanced',
        skillType: 'teaching',
        createdAt: now,
      ),
      SkillModel(
        skillId: 'demo_skill_emily_3',
        userId: 'demo_emily',
        skillName: 'Graphic Design',
        category: 'Graphic Design',
        description: 'Need help designing social media banners & pitch decks.',
        proficiencyLevel: 'Beginner',
        skillType: 'learning',
        createdAt: now,
      ),

      // Omar
      SkillModel(
        skillId: 'demo_skill_omar_1',
        userId: 'demo_omar',
        skillName: 'Video Editing',
        category: 'Video Editing',
        description: 'Premiere Pro cuts, color grading, and motion titles.',
        proficiencyLevel: 'Advanced',
        skillType: 'teaching',
        createdAt: now,
      ),
      SkillModel(
        skillId: 'demo_skill_omar_2',
        userId: 'demo_omar',
        skillName: 'Photography',
        category: 'Photography',
        description: 'Portrait lighting and Lightroom editing.',
        proficiencyLevel: 'Intermediate',
        skillType: 'teaching',
        createdAt: now,
      ),
      SkillModel(
        skillId: 'demo_skill_omar_3',
        userId: 'demo_omar',
        skillName: 'React',
        category: 'Web Development',
        description: 'Want to build an online portfolio website.',
        proficiencyLevel: 'Beginner',
        skillType: 'learning',
        createdAt: now,
      ),
    ];

    for (final student in demoStudents) {
      final docRef =
          firestore.collection(AppConstants.usersCollection).doc(student.uid);
      final snap = await docRef.get();
      if (!snap.exists) {
        final data = student.toMap()..['isDemo'] = true;
        await docRef.set(data);
        createdCount++;
      }
    }

    for (final skill in demoSkills) {
      final docRef =
          firestore.collection(AppConstants.skillsCollection).doc(skill.skillId);
      final snap = await docRef.get();
      if (!snap.exists) {
        final data = skill.toMap()..['isDemo'] = true;
        await docRef.set(data);
      }
    }

    return createdCount;
  }
}
