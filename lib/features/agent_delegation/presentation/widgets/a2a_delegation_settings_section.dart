import 'package:flutter/material.dart';
import 'package:medbat/core/a2a/a2a_agent_configuration.dart';
import 'package:medbat/core/di/injection.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_settings_repository.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_delegation_settings.dart';
import 'package:medbat/features/agent_delegation/presentation/pages/a2a_delegation_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Settings for the external A2A agent.
///
/// A2A is disabled by default. Consent is stored separately from
/// `cloud_ai_consent_given`, and the token is written only to secure storage.
class A2ADelegationSettingsSection extends StatefulWidget {
  const A2ADelegationSettingsSection({super.key});

  @override
  State<A2ADelegationSettingsSection> createState() =>
      _A2ADelegationSettingsSectionState();
}

class _A2ADelegationSettingsSectionState
    extends State<A2ADelegationSettingsSection> {
  late final A2ADelegationSettingsRepository _repository;
  late final SharedPreferences _prefs;

  final _endpointController = TextEditingController();
  final _timeoutController = TextEditingController();
  final _tokenController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _enabled = false;
  bool _consent = false;
  bool _allowInsecureLocalhost = false;
  bool _tokenConfigured = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _repository = getIt<A2ADelegationSettingsRepository>();
    _prefs = getIt<SharedPreferences>();
    _load();
  }

  @override
  void dispose() {
    _endpointController.dispose();
    _timeoutController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final settings = await _repository.load();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _enabled = settings.enabled;
      _consent = settings.consentGiven;
      _allowInsecureLocalhost = settings.allowInsecureLocalhost;
      _tokenConfigured = settings.tokenConfigured;
      _endpointController.text = settings.endpoint?.toString() ?? '';
      _timeoutController.text = settings.timeout.inSeconds.toString();
    });
  }

  Uri? _parseEndpoint() {
    final raw = _endpointController.text.trim();
    if (raw.isEmpty) return null;
    final parsed = Uri.tryParse(raw);
    if (parsed == null || parsed.host.isEmpty) return null;
    return parsed;
  }

  bool get _isLoopbackEndpoint {
    final endpoint = _parseEndpoint();
    return endpoint != null && isLoopbackA2AHost(endpoint.host);
  }

  Future<void> _persist() async {
    final rawEndpoint = _endpointController.text.trim();
    if (rawEndpoint.isNotEmpty && _parseEndpoint() == null) {
      setState(() {
        _statusMessage = 'Endpoint must be a valid URL with a host.';
      });
      return;
    }
    setState(() {
      _saving = true;
      _statusMessage = null;
    });
    final seconds =
        int.tryParse(_timeoutController.text.trim()) ??
            A2ADelegationSettings.defaultTimeout.inSeconds;
    final settings = A2ADelegationSettings(
      enabled: _enabled,
      consentGiven: _consent,
      endpoint: _parseEndpoint(),
      timeout: Duration(seconds: seconds > 0 ? seconds : 60),
      allowInsecureLocalhost: _allowInsecureLocalhost,
      tokenConfigured: _tokenConfigured,
    );
    await _repository.save(settings);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _statusMessage = 'Saved.';
    });
  }

  Future<void> _setEnabled(bool value) async {
    setState(() => _enabled = value);
    await _persist();
  }

  Future<void> _setConsent(bool value) async {
    setState(() => _consent = value);
    await _persist();
  }

  Future<void> _saveToken() async {
    final token = _tokenController.text.trim();
    if (token.isEmpty) {
      setState(() => _statusMessage = 'Enter a token first.');
      return;
    }
    final saved = await _repository.saveToken(token);
    if (!mounted) return;
    setState(() {
      _tokenConfigured = saved;
      _tokenController.clear();
      _statusMessage = saved
          ? 'Token stored in secure storage.'
          : 'Token could not be stored.';
    });
  }

  Future<void> _clearToken() async {
    final removed = await _repository.clearToken();
    if (!mounted) return;
    setState(() {
      _tokenConfigured = !removed;
      _statusMessage = removed
          ? 'Token removed from secure storage.'
          : 'Token could not be removed.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.colorScheme.onSurface.withValues(alpha: 0.65);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: theme.dividerColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: _loading
            ? const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.hub_outlined, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'A2A delegation (external agent)',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Delegation is disabled by default. Nothing is saved until '
                    'you review and explicitly confirm a staged result.',
                    style: theme.textTheme.bodySmall?.copyWith(color: secondary),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Enable A2A delegation'),
                    value: _enabled,
                    onChanged: _setEnabled,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'I consent to send data to an external A2A agent',
                    ),
                    subtitle: const Text(
                      'This consent is separate from cloud AI consent.',
                    ),
                    value: _consent,
                    onChanged: _setConsent,
                  ),
                  TextField(
                    controller: _endpointController,
                    decoration: const InputDecoration(
                      labelText: 'A2A endpoint',
                      hintText: 'https://host.example/a2a',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _timeoutController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Timeout (seconds)',
                    ),
                  ),
                  if (_isLoopbackEndpoint) ...[
                    const SizedBox(height: 4),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Allow insecure HTTP for localhost (127.0.0.1)',
                      ),
                      value: _allowInsecureLocalhost,
                      onChanged: (value) {
                        setState(
                          () => _allowInsecureLocalhost = value ?? false,
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 8),
                  TextField(
                    controller: _tokenController,
                    obscureText: true,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: 'Bearer token',
                      hintText: _tokenConfigured
                          ? 'A token is already stored'
                          : 'Optional for local test agents',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: _saveToken,
                        child: const Text('Save token'),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _tokenConfigured ? _clearToken : null,
                        child: const Text('Remove token'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      FilledButton(
                        onPressed: _saving ? null : _persist,
                        child: const Text('Save settings'),
                      ),
                      const SizedBox(width: 8),
                      if (_saving)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _statusMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: secondary,
                      ),
                    ),
                  ],
                  const Divider(height: 24),
                  Text(
                    'The A2A token is stored only in flutter_secure_storage. '
                    'Records from the agent use the isolated '
                    '"a2a-external-agent" source and never mix with manual '
                    'wallet records.',
                    style: theme.textTheme.bodySmall?.copyWith(color: secondary),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      A2ADelegationPage.show(
                        context,
                        initialSubjectId:
                            _prefs.getString('selected_patient_id') ?? '',
                      );
                    },
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: const Text('Open delegation review'),
                  ),
                ],
              ),
      ),
    );
  }
}
