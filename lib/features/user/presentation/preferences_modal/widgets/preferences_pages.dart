import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:medbat/core/config/constants/shared_prefs_constants.dart';
import 'package:medbat/core/di/injection.dart';
import 'package:medbat/core/theme/app_insets.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_settings_repository.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_delegation_settings.dart';
import 'package:medbat/features/agent_delegation/presentation/widgets/a2a_delegation_settings_section.dart';
import 'package:medbat/features/scan/domain/entity/recognition_mode.dart';
import 'package:medbat/features/user/presentation/preferences_modal/sections/ai-model/ai_model_section.dart';
import 'package:medbat/features/user/presentation/preferences_modal/sections/patient/patient_section.dart';
import 'package:medbat/features/user/presentation/preferences_modal/sections/sync/sync_section.dart';
import 'package:medbat/features/user/presentation/preferences_modal/sections/user/user_section.dart';
import 'package:medbat/features/user/presentation/preferences_modal/widgets/ai_ocr_status_cards.dart';
import 'package:medbat/features/user/presentation/preferences_modal/widgets/platform_capability_note.dart';
import 'package:medbat/features/user/presentation/preferences_modal/widgets/settings_section.dart';
import 'package:medbat/features/user/presentation/preferences_modal/widgets/version_label.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Page 1: identity, patient profiles and provider synchronization.
class ProfileSyncPage extends StatelessWidget {
  const ProfileSyncPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PreferencesPage(
      storageKey: 'preferences-profile-sync',
      children: [UserSection(), PatientSection(), SyncSection()],
    );
  }
}

/// Page 2: single active OCR and AI selection with contextual settings.
class AiOcrPage extends StatefulWidget {
  const AiOcrPage({super.key, this.onOpenA2aAgents, this.activeTabIndex});

  final VoidCallback? onOpenA2aAgents;
  final ValueListenable<int>? activeTabIndex;

  @override
  State<AiOcrPage> createState() => _AiOcrPageState();
}

class _AiOcrPageState extends State<AiOcrPage> {
  late final SharedPreferences _prefs;
  late final A2ADelegationSettingsRepository _a2aRepository;

  A2ADelegationSettings? _a2aSettings;
  OcrEngine _ocrEngine = OcrEngine.auto;
  ActiveAiLevel _activeAi = ActiveAiLevel.none;
  bool _cloudConsent = false;
  bool _loading = true;

  bool get _localAiSupported => !kIsWeb;

  @override
  void initState() {
    super.initState();
    _prefs = getIt<SharedPreferences>();
    _a2aRepository = getIt<A2ADelegationSettingsRepository>();
    _refreshFromStorage(const A2ADelegationSettings());
    widget.activeTabIndex?.addListener(_handleTabChanged);
    _loadState();
  }

  @override
  void dispose() {
    widget.activeTabIndex?.removeListener(_handleTabChanged);
    super.dispose();
  }

  void _handleTabChanged() {
    if (widget.activeTabIndex?.value == 1) {
      _loadState();
    }
  }

  Future<void> _loadState() async {
    A2ADelegationSettings settings;
    try {
      settings = await _a2aRepository.load();
    } catch (_) {
      settings = _a2aSettings ?? const A2ADelegationSettings();
    }
    if (!mounted) return;

    final recognition = RecognitionMode.fromStorage(
      _prefs.getString(SharedPrefsConstants.recognitionMode),
    );
    if (recognition == RecognitionMode.visionOnly) {
      if (settings.enabled) {
        settings = settings.copyWith(enabled: false);
        try {
          await _a2aRepository.save(settings);
        } catch (_) {}
      }
      if (_prefs.getString(SharedPrefsConstants.aiProviderMode) != 'cloud') {
        await _prefs.setString(SharedPrefsConstants.aiProviderMode, 'cloud');
      }
    }

    if (!mounted) return;
    setState(() {
      _a2aSettings = settings;
      _refreshFromStorage(settings);
      _loading = false;
    });
  }

  void _refreshFromStorage(A2ADelegationSettings a2a) {
    _cloudConsent =
        _prefs.getBool(SharedPrefsConstants.cloudAiConsentGiven) ?? false;

    final recognition = RecognitionMode.fromStorage(
      _prefs.getString(SharedPrefsConstants.recognitionMode),
    );
    _ocrEngine = switch (recognition) {
      RecognitionMode.auto => OcrEngine.auto,
      RecognitionMode.visionOnly => OcrEngine.gemini,
      RecognitionMode.ocrOnly => OcrEngine.local,
    };

    // Gemini OCR is hard-locked to the Gemini AI level.
    if (_ocrEngine == OcrEngine.gemini) {
      _activeAi = ActiveAiLevel.gemini;
      return;
    }

    if (a2a.enabled) {
      _activeAi = ActiveAiLevel.a2a;
      return;
    }

    final providerMode = _prefs.getString(SharedPrefsConstants.aiProviderMode);
    if (providerMode == 'cloud') {
      _activeAi = ActiveAiLevel.gemini;
    } else if (providerMode == 'onDevice') {
      _activeAi = _localAiSupported ? ActiveAiLevel.local : ActiveAiLevel.none;
    } else {
      _activeAi = _localAiSupported
          ? ActiveAiLevel.local
          : ActiveAiLevel.gemini;
    }
  }

