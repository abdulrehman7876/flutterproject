import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillbridge/core/services/matching_service.dart';
import 'package:skillbridge/core/utils/validators.dart';
import 'package:skillbridge/core/widgets/custom_button.dart';
import 'package:skillbridge/core/widgets/rating_stars.dart';
import 'package:skillbridge/core/widgets/skill_chip.dart';
import 'package:skillbridge/models/exchange_model.dart';
import 'package:skillbridge/models/skill_model.dart';
import 'package:skillbridge/models/user_model.dart';

void main() {
  group('Validators Unit Tests', () {
    test('Validates required fields correctly', () {
      expect(Validators.requiredField(null), isNotNull);
      expect(Validators.requiredField(''), isNotNull);
      expect(Validators.requiredField('   '), isNotNull);
      expect(Validators.requiredField('Valid Value'), isNull);
    });

    test('Validates university emails correctly', () {
      expect(Validators.universityEmail(null), isNotNull);
      expect(Validators.universityEmail('invalid-email'), isNotNull);
      expect(Validators.universityEmail('student@stanford.edu'), isNull);
      expect(Validators.universityEmail('alex@mit.edu'), isNull);
      expect(Validators.universityEmail('user@campus.ac.uk'), isNull);
    });

    test('Validates passwords correctly', () {
      expect(Validators.password(null), isNotNull);
      expect(Validators.password('12345'), isNotNull); // < 6 chars
      expect(Validators.password('123456'), isNull); // >= 6 chars
      expect(Validators.password('securePassword123'), isNull);
    });

    test('Validates password confirmation correctly', () {
      expect(Validators.confirmPassword('pass1', 'pass2'), isNotNull);
      expect(Validators.confirmPassword('secret123', 'secret123'), isNull);
    });
  });

  group('Data Models Tests', () {
    test('UserModel calculates profile completion percentage properly', () {
      final user = UserModel(
        uid: 'user_123',
        fullName: 'Jane Doe',
        email: 'jane@mit.edu',
        university: 'MIT',
        department: 'EECS',
        semester: 'Fall 2026',
        bio: 'Passionate about mobile apps and UI/UX design.',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(user.profileCompletionPercentage, greaterThan(60));
      expect(user.initials, 'JD');
    });

    test('ExchangeModel correctly determines partner and completion confirmation', () {
      final exchange = ExchangeModel(
        exchangeId: 'ex_1',
        requestId: 'req_1',
        studentOneId: 'student_a',
        studentTwoId: 'student_b',
        studentOneSkill: {'skillName': 'Flutter'},
        studentTwoSkill: {'skillName': 'Graphic Design'},
        studentOneCompleted: true,
        studentTwoCompleted: false,
        createdAt: DateTime.now(),
      );

      expect(exchange.isParticipant('student_a'), isTrue);
      expect(exchange.isParticipant('student_b'), isTrue);
      expect(exchange.isParticipant('student_c'), isFalse);
      expect(exchange.getPartnerId('student_a'), 'student_b');
      expect(exchange.getPartnerId('student_b'), 'student_a');
      expect(exchange.hasUserConfirmedCompletion('student_a'), isTrue);
      expect(exchange.hasUserConfirmedCompletion('student_b'), isFalse);
    });
  });

  group('Skill Matching Engine Tests', () {
    test('Correctly identifies mutual complementary match and ranks at the top', () {
      // Student A (Current User): Teaches Flutter, Wants Graphic Design
      final studentA = UserModel(
        uid: 'user_a',
        fullName: 'Alice Walker',
        email: 'alice@stanford.edu',
        university: 'Stanford',
        department: 'Computer Science',
        semester: 'Semester 4',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final userATeaching = [
        SkillModel(
          skillId: 's1',
          userId: 'user_a',
          skillName: 'Flutter',
          category: 'Mobile Development',
          proficiencyLevel: 'Advanced',
          skillType: 'teaching',
          createdAt: DateTime.now(),
        ),
      ];

      final userALearning = [
        SkillModel(
          skillId: 's2',
          userId: 'user_a',
          skillName: 'Graphic Design',
          category: 'Graphic Design',
          proficiencyLevel: 'Beginner',
          skillType: 'learning',
          createdAt: DateTime.now(),
        ),
      ];

      // Student B: Teaches Graphic Design, Wants Flutter (Perfect Mutual Match!)
      final studentB = UserModel(
        uid: 'user_b',
        fullName: 'Bob Ross',
        email: 'bob@stanford.edu',
        university: 'Stanford',
        department: 'Art & Design',
        semester: 'Semester 4',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Student C: Teaches Python, Wants Flutter (Only partial match)
      final studentC = UserModel(
        uid: 'user_c',
        fullName: 'Charlie Green',
        email: 'charlie@berkeley.edu',
        university: 'Berkeley',
        department: 'Data Science',
        semester: 'Semester 2',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final allSkills = [
        ...userATeaching,
        ...userALearning,
        SkillModel(
          skillId: 's3',
          userId: 'user_b',
          skillName: 'Graphic Design',
          category: 'Graphic Design',
          proficiencyLevel: 'Advanced',
          skillType: 'teaching',
          createdAt: DateTime.now(),
        ),
        SkillModel(
          skillId: 's4',
          userId: 'user_b',
          skillName: 'Flutter',
          category: 'Mobile Development',
          proficiencyLevel: 'Beginner',
          skillType: 'learning',
          createdAt: DateTime.now(),
        ),
        SkillModel(
          skillId: 's5',
          userId: 'user_c',
          skillName: 'Python',
          category: 'Programming',
          proficiencyLevel: 'Advanced',
          skillType: 'teaching',
          createdAt: DateTime.now(),
        ),
        SkillModel(
          skillId: 's6',
          userId: 'user_c',
          skillName: 'Flutter',
          category: 'Mobile Development',
          proficiencyLevel: 'Beginner',
          skillType: 'learning',
          createdAt: DateTime.now(),
        ),
      ];

      final matches = MatchingService.calculateMatches(
        currentUser: studentA,
        currentUserTeachingSkills: userATeaching,
        currentUserLearningSkills: userALearning,
        candidateStudents: [studentB, studentC],
        allSkills: allSkills,
      );

      expect(matches.length, 2);
      // Student B should be the #1 ranked match with isMutualMatch = true
      expect(matches.first.student.uid, 'user_b');
      expect(matches.first.isMutualMatch, isTrue);
      expect(matches.first.sameUniversity, isTrue);
      expect(matches.first.matchScore, greaterThan(matches[1].matchScore));

      // Student C should be a partial match
      expect(matches[1].student.uid, 'user_c');
      expect(matches[1].isMutualMatch, isFalse);
      expect(matches[1].isPartialMatch, isTrue);
    });
  });

  group('Widget Tests', () {
    testWidgets('CustomButton renders label, handles onTap and loading state', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomButton(
              text: 'Propose Exchange',
              onPressed: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Propose Exchange'), findsOneWidget);
      await tester.tap(find.text('Propose Exchange'));
      expect(tapped, isTrue);

      // Loading state
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomButton(
              text: 'Propose Exchange',
              isLoading: true,
              onPressed: null,
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('SkillChip displays skill name, proficiency, and category', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SkillChip(
              skillName: 'Flutter Development',
              proficiencyLevel: 'Advanced',
              category: 'Mobile Development',
              type: SkillChipType.teaching,
            ),
          ),
        ),
      );

      expect(find.text('Flutter Development'), findsOneWidget);
      expect(find.text('Advanced'), findsOneWidget);
    });

    testWidgets('RatingStars renders 5 stars and handles interaction', (tester) async {
      int selectedRating = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RatingStars(
              rating: 4.0,
              isInteractive: true,
              onRatingSelected: (val) => selectedRating = val,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.star_rounded), findsNWidgets(4));
      expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(1));

      // Tap the 5th star
      await tester.tap(find.byIcon(Icons.star_outline_rounded));
      expect(selectedRating, 5);
    });
  });
}
