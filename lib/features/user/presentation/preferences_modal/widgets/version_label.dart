import 'package:flutter/material.dart';
import 'package:medbat/core/theme/app_insets.dart';
import 'package:medbat/core/theme/app_text_style.dart';
import 'package:medbat/core/utils/build_context_extension.dart';
import 'package:package_info_plus/package_info_plus.dart';

class VersionLabel extends StatefulWidget {
  const VersionLabel({super.key});

  @override
  State<VersionLabel> createState() => _VersionLabelState();
}

class _VersionLabelState extends State<VersionLabel> {
  late final Future<PackageInfo> _packageInfo;

  @override
  void initState() {
    super.initState();
    _packageInfo = PackageInfo.fromPlatform();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: _packageInfo,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const SizedBox(height: Insets.extraLarge);
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: Insets.normal),
          child: Text(
            '${context.l10n.version}: v${snap.data!.version} (${snap.data!.buildNumber})',
            style: AppTextStyle.labelSmall.copyWith(
              color: context.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        );
      },
    );
  }
}
