// Separate native diagnostic entrypoint. Never imported by lib/main.dart.
// Uses only Google's sample app/unit; no billing or game-policy overrides.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pocket_mayhem/services/monetization/ad_privacy.dart';
import 'package:pocket_mayhem/services/monetization/audience.dart';

const _sampleApp = 'ca-app-pub-3940256099942544~3347511713';
const _sampleUnit = 'ca-app-pub-3940256099942544/1033173712';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (const String.fromEnvironment('AD_AUDIENCE') != 'children_and_families' ||
      const String.fromEnvironment('ADMOB_ANDROID_APP_ID') != _sampleApp ||
      !const bool.fromEnvironment('ENABLE_TEST_ADS') ||
      const bool.fromEnvironment('ENABLE_PRODUCTION_ADS') ||
      const String.fromEnvironment('PURCHASE_VERIFICATION_URL').isNotEmpty) {
    throw StateError(
      'The native probe requires official test ads and disabled billing.',
    );
  }
  runApp(const MaterialApp(home: AdProbe()));
}

class AdProbe extends StatefulWidget {
  const AdProbe({
    super.key,
    this.ads,
    this.consent,
    this.serviceTimeout = const Duration(seconds: 30),
  });
  @visibleForTesting
  final AdsGateway? ads;
  @visibleForTesting
  final ConsentGateway? consent;
  @visibleForTesting
  final Duration serviceTimeout;
  @override
  State<AdProbe> createState() => _AdProbeState();
}

class _AdProbeState extends State<AdProbe> with WidgetsBindingObserver {
  late final AdsGateway _ads;
  late final ConsentGateway _consent;
  final _events = <String>[];
  FullscreenAd? _ad;
  FullscreenAd? _presentingAd;
  bool _busy = false;
  bool _consentAllowsAds = false;
  bool _foreground = true;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _ads = widget.ads ?? GoogleAdsGateway();
    _consent = widget.consent ?? GoogleConsentGateway();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    _foreground = state == null || state == AppLifecycleState.resumed;
  }

  bool _current(int generation) =>
      mounted && _foreground && generation == _generation;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground && _presentingAd == null) {
      _generation++;
      _ad?.dispose();
      _ad = null;
      _consentAllowsAds = false;
      _busy = false;
    }
    if (mounted) setState(() {});
  }

  void _event(String text) {
    debugPrint('POCKET_MAYHEM_QA: $text');
    if (mounted) setState(() => _events.add(text));
  }

  Future<void> _checkConsent() async {
    if (_busy || !_foreground) return;
    final generation = ++_generation;
    _ad?.dispose();
    _ad = null;
    setState(() {
      _busy = true;
      _consentAllowsAds = false;
    });
    try {
      await _consent
          .update(AudienceAgeBand.under13)
          .timeout(widget.serviceTimeout);
      if (!_current(generation)) return;
      final value = await _consent.snapshot().timeout(widget.serviceTimeout);
      if (!_current(generation)) return;
      _consentAllowsAds = !value.requiresForm && value.canRequestAds;
      _event(
        'UMP updated: form=${value.requiresForm}, canRequestAds=${value.canRequestAds}, privacyOptions=${value.privacyOptionsRequired}',
      );
    } catch (error) {
      if (_current(generation)) {
        _event('UMP update failed: ${error.runtimeType}');
      }
    } finally {
      if (_current(generation)) setState(() => _busy = false);
    }
  }

  Future<void> _load() async {
    if (_busy || !_foreground || !_consentAllowsAds) return;
    final generation = _generation;
    var expired = false;
    setState(() => _busy = true);
    _ad?.dispose();
    _ad = null;
    try {
      await _ads.initialize().timeout(widget.serviceTimeout);
      if (!_current(generation)) return;
      _event('SDK initialized with child treatment and G rating');
      final loaded = await _ads
          .load(_sampleUnit)
          .then((ad) {
            if (expired || !_current(generation)) ad.dispose();
            return ad;
          })
          .timeout(widget.serviceTimeout);
      if (!_current(generation)) return;
      _ad = loaded;
      _event('Official test interstitial loaded');
    } catch (error) {
      if (_current(generation)) {
        _event('Test load failed: ${error.runtimeType}');
      }
    } finally {
      expired = true;
      if (_current(generation)) setState(() => _busy = false);
    }
  }

  Future<void> _show() async {
    final ad = _ad;
    if (ad == null || _busy || !_foreground || !_consentAllowsAds) return;
    setState(() {
      _busy = true;
      _ad = null;
      _presentingAd = ad;
    });
    var finished = false;
    void finish(String event) {
      if (finished) return;
      finished = true;
      ad.dispose();
      if (identical(_presentingAd, ad)) _presentingAd = null;
      _event(event);
      if (mounted) setState(() => _busy = false);
    }

    try {
      await ad.show(
        onShown: () => _event('Official test interstitial shown'),
        onDismissed: () => finish('Official test interstitial dismissed'),
        onFailed: () =>
            finish('Official test interstitial presentation failed'),
      );
    } catch (error) {
      finish('Test presentation failed: ${error.runtimeType}');
    }
  }

  @override
  void dispose() {
    _generation++;
    WidgetsBinding.instance.removeObserver(this);
    _ad?.dispose();
    _presentingAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Native ad test probe')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Developer diagnostic — official sample ads only.\nThis is not the game or a store release.',
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy || !_foreground ? null : _checkConsent,
            child: const Text('Check child UMP status'),
          ),
          FilledButton(
            onPressed: _busy || !_foreground || !_consentAllowsAds
                ? null
                : _load,
            child: const Text('Load official test ad'),
          ),
          FilledButton(
            onPressed:
                _busy || !_foreground || !_consentAllowsAds || _ad == null
                ? null
                : _show,
            child: const Text('Show official test ad'),
          ),
          if (_busy) const LinearProgressIndicator(),
          const SizedBox(height: 24),
          for (final event in _events)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(event),
            ),
        ],
      ),
    ),
  );
}
