import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:medbat/core/theme/app_color.dart';
import 'package:medbat/core/theme/app_insets.dart';
import 'package:medbat/core/theme/app_text_style.dart';
import 'package:medbat/core/utils/build_context_extension.dart';

enum PlatformCapabilityKind { recognition, agents }

/// Read-only platform hint shown inside the preferences modal.
///
/// It only describes the existing platform capabilities and never changes
/// recognition, consent, or A2A behaviour.
class PlatformCapabilityNote extends StatelessWidget {
  const PlatformCapabilityNote({super.key, required this.kind});

  final PlatformCapabilityKind kind;

  @override
  Widget build(BuildContext context) {
    const isWeb = kIsWeb;
    final l10n = context.l10n;
    final platformLabel = isWeb
        ? l10n.preferencesPlatformWeb
        : l10n.preferencesPlatformNative;
    final message = switch (kind) {
      PlatformCapabilityKind.recognition =>
        isWeb ? l10n.preferencesWebAiNote : l10n.preferencesNativeAiNote,
      PlatformCapabilityKind.agents => l10n.preferencesA2aPlatformNote,
    };
    final icon = switch (kind) {
      PlatformCapabilityKind.recognition =>
        isWeb ? Icons.language : Icons.smartphone,
      PlatformCapabilityKind.agents => Icons.hub_outlined,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.normal),
      child: Container(
        padding: const EdgeInsets.all(Insets.smallNormal),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: AppColors.primary),
                const SizedBox(width: Insets.smaller),
                Expanded(
                  child: Text(
                    l10n.preferencesPlatformCapabilities,
                    style: AppTextStyle.labelLarge.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Insets.small,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    platformLabel,
                    style: AppTextStyle.labelSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Insets.smaller),
            Text(
              message,
              style: AppTextStyle.labelSmall.copyWith(
                color: context.secondaryTextColor,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
