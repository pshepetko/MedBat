import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:medbat/core/theme/app_insets.dart';
import 'package:medbat/core/theme/app_text_style.dart';
import 'package:medbat/core/utils/build_context_extension.dart';
import 'package:medbat/features/user/presentation/services/url_launcher.dart';

@RoutePage()
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.privacyPolicy),
        backgroundColor: context.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Insets.normal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${context.l10n.effectiveDate}: ${context.l10n.privacyEffectiveDateValue}',
              style: AppTextStyle.bodyMedium.copyWith(
                fontStyle: FontStyle.italic,
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Insets.normal),

            // Introduction
            RichText(
              text: TextSpan(
                style: AppTextStyle.bodyMedium.copyWith(
                  color: context.colorScheme.onSurface,
                ),
                children: [
                  TextSpan(text: '${context.l10n.privacyIntro} '),
                  TextSpan(
                    text: 'MedBat',
                    style: AppTextStyle.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  TextSpan(text: ' ${context.l10n.privacyDescription}'),
                ],
              ),
            ),
            const SizedBox(height: Insets.large),

            // Core Principle Section
            _buildSectionTitle(context.l10n.corePrinciple),
            const SizedBox(height: Insets.small),
            RichText(
              text: TextSpan(
                style: AppTextStyle.bodyMedium.copyWith(
                  color: context.colorScheme.onSurface,
                ),
                children: [
                  TextSpan(text: context.l10n.privacyCorePrincipleIntroBefore),
                  TextSpan(
                    text: 'MedBat',
                    style: AppTextStyle.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  TextSpan(text: context.l10n.privacyCorePrincipleIntroAfter),
                ],
              ),
            ),
            const SizedBox(height: Insets.medium),
            _buildBulletPoint(context.l10n.privacyNoCloudProcessing),
            _buildBulletPoint(context.l10n.privacyNoDeveloperAccess),
            _buildBulletPoint(context.l10n.privacyYouAreInControl),
            const SizedBox(height: Insets.large),

            // What Information is Handled Section
            _buildSectionTitle(context.l10n.whatInformationHandled),
            const SizedBox(height: Insets.medium),

            // Information We Do Not Collect
            _buildSubsectionTitle(context.l10n.informationWeDoNotCollect),
            const SizedBox(height: Insets.small),
            RichText(
              text: TextSpan(
                style: AppTextStyle.bodyMedium.copyWith(
                  color: context.colorScheme.onSurface,
                ),
                children: [
                  TextSpan(text: context.l10n.privacyNotCollectIntroBefore),
                  TextSpan(
                    text: context.l10n.privacyDoNot,
                    style: AppTextStyle.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  TextSpan(text: context.l10n.privacyNotCollectIntroAfter),
                ],
              ),
            ),
            const SizedBox(height: Insets.medium),
            _buildBulletPoint(context.l10n.privacyPersonalIdentifiers),
            _buildBulletPoint(context.l10n.privacyHealthInformation),
            _buildBulletPointWithBold(
              context,
              context.l10n.privacyNoCrossReferencingBefore,
              context.l10n.privacyDoesNot,
              context.l10n.privacyNoCrossReferencingAfter,
            ),
            _buildBulletPoint(context.l10n.privacyUsageAnalytics),
            const SizedBox(height: Insets.large),

            // Information You Manage
            _buildSubsectionTitle(context.l10n.informationYouManage),
            const SizedBox(height: Insets.small),
            RichText(
              text: TextSpan(
                style: AppTextStyle.bodyMedium.copyWith(
                  color: context.colorScheme.onSurface,
                ),
                children: [
                  TextSpan(text: context.l10n.privacyOnlyDataProcessedBefore),
                  TextSpan(
                    text: context.l10n.privacyYouChooseToImport,
                    style: AppTextStyle.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  TextSpan(text: context.l10n.privacyOnlyDataProcessedAfter),
                ],
              ),
            ),
            const SizedBox(height: Insets.medium),

            // Importing Documents
            _buildSubsectionTitle('1. ${context.l10n.importingDocuments}'),
            const SizedBox(height: Insets.small),
            Text(
              context.l10n.privacyAddDocuments,
              style: AppTextStyle.bodyMedium,
            ),
            const SizedBox(height: Insets.small),
            _buildBulletPoint(context.l10n.privacyScanningBullet),
            _buildBulletPointWithBold(
              context,
              context.l10n.privacyShareActionBefore,
              'MedBat',
              context.l10n.privacyShareActionAfter,
            ),
            const SizedBox(height: Insets.small),
            RichText(
              text: TextSpan(
                style: AppTextStyle.bodyMedium.copyWith(
                  color: context.colorScheme.onSurface,
                ),
                children: [
                  TextSpan(text: context.l10n.privacyLocalProcessingBefore),
                  TextSpan(
                    text:
                        'HL7 FHIR (Fast Healthcare Interoperability Resources)',
                    style: AppTextStyle.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  TextSpan(text: context.l10n.privacyLocalProcessingAfter),
                ],
              ),
            ),
            const SizedBox(height: Insets.large),

            // Connecting to FastenHealth
            _buildSubsectionTitle('2. ${context.l10n.connectingFastenHealth}'),
            const SizedBox(height: Insets.small),
            RichText(
              text: TextSpan(
                style: AppTextStyle.bodyMedium.copyWith(
                  color: context.colorScheme.onSurface,
                ),
                children: [
                  TextSpan(text: context.l10n.privacyFastenIntroBefore),
                  TextSpan(
                    text: 'FastenHealth OnPrem',
                    style: AppTextStyle.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  TextSpan(text: context.l10n.privacyFastenIntroAfter),
                ],
              ),
            ),
            const SizedBox(height: Insets.small),
            _buildBulletPoint(context.l10n.privacyFastenOpenSource),
            _buildBulletPointWithBold(
              context,
              context.l10n.privacyFastenDownloadBefore,
              context.l10n.privacyFastenDownloadBold,
              context.l10n.privacyFastenDownloadAfter,
            ),
            const SizedBox(height: Insets.large),

            // How Your Information is Used
            _buildSectionTitle(context.l10n.howInformationUsed),
            const SizedBox(height: Insets.small),
            Text(
              context.l10n.privacyDataUseIntro,
              style: AppTextStyle.bodyMedium,
            ),
            const SizedBox(height: Insets.small),
            _buildBulletPoint(context.l10n.privacyProcessBullet),
            _buildBulletPoint(context.l10n.privacyDisplayBullet),
            const SizedBox(height: Insets.small),
            Text(
              context.l10n.privacyNoAdvertising,
              style: AppTextStyle.bodyMedium,
            ),
            const SizedBox(height: Insets.large),

            // Data Storage, Security, and Sharing
            _buildSectionTitle(context.l10n.dataStorageSecurity),
            const SizedBox(height: Insets.small),
            _buildBulletPoint(context.l10n.privacyStorageBullet),
            _buildBulletPoint(context.l10n.privacySharingBullet),
            _buildBulletPoint(context.l10n.privacyDeletionBullet),
            const SizedBox(height: Insets.large),

            // Children's Privacy
            _buildSectionTitle(context.l10n.childrensPrivacy),
            const SizedBox(height: Insets.small),
            Text(
              context.l10n.privacyChildrensContent,
              style: AppTextStyle.bodyMedium,
            ),
            const SizedBox(height: Insets.large),

            // Changes to This Privacy Policy
            _buildSectionTitle(context.l10n.changesToPolicy),
            const SizedBox(height: Insets.small),
            Text(
              context.l10n.privacyChangesContent,
              style: AppTextStyle.bodyMedium,
            ),
            const SizedBox(height: Insets.large),

            // Contact Us
            _buildSectionTitle(context.l10n.contactUs),
            const SizedBox(height: Insets.small),
            Text(
              context.l10n.privacyContactIntro,
              style: AppTextStyle.bodyMedium,
            ),
            const SizedBox(height: Insets.medium),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () {
                    UrlLauncherService.launchEmail(
                      'mailto:hello@healthwallet.me',
                    );
                  },
                  child: Text(
                    'hello@healthwallet.me',
                    style: AppTextStyle.bodyMedium.copyWith(
                      color: context.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    UrlLauncherService.launchURL('https://healthwallet.me/');
                  },
                  child: Text(
                    'healthwallet.me',
                    style: AppTextStyle.bodyMedium.copyWith(
                      color: context.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: Insets.medium),
                Text(
                  context.l10n.builtWithLove,
                  style: AppTextStyle.bodySmall.copyWith(
                    fontStyle: FontStyle.italic,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Insets.large),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyle.titleMedium.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildSubsectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyle.bodyLarge.copyWith(fontWeight: FontWeight.w600),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.small),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: 20,
              child: const Text('• ', style: TextStyle(fontSize: 16)),
            ),
          ),
          Expanded(child: Text(text, style: AppTextStyle.bodyMedium)),
        ],
      ),
    );
  }

  Widget _buildBulletPointWithBold(
    BuildContext context,
    String beforeText,
    String boldText,
    String afterText,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.small),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: 20,
              child: const Text('• ', style: TextStyle(fontSize: 16)),
            ),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTextStyle.bodyMedium.copyWith(
                  color: context.colorScheme.onSurface,
                ),
                children: [
                  TextSpan(text: beforeText),
                  TextSpan(
                    text: boldText,
                    style: AppTextStyle.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  TextSpan(text: afterText),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
