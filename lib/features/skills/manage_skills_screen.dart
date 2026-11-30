import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/skill_chip.dart';
import '../../models/skill_model.dart';

class ManageSkillsScreen extends ConsumerStatefulWidget {
  const ManageSkillsScreen({super.key});

  @override
  ConsumerState<ManageSkillsScreen> createState() => _ManageSkillsScreenState();
}

class _ManageSkillsScreenState extends ConsumerState<ManageSkillsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddEditSkillDialog({SkillModel? existingSkill, required String type}) {
    showDialog(
      context: context,
      builder: (context) => _AddEditSkillDialog(
        existingSkill: existingSkill,
        skillType: type,
      ),
    );
  }

  Future<void> _deleteSkill(SkillModel skill) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove "${skill.skillName}"?'),
        content: Text(
          'Are you sure you want to remove this skill from your ${skill.skillType} list?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(skillRepositoryProvider).deleteSkill(skill.skillId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Removed "${skill.skillName}".')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final teachingSkills = ref.watch(currentUserTeachingSkillsProvider);
    final learningSkills = ref.watch(currentUserLearningSkillsProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Manage Skills'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondaryLight,
          indicatorColor: AppColors.primary,
          tabs: [
            Tab(text: 'I Can Teach (${teachingSkills.length})'),
            Tab(text: 'I Want to Learn (${learningSkills.length})'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(
          _tabController.index == 0 ? 'Add Teaching Skill' : 'Add Learning Goal',
        ),
        onPressed: () {
          _showAddEditSkillDialog(
            type: _tabController.index == 0 ? 'teaching' : 'learning',
          );
        },
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 1. Teaching Skills Tab
          _buildSkillsList(
            skills: teachingSkills,
            type: 'teaching',
            emptyTitle: 'No Teaching Skills Yet',
            emptySubtitle:
                'Add skills you are proficient in to start getting exchange requests from other students!',
          ),

          // 2. Learning Skills Tab
          _buildSkillsList(
            skills: learningSkills,
            type: 'learning',
            emptyTitle: 'No Learning Goals Yet',
            emptySubtitle:
                'List skills you want to learn so SkillBridge can match you with qualified peer mentors!',
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsList({
    required List<SkillModel> skills,
    required String type,
    required String emptyTitle,
    required String emptySubtitle,
  }) {
    if (skills.isEmpty) {
      return EmptyStateView(
        icon: type == 'teaching' ? Icons.school_outlined : Icons.menu_book_outlined,
        title: emptyTitle,
        message: emptySubtitle,
        actionText: type == 'teaching' ? 'Add Teaching Skill' : 'Add Learning Goal',
        onAction: () => _showAddEditSkillDialog(type: type),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: skills.length,
      separatorBuilder: (_, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final skill = skills[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SkillChip(
                      skillName: skill.skillName,
                      category: skill.category,
                      type: type == 'teaching'
                          ? SkillChipType.teaching
                          : SkillChipType.learning,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          tooltip: 'Edit',
                          onPressed: () {
                            _showAddEditSkillDialog(
                              existingSkill: skill,
                              type: type,
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              size: 18, color: AppColors.error),
                          tooltip: 'Delete',
                          onPressed: () => _deleteSkill(skill),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.insights, size: 14, color: AppColors.textMutedLight),
                    const SizedBox(width: 6),
                    Text(
                      'Proficiency: ${skill.proficiencyLevel}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
                if (skill.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    skill.description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondaryLight,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AddEditSkillDialog extends ConsumerStatefulWidget {
  final SkillModel? existingSkill;
  final String skillType;

  const _AddEditSkillDialog({this.existingSkill, required this.skillType});

  @override
  ConsumerState<_AddEditSkillDialog> createState() => _AddEditSkillDialogState();
}

class _AddEditSkillDialogState extends ConsumerState<_AddEditSkillDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late String _category;
  late String _proficiency;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.existingSkill?.skillName ?? '');
    _descController =
        TextEditingController(text: widget.existingSkill?.description ?? '');
    _category = widget.existingSkill?.category ?? AppConstants.skillCategories.first;
    _proficiency = widget.existingSkill?.proficiencyLevel ?? 'Intermediate';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final currentUserId = ref.read(currentUserIdProvider);
    if (currentUserId == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final skillRepo = ref.read(skillRepositoryProvider);

      if (widget.existingSkill != null) {
        final updated = widget.existingSkill!.copyWith(
          skillName: _nameController.text.trim(),
          category: _category,
          proficiencyLevel: _proficiency,
          description: _descController.text.trim(),
        );
        await skillRepo.updateSkill(updated);
      } else {
        final newSkill = SkillModel(
          skillId: '',
          userId: currentUserId,
          skillName: _nameController.text.trim(),
          category: _category,
          description: _descController.text.trim(),
          proficiencyLevel: _proficiency,
          skillType: widget.skillType,
          createdAt: DateTime.now(),
        );
        await skillRepo.addSkill(newSkill);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingSkill != null
                  ? 'Skill updated successfully'
                  : 'Skill added to your profile!',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTeaching = widget.skillType == 'teaching';

    return AlertDialog(
      title: Text(
        widget.existingSkill != null
            ? 'Edit ${isTeaching ? "Teaching Skill" : "Learning Goal"}'
            : 'Add ${isTeaching ? "Teaching Skill" : "Learning Goal"}',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.errorLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: AppColors.error, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              CustomTextField(
                label: 'Skill Name',
                hint: isTeaching ? 'e.g. Flutter Development' : 'e.g. UI/UX Figma Design',
                controller: _nameController,
                validator: (v) => Validators.requiredField(v, 'Skill name'),
              ),
              const SizedBox(height: 14),

              const Text('Category', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: AppConstants.skillCategories.map((c) {
                  return DropdownMenuItem(value: c, child: Text(c));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _category = val);
                },
              ),
              const SizedBox(height: 14),

              Text(
                isTeaching ? 'My Proficiency Level' : 'My Current Knowledge Level',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _proficiency,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: AppConstants.proficiencyLevels.map((p) {
                  return DropdownMenuItem(value: p, child: Text(p));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _proficiency = val);
                },
              ),
              const SizedBox(height: 14),

              CustomTextField(
                label: isTeaching ? 'Experience / Teaching Note' : 'Learning Goals',
                hint: isTeaching
                    ? 'Built 3 apps, happy to teach widgets, state, and Firebase...'
                    : 'Want to design modern mobile layouts and master components...',
                controller: _descController,
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        CustomButton(
          text: widget.existingSkill != null ? 'Update' : 'Add',
          isLoading: _isLoading,
          onPressed: _handleSave,
        ),
      ],
    );
  }
}
