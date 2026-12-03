import 'package:flutter/material.dart';
import 'package:medbat/core/utils/build_context_extension.dart';
import 'package:medbat/core/widgets/app_button.dart';
import 'package:medbat/core/theme/app_insets.dart';
import 'package:medbat/gen/assets.gen.dart';

class ImportActions extends StatelessWidget {
  final VoidCallback? onImportFile;
  final VoidCallback? onImportDocument;
  final VoidCallback? onPickImage;
  final VoidCallback? onScanDocument;

  const ImportActions({
    super.key,
    this.onImportFile,
    this.onImportDocument,
    this.onPickImage,
    this.onScanDocument,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (onImportFile != null) ...[
          AppButton(
            label: context.l10n.importFile,
            icon: Assets.icons.documentFile.svg(),
            variant: AppButtonVariant.secondary,
            onPressed: onImportFile,
          ),
          const SizedBox(height: Insets.small),
        ],
        AppButton(
          label: context.l10n.importDocument,
          icon: Assets.icons.document.svg(),
          variant: AppButtonVariant.primary,
          onPressed: onImportDocument,
        ),
        const SizedBox(height: Insets.small),
        AppButton(
          label: context.l10n.pickImageFromGallery,
          icon: Assets.icons.image.svg(),
          variant: AppButtonVariant.secondary,
          onPressed: onPickImage,
        ),
        const SizedBox(height: Insets.small),
        AppButton(
          label: context.l10n.scanDocument,
          icon: Assets.icons.scan.svg(),
          variant: AppButtonVariant.transparent,
          onPressed: onScanDocument,
        ),
      ],
    );
  }
}
