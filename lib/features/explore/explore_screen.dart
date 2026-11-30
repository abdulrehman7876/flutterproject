import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/skeleton_loader.dart';
import '../../core/widgets/student_card.dart';
import '../../models/skill_model.dart';
import '../exchange_requests/send_request_dialog.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  final String? initialSkillQuery;

  const ExploreScreen({super.key, this.initialSkillQuery});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String? _filterUniversity;
  String? _filterLearningMethod;
  String? _filterAvailability;
  bool _sortByNewest = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialSkillQuery != null && widget.initialSkillQuery!.isNotEmpty) {
      _searchController.text = widget.initialSkillQuery!;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedCategory = 'All';
      _filterUniversity = null;
      _filterLearningMethod = null;
      _filterAvailability = null;
      _sortByNewest = true;
    });
  }

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.borderLight,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter Students',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              _filterUniversity = null;
                              _filterLearningMethod = null;
                              _filterAvailability = null;
                            });
                            setState(() {
                              _filterUniversity = null;
                              _filterLearningMethod = null;
                              _filterAvailability = null;
                            });
                          },
                          child: const Text('Reset All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Learning Method
                    const Text('Learning Method', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: ['All', ...AppConstants.learningMethods].map((method) {
                        final isSelected = (_filterLearningMethod ?? 'All') == method;
                        return ChoiceChip(
                          label: Text(method),
                          selected: isSelected,
                          onSelected: (selected) {
                            setModalState(() {
                              _filterLearningMethod = method == 'All' ? null : method;
                            });
                            setState(() {
                              _filterLearningMethod = method == 'All' ? null : method;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Availability
                    const Text('Availability', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: ['All', ...AppConstants.availabilityOptions].map((avail) {
                        final isSelected = (_filterAvailability ?? 'All') == avail;
                        return ChoiceChip(
                          label: Text(avail),
                          selected: isSelected,
                          onSelected: (selected) {
                            setModalState(() {
                              _filterAvailability = avail == 'All' ? null : avail;
                            });
                            setState(() {
                              _filterAvailability = avail == 'All' ? null : avail;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    CustomButton(
                      text: 'Apply Filters',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(allStudentsProvider);
    final allSkills = ref.watch(allSkillsProvider).value ?? [];
    final currentUserId = ref.watch(currentUserIdProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Explore Skills & Peers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Filters',
            onPressed: _showFilterModal,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by skill or student name...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                          });
                        },
                      )
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),

          // Categories Horizontal Chips
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: AppConstants.skillCategories.length + 1,
              separatorBuilder: (_, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final categoryName =
                    index == 0 ? 'All' : AppConstants.skillCategories[index - 1];
                final isSelected = _selectedCategory == categoryName;

                return ChoiceChip(
                  label: Text(categoryName),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimaryLight,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    fontSize: 12,
                  ),
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : AppColors.borderLight,
                  ),
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory = categoryName;
                    });
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          // Filter indicator pill if filters applied
          if (_filterLearningMethod != null ||
              _filterAvailability != null ||
              _selectedCategory != 'All' ||
              _searchController.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  const Text(
                    'Active filters:',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondaryLight),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _clearFilters,
                    child: const Text(
                      'Clear all',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Results List
          Expanded(
            child: studentsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(16),
                child: StudentCardSkeletonList(count: 3),
              ),
              error: (err, _) => Center(child: Text('Error loading peers: $err')),
              data: (students) {
                final query = _searchController.text.trim().toLowerCase();

                // Group skills by userId
                final skillsByUser = <String, List<SkillModel>>{};
                for (final skill in allSkills) {
                  skillsByUser.putIfAbsent(skill.userId, () => []).add(skill);
                }

                // Filter students
                var filtered = students.where((student) {
                  if (student.uid == currentUserId) return false;

                  // 1. Name query match
                  final nameMatch = student.fullName.toLowerCase().contains(query);

                  // 2. Skill query match
                  final studentSkills = skillsByUser[student.uid] ?? [];
                  final skillMatch = query.isEmpty ||
                      studentSkills.any((s) =>
                          s.skillName.toLowerCase().contains(query) ||
                          s.category.toLowerCase().contains(query));

                  if (!nameMatch && !skillMatch) return false;

                  // 3. Category match
                  if (_selectedCategory != 'All') {
                    final hasCategory = studentSkills
                        .any((s) => s.category == _selectedCategory);
                    if (!hasCategory) return false;
                  }

                  // 4. Learning method
                  if (_filterLearningMethod != null &&
                      student.preferredLearningMethod != 'Both' &&
                      student.preferredLearningMethod != _filterLearningMethod) {
                    return false;
                  }

                  // 5. Availability
                  if (_filterAvailability != null &&
                      student.availability != 'Flexible' &&
                      student.availability != _filterAvailability) {
                    return false;
                  }

                  // 6. University filter
                  if (_filterUniversity != null &&
                      _filterUniversity!.isNotEmpty &&
                      !student.university
                          .toLowerCase()
                          .contains(_filterUniversity!.toLowerCase())) {
                    return false;
                  }

                  return true;
                }).toList();

                if (_sortByNewest) {
                  filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
                }

                if (filtered.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'No Matching Students',
                    message:
                        'Try adjusting your search keywords, clearing categories, or reset your filters.',
                    actionText: 'Clear Filters',
                    onAction: _clearFilters,
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final student = filtered[index];
                    final studentSkills = skillsByUser[student.uid] ?? [];
                    final teaching = studentSkills.where((s) => s.isTeaching).toList();
                    final learning = studentSkills.where((s) => s.isLearning).toList();

                    return StudentCard(
                      student: student,
                      teachingSkills: teaching,
                      learningSkills: learning,
                      onViewProfile: () => context.push('/student/${student.uid}'),
                      onSendRequest: () {
                        SendRequestDialog.show(
                          context,
                          targetStudent: student,
                          targetTeachingSkills: teaching,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
