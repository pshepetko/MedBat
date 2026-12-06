import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:medbat/core/theme/app_color.dart';
import 'package:medbat/core/theme/app_insets.dart';
import 'package:medbat/core/theme/app_text_style.dart';
import 'package:medbat/core/utils/build_context_extension.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_delegation_settings.dart';

/// The single active OCR engine shown on the AI & OCR tab.
enum OcrEngine { auto, local, gemini }

/// The single active AI level shown on the AI & OCR tab.
enum ActiveAiLevel { local, gemini, a2a, none }

class OcrMethodSection extends StatelessWidget {
  const OcrMethodSection({
    super.key,
    required this.selected,
    required this.cloudConsentGranted,
    required this.onChanged,
  });

  final OcrEngine selected;
  final bool cloudConsentGranted;
  final ValueChanged<OcrEngine> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const isWeb = kIsWeb;
    final isNativeMobile =
        !isWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    final localSupported = isWeb || isNativeMobile;

    final localTitle = isWeb
        ? l10n.ocrEngineWeb
        : isNativeMobile
        ? l10n.ocrEngineNative
        : l10n.ocrEngineUnavailable;
    final localSubtitle = isWeb
        ? l10n.ocrLocalWebShort
        : isNativeMobile
        ? l10n.ocrLocalNativeShort
        : l10n.ocrEngineUnavailable;
    final footer = selected == OcrEngine.gemini
        ? cloudConsentGranted
              ? l10n.aiProviderCloudDescription
              : l10n.aiCloudConsentRequired
        : isWeb
        ? l10n.ocrPlatformWebNote
        : isNativeMobile
        ? l10n.ocrPlatformNativeNote
        : l10n.ocrEngineUnavailable;