  Future<void> _selectOcr(OcrEngine engine) async {
    if (engine == _ocrEngine) return;
    final mode = switch (engine) {
      OcrEngine.auto => RecognitionMode.auto,
      OcrEngine.local => RecognitionMode.ocrOnly,
      OcrEngine.gemini => RecognitionMode.visionOnly,
    };
    await _prefs.setString(
      SharedPrefsConstants.recognitionMode,
      mode.storageValue,
    );
    if (!mounted) return;
    setState(() => _ocrEngine = engine);

    // Gemini OCR is hard-linked to the active Gemini AI level. Auto and local
    // OCR keep the current AI selection untouched.
    if (engine == OcrEngine.gemini) {
      await _selectAi(ActiveAiLevel.gemini);
    }
  }

  Future<void> _setA2aEnabled(bool enabled) async {
    final A2ADelegationSettings current;
    final existing = _a2aSettings;
    if (existing != null) {
      current = existing;
    } else {
      try {
        current = await _a2aRepository.load();
      } catch (_) {
        return;
      }
    }
    if (!mounted) return;
    if (current.enabled == enabled) {
      setState(() => _a2aSettings = current);
      return;
    }
    final updated = current.copyWith(enabled: enabled);
    await _a2aRepository.save(updated);
    if (!mounted) return;
    setState(() => _a2aSettings = updated);
  }

  Future<void> _selectAi(ActiveAiLevel level) async {
    if (level == ActiveAiLevel.none) return;
    if (level == _activeAi && level != ActiveAiLevel.gemini) return;

    if (level == ActiveAiLevel.local) {
      if (!_localAiSupported) return;
      await _prefs.setString(SharedPrefsConstants.aiProviderMode, 'onDevice');
      await _setA2aEnabled(false);
    } else if (level == ActiveAiLevel.gemini) {
      await _prefs.setString(SharedPrefsConstants.aiProviderMode, 'cloud');
      await _setA2aEnabled(false);
    } else if (level == ActiveAiLevel.a2a) {
      if (_a2aSettings == null) return;
      await _setA2aEnabled(true);
    }

    if (!mounted) return;
    setState(() => _activeAi = level);
  }

  Future<void> _setCloudConsent(bool value) async {
    await _prefs.setBool(SharedPrefsConstants.cloudAiConsentGiven, value);
    if (!mounted) return;
    setState(() => _cloudConsent = value);
  }

  String get _geminiModelName {
    final configured = _prefs
        .getString(SharedPrefsConstants.cloudAiModelName)
        ?.trim();
    if (configured == null || configured.isEmpty) {
      return 'gemini-3.1-flash-lite';
    }
    return configured;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveActiveAi = _ocrEngine == OcrEngine.gemini
        ? ActiveAiLevel.gemini
        : _activeAi;
    final children = <Widget>[
      OcrMethodSection(
        selected: _ocrEngine,
        cloudConsentGranted: _cloudConsent,
        onChanged: _selectOcr,
      ),
      ActiveAiSelectorSection(
        selected: effectiveActiveAi,
        localSupported: _localAiSupported,
        cloudConsentGranted: _cloudConsent,
        a2aSettings: _a2aSettings,
        a2aLoading: _loading,
        lockedToGemini: _ocrEngine == OcrEngine.gemini,
        onChanged: _selectAi,
      ),
    ];

    if (effectiveActiveAi == ActiveAiLevel.gemini) {
      children.add(
        GeminiParametersSection(
          consentGranted: _cloudConsent,
          modelName: _geminiModelName,
          onConsentChanged: _setCloudConsent,
        ),
      );
    } else if (effectiveActiveAi == ActiveAiLevel.a2a) {
      children.add(
        A2aParametersSection(
          settings: _a2aSettings,
          loading: _loading,
          onOpen: widget.onOpenA2aAgents,
        ),
      );
    } else if (effectiveActiveAi == ActiveAiLevel.local && _localAiSupported) {
      children.add(
        AiModelSection(
          showLocalModel: true,
          showCloudSettings: false,
          onSettingsChanged: () {
            _loadState();
          },
        ),
      );
    }

    return _PreferencesPage(
      storageKey: 'preferences-ai-ocr',
      children: children,
    );
  }
}

/// Page 3: external A2A agent delegation.
class A2aAgentsPage extends StatelessWidget {
  const A2aAgentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PreferencesPage(
      storageKey: 'preferences-a2a-agents',
      children: [
        PlatformCapabilityNote(kind: PlatformCapabilityKind.agents),
        A2ADelegationSettingsSection(),
      ],
    );
  }
}

/// Page 4: theme, security, sharing, region, support and version.
class SystemSettingsPage extends StatelessWidget {
  const SystemSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PreferencesPage(
      storageKey: 'preferences-system',
      children: [SettingsSection(), VersionLabel()],
    );
  }
}

class _PreferencesPage extends StatelessWidget {
  const _PreferencesPage({required this.storageKey, required this.children});

  final String storageKey;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final spacedChildren = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        spacedChildren.add(const SizedBox(height: Insets.medium));
      }
      spacedChildren.add(children[i]);
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SizedBox(
          width: double.infinity,
          child: SingleChildScrollView(
            key: PageStorageKey<String>(storageKey),
            padding: const EdgeInsets.symmetric(vertical: Insets.normal),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: spacedChildren,
            ),
          ),
        ),
      ),
    );
  }
}
