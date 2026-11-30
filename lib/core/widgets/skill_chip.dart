import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

enum SkillChipType { teaching, learning }

/// Stylized chip for displaying skills with proficiency and category indicators
class SkillChip extends StatelessWidget {
  final String skillName;
  final String? category;
  final String? proficiencyLevel;
  final SkillChipType type;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final bool isSelected;
  final bool compact;

  const SkillChip({
    super.key,
    required this.skillName,
    this.category,
    this.proficiencyLevel,
    this.type = SkillChipType.teaching,
    this.onTap,
    this.onDelete,
    this.isSelected = false,
    this.compact = false,
  });

  Color _getBaseColor() {
    return type == SkillChipType.teaching ? AppColors.primary : AppColors.secondaryDark;
  }

  Color _getBackgroundColor() {
    if (isSelected) {
      return _getBaseColor();
    }
    return type == SkillChipType.teaching
        ? AppColors.primary.withValues(alpha: 0.08)
        : AppColors.secondary.withValues(alpha: 0.15);
  }

  IconData _getCategoryIcon(String? categoryName) {
    switch (categoryName) {
      case 'Programming':
      case 'Mobile Development':
      case 'Web Development':
        return Icons.code;
      case 'Graphic Design':
      case 'UI/UX Design':
        return Icons.palette_outlined;
      case 'Video Editing':
        return Icons.movie_creation_outlined;
      case 'Photography':
        return Icons.camera_alt_outlined;
      case 'Digital Marketing':
        return Icons.campaign_outlined;
      case 'Data Science':
      case 'Artificial Intelligence':
        return Icons.psychology_outlined;
      case 'Communication Skills':
        return Icons.record_voice_over_outlined;
      case 'Business Skills':
        return Icons.work_outline;
      default:
        return Icons.lightbulb_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = _getBaseColor();
    final textColor = isSelected ? Colors.white : baseColor;

    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _getBackgroundColor(),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? baseColor : baseColor.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              skillName,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            if (proficiencyLevel != null) ...[
              const SizedBox(width: 4),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: textColor.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                proficiencyLevel!,
                style: TextStyle(
                  fontSize: 10,
                  color: textColor.withValues(alpha: 0.8),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: _getBackgroundColor(),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? baseColor : baseColor.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (category != null) ...[
              Icon(
                _getCategoryIcon(category),
                size: 14,
                color: textColor,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              skillName,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            if (proficiencyLevel != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.2)
                      : baseColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  proficiencyLevel!,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ),
            ],
            if (onDelete != null) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onDelete,
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: textColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
