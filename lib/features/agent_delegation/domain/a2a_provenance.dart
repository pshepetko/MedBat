import 'package:medbat/features/sync/domain/entities/source.dart';

/// Provenance marker for records produced by an external A2A agent.
///
/// Records staged through this provenance are isolated from the user's manual
/// wallet sources: they use a dedicated source id and an `a2a` platform type.
class A2AProvenance {
  const A2AProvenance({
    this.sourceId = defaultSourceId,
    this.label = defaultLabel,
    this.platformType = defaultPlatformType,
    this.agentId = defaultAgentId,
    this.receivedAt,
  })  : assert(sourceId != ''),
        assert(platformType != '');

  static const String defaultSourceId = 'a2a-external-agent';
  static const String defaultPlatformType = 'a2a';
  static const String defaultLabel = 'External A2A Agent';
  static const String defaultAgentId = 'external-a2a-agent';
  static const String sourceIdPrefix = 'a2a-external-agent';

  final String sourceId;
  final String label;
  final String platformType;
  final String agentId;
  final DateTime? receivedAt;

  bool get isExternalA2A =>
      platformType == 'a2a' || platformType == 'external';

  /// True when this provenance cannot collide with the user's manual records.
  bool get isSafeExternalProvenance =>
      isExternalA2A &&
      sourceId.isNotEmpty &&
      sourceId != 'wallet' &&
      sourceId != 'demo_data' &&
      !sourceId.startsWith('wallet-') &&
      !sourceId.startsWith('demo_data');

  /// Builds a [Source] row for the dedicated A2A provenance source.
  Source toSource() {
    return Source(
      id: sourceId,
      platformName: platformType,
      labelSource: label,
      platformType: platformType,
      createdAt: receivedAt,
      updatedAt: receivedAt,
    );
  }

  /// True for ids that belong to the isolated A2A provenance namespace.
  static bool isA2AProvenanceSource(String sourceId) {
    return sourceId == defaultSourceId ||
        sourceId.startsWith('$sourceIdPrefix-');
  }
}
