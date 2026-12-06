import 'package:flutter/material.dart';
import 'package:medbat/core/theme/app_color.dart';
import 'package:medbat/core/theme/app_insets.dart';
import 'package:medbat/core/theme/app_text_style.dart';
import 'package:medbat/core/utils/build_context_extension.dart';
import 'package:medbat/features/scan/domain/entity/recognition_mode.dart';

class RecognitionModeSection extends StatelessWidget {
  final RecognitionMode selectedMode;
  final ValueChanged<RecognitionMode> onChanged;
  final Color textColor;
  final Color secondaryTextColor;
  final Color borderColor;

  const RecognitionModeSection({
    required this.selectedMode,
    required this.onChanged,
    required this.textColor,
    required this.secondaryTextColor,
    required this.borderColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.recognitionModeTitle,
          style: AppTextStyle.bodyMedium.copyWith(
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: Insets.extraSmall),
        Text(
          context.l10n.recognitionModeDescription,
          style: AppTextStyle.labelSmall.copyWith(
            color: secondaryTextColor,
            height: 1.4,
          ),
        ),
        const SizedBox(height: Insets.small),
        _buildOption(
          context,
          mode: RecognitionMode.auto,
          title: context.l10n.recognitionModeAuto,
          description: context.l10n.recognitionModeAutoDescription,
        ),
        const SizedBox(height: Insets.extraSmall),
        _buildOption(
          context,
          mode: RecognitionMode.visionOnly,
          title: context.l10n.recognitionModeVisionOnly,
          description: context.l10n.recognitionModeVisionOnlyDescription,
        ),
        const SizedBox(height: Insets.extraSmall),
        _buildOption(
          context,
          mode: RecognitionMode.ocrOnly,
          title: context.l10n.recognitionModeOcrOnly,
          description: context.l10n.recognitionModeOcrOnlyDescription,
        ),
      ],
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required RecognitionMode mode,
    required String title,
    required String description,
  }) {
    final isSelected = selectedMode == mode;

    return GestureDetector(
      onTap: () => onChanged(mode),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: Insets.smallNormal,
          vertical: Insets.small,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary : borderColor,
            width: isSelected ? 1.5 : 1,
          ),
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.05)
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: _buildRadioCircle(isSelected),
            ),
            const SizedBox(width: Insets.small),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyle.bodyMedium.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: AppTextStyle.labelSmall.copyWith(
                      color: secondaryTextColor,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadioCircle(bool isSelected) {
    if (isSelected) {
      return Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primary, width: 2),
        ),
        child: Center(
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 1.5),
      ),
    );
  }
}