    return _SettingsCard(
      icon: Icons.document_scanner_outlined,
      title: l10n.ocrSectionTitle,
      platformLabel: isWeb
          ? l10n.preferencesPlatformWeb
          : l10n.preferencesPlatformNative,
      child: Column(
        children: [
          _SelectableOption(
            selected: selected == OcrEngine.auto,
            title: l10n.recognitionModeAuto,
            subtitle: l10n.recognitionModeAutoDescription,
            badge: selected == OcrEngine.auto ? l10n.statusActive : null,
            badgeColor: AppColors.success,
            onTap: () => onChanged(OcrEngine.auto),
          ),
          const SizedBox(height: Insets.extraSmall),
          _SelectableOption(
            selected: selected == OcrEngine.local,
            enabled: localSupported,
            title: localTitle,
            subtitle: localSubtitle,
            badge: selected == OcrEngine.local
                ? l10n.statusActive
                : localSupported
                ? null
                : l10n.ocrEngineUnavailable,
            badgeColor: selected == OcrEngine.local
                ? AppColors.success
                : context.secondaryTextColor,
            onTap: () => onChanged(OcrEngine.local),
          ),
          const SizedBox(height: Insets.extraSmall),
          _SelectableOption(
            selected: selected == OcrEngine.gemini,
            title: l10n.aiLevelGeminiTitle,
            subtitle: l10n.ocrGeminiShort,
            badge: selected == OcrEngine.gemini ? l10n.statusActive : null,
            badgeColor: AppColors.success,
            onTap: () => onChanged(OcrEngine.gemini),
          ),
          const SizedBox(height: Insets.small),
          Text(
            footer,
            style: AppTextStyle.labelSmall.copyWith(
              color: selected == OcrEngine.gemini && !cloudConsentGranted
                  ? AppColors.warning
                  : context.secondaryTextColor,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class ActiveAiSelectorSection extends StatelessWidget {
  const ActiveAiSelectorSection({
    super.key,
    required this.selected,
    required this.localSupported,
    required this.cloudConsentGranted,
    required this.a2aSettings,
    required this.a2aLoading,
    required this.onChanged,
    this.lockedToGemini = false,
  });

  final ActiveAiLevel selected;
  final bool localSupported;
  final bool cloudConsentGranted;
  final A2ADelegationSettings? a2aSettings;
  final bool a2aLoading;
  final ValueChanged<ActiveAiLevel> onChanged;
  final bool lockedToGemini;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const isWeb = kIsWeb;
    final a2a = a2aSettings;

    final localBadge = selected == ActiveAiLevel.local
        ? localSupported
              ? l10n.statusActive
              : l10n.aiLevelLocalMobileOnly
        : localSupported
        ? null
        : l10n.aiLevelLocalMobileOnly;
    final localBadgeColor = selected == ActiveAiLevel.local && localSupported
        ? AppColors.success
        : context.secondaryTextColor;

    final geminiBadge = selected != ActiveAiLevel.gemini
        ? null
        : cloudConsentGranted
        ? l10n.statusActive
        : l10n.aiLevelGeminiConsentRequired;
    final geminiBadgeColor =
        selected == ActiveAiLevel.gemini && cloudConsentGranted
        ? AppColors.success
        : AppColors.warning;

    final a2aBadge = selected != ActiveAiLevel.a2a
        ? null
        : a2aLoading
        ? l10n.aiLevelChecking
        : a2a == null || !a2a.enabled
        ? l10n.aiLevelA2aDisabled
        : a2a.consentGiven
        ? l10n.statusActive
        : l10n.aiLevelA2aConsentRequired;
    final a2aBadgeColor = selected != ActiveAiLevel.a2a
        ? context.secondaryTextColor
        : a2aLoading
        ? context.secondaryTextColor
        : a2a != null && a2a.enabled && a2a.consentGiven
        ? AppColors.success
        : AppColors.warning;

    return _SettingsCard(
      icon: Icons.layers_outlined,
      title: l10n.activeAiSectionTitle,
      platformLabel: isWeb
          ? l10n.preferencesPlatformWeb
          : l10n.preferencesPlatformNative,
      child: Column(
        children: [
          if (!lockedToGemini) ...[
            _SelectableOption(
              selected: selected == ActiveAiLevel.local,
              enabled: localSupported,
              title: l10n.aiLevelLocalTitle,
              subtitle: localSupported
                  ? l10n.aiLevelLocalNativeHint
                  : l10n.aiLevelLocalWebHint,
              badge: localBadge,
              badgeColor: localBadgeColor,
              onTap: () => onChanged(ActiveAiLevel.local),
            ),
            const SizedBox(height: Insets.extraSmall),
          ],
          _SelectableOption(
            selected: lockedToGemini || selected == ActiveAiLevel.gemini,
            title: l10n.aiLevelGeminiTitle,
            subtitle: l10n.aiProviderCloudDescription,
            badge: geminiBadge,
            badgeColor: geminiBadgeColor,
            onTap: () => onChanged(ActiveAiLevel.gemini),
          ),
          if (!lockedToGemini) ...[
            const SizedBox(height: Insets.extraSmall),
            _SelectableOption(
              selected: selected == ActiveAiLevel.a2a,
              enabled: !a2aLoading,
              title: l10n.aiLevelA2aTitle,
              subtitle: l10n.aiLevelA2aHint,
              badge: a2aBadge,
              badgeColor: a2aBadgeColor,
              onTap: () => onChanged(ActiveAiLevel.a2a),
            ),
          ],
          if (!lockedToGemini && selected == ActiveAiLevel.none) ...[
            const SizedBox(height: Insets.small),
            Text(
              l10n.aiLevelNoneSelected,
              style: AppTextStyle.labelSmall.copyWith(
                color: AppColors.warning,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class GeminiParametersSection extends StatelessWidget {
  const GeminiParametersSection({
    super.key,
    required this.consentGranted,
    required this.modelName,
    required this.onConsentChanged,
  });

  final bool consentGranted;
  final String modelName;
  final ValueChanged<bool> onConsentChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return _SettingsCard(
      icon: Icons.cloud_outlined,
      title: l10n.aiLevelGeminiTitle,
      platformLabel: kIsWeb
          ? l10n.preferencesPlatformWeb
          : l10n.preferencesPlatformNative,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _KeyValueRow(label: l10n.aiCloudModelLabel, value: modelName),
          const SizedBox(height: Insets.small),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: consentGranted,
            onChanged: (value) => onConsentChanged(value ?? false),
            title: Text(
              l10n.aiCloudConsentTitle,
              style: AppTextStyle.labelLarge.copyWith(
                color: context.primaryTextColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              l10n.aiCloudConsentDescription,
              style: AppTextStyle.labelSmall.copyWith(
                color: context.secondaryTextColor,
                height: 1.3,
              ),
            ),
          ),
          if (!consentGranted) ...[
            const SizedBox(height: Insets.extraSmall),
            Text(
              l10n.aiCloudConsentRequired,
              style: AppTextStyle.labelSmall.copyWith(
                color: AppColors.warning,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class A2aParametersSection extends StatelessWidget {
  const A2aParametersSection({
    super.key,
    required this.settings,
    required this.loading,
    required this.onOpen,
  });

  final A2ADelegationSettings? settings;
  final bool loading;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a2a = settings;

    return _SettingsCard(
      icon: Icons.hub_outlined,
      title: l10n.aiLevelA2aTitle,
      platformLabel: kIsWeb
          ? l10n.preferencesPlatformWeb
          : l10n.preferencesPlatformNative,
      child: loading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: Insets.normal),
              child: Center(child: CircularProgressIndicator()),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _KeyValueRow(
                  label: l10n.a2aEndpointLabel,
                  value: a2a?.endpoint == null
                      ? l10n.a2aEndpointMissing
                      : l10n.a2aEndpointConfigured,
                  valueColor: a2a?.endpoint == null
                      ? AppColors.warning
                      : AppColors.success,
                ),
                const SizedBox(height: Insets.extraSmall),
                _KeyValueRow(
                  label: l10n.statusLabel,
                  value: a2a?.enabled == true
                      ? l10n.aiLevelA2aEnabled
                      : l10n.aiLevelA2aDisabled,
                  valueColor: a2a?.enabled == true
                      ? AppColors.success
                      : context.secondaryTextColor,
                ),
                const SizedBox(height: Insets.extraSmall),
                _KeyValueRow(
                  label: l10n.a2aConsentLabel,
                  value: a2a?.consentGiven == true
                      ? l10n.aiLevelGeminiConsentGranted
                      : l10n.aiLevelA2aConsentRequired,
                  valueColor: a2a?.consentGiven == true
                      ? AppColors.success
                      : AppColors.warning,
                ),
                const SizedBox(height: Insets.small),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: onOpen,
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: Text(l10n.aiLevelOpenA2a),
                  ),
                ),
              ],
            ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.icon,
    required this.title,
    required this.platformLabel,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String platformLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.normal),
      child: Container(
        padding: const EdgeInsets.all(Insets.smallNormal),
        decoration: BoxDecoration(
          border: Border.all(color: context.theme.dividerColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: AppColors.primary),
                const SizedBox(width: Insets.small),
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyle.bodyMedium.copyWith(
                      color: context.primaryTextColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: Insets.small),
                _PlatformChip(label: platformLabel),
              ],
            ),
            const SizedBox(height: Insets.small),
            child,
          ],
        ),
      ),
    );
  }
}

class _SelectableOption extends StatelessWidget {
  const _SelectableOption({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.enabled = true,
    this.badge,
    this.badgeColor,
  });

  final bool selected;
  final bool enabled;
  final String title;
  final String subtitle;
  final String? badge;
  final Color? badgeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = badgeColor ?? context.secondaryTextColor;

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(6),
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Insets.small),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 20,
                color: selected ? AppColors.primary : effectiveColor,
              ),
              const SizedBox(width: Insets.small),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: AppTextStyle.labelLarge.copyWith(
                              color: context.primaryTextColor,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: Insets.extraSmall),
                          _StatusChip(label: badge!, color: effectiveColor),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyle.labelSmall.copyWith(
                        color: context.secondaryTextColor,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: AppTextStyle.labelSmall.copyWith(
              color: context.secondaryTextColor,
            ),
          ),
        ),
        const SizedBox(width: Insets.small),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTextStyle.labelLarge.copyWith(
              color: valueColor ?? context.primaryTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _PlatformChip extends StatelessWidget {
  const _PlatformChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Insets.small,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: AppTextStyle.labelSmall.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Insets.small,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: AppTextStyle.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
