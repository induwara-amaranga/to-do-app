import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

/// AI settings that can change without a release, through Firebase Remote
/// Config. The app ships with [defaults], so AI works exactly as built when
/// Remote Config is unreachable or the Firebase project isn't set up.
///
/// Remote Config parameters (Firebase console › Remote Config):
///   ai_enabled  boolean  false turns AI off ("AI is turned off for now")
///   ai_model    string   Gemini model name, e.g. gemini-4-hydrogen
///   ai_prompt   string   prompt template with {goal}, {timeframe} and {now};
///                        empty, or missing {goal}, uses the built-in prompt
class AiSettings {
  const AiSettings({
    required this.enabled,
    required this.model,
    required this.promptTemplate,
  });

  final bool enabled;
  final String model;

  /// Empty means the built-in prompt.
  final String promptTemplate;

  /// `--dart-define=AI_MODEL=<name>` wins over Remote Config (for testing a
  /// model locally).
  static const _modelOverride = String.fromEnvironment('AI_MODEL');

  static const defaultModel = 'gemini-4-hydrogen';

  static const defaults = AiSettings(
    enabled: true,
    model: defaultModel,
    promptTemplate: '',
  );

  static const _kEnabled = 'ai_enabled';
  static const _kModel = 'ai_model';
  static const _kPrompt = 'ai_prompt';

  static FirebaseRemoteConfig? _config;

  /// The settings to use now: Remote Config's when it is running, otherwise
  /// [defaults].
  static AiSettings current() {
    final c = _config;
    final fromRemote = c == null
        ? defaults
        : AiSettings(
            enabled: c.getBool(_kEnabled),
            model: c.getString(_kModel).trim(),
            promptTemplate: c.getString(_kPrompt),
          );
    return fromRemote.sanitized(modelOverride: _modelOverride);
  }

  /// Fills gaps and drops unusable values, so a mistake in the console can
  /// never break AI: no model → [defaultModel]; a prompt without {goal} → the
  /// built-in prompt.
  @visibleForTesting
  AiSettings sanitized({String modelOverride = ''}) => AiSettings(
    enabled: enabled,
    model: modelOverride.isNotEmpty
        ? modelOverride
        : (model.isEmpty ? defaultModel : model),
    promptTemplate: promptTemplate.contains('{goal}') ? promptTemplate : '',
  );

  /// Called by `FirebaseSetup` once Firebase is running. Applies the values
  /// fetched on an earlier launch at once, and fetches new ones in the
  /// background (at most every 12 hours) for the next call.
  static Future<void> attach() async {
    final c = FirebaseRemoteConfig.instance;
    await c.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: kReleaseMode
            ? const Duration(hours: 12)
            : const Duration(minutes: 1),
      ),
    );
    await c.setDefaults({
      _kEnabled: defaults.enabled,
      _kModel: defaults.model,
      _kPrompt: defaults.promptTemplate,
    });
    await c.activate(); // values fetched last time
    _config = c;
    // Not awaited: offline or slow must not hold anything up.
    unawaited(c.fetchAndActivate().then((_) {}, onError: (_) {}));
  }

  @visibleForTesting
  static void reset() => _config = null;
}
