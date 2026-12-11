import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/app_services.dart';
import '../services/monetization/monetization_controller.dart';
import 'grown_up_gate.dart';
import 'palette.dart';
import 'widgets/common.dart';
import 'widgets/save_notice.dart';

/// Public addresses. Never put private values here.
abstract final class Links {
  static final privacy = Uri.parse('https://mellowtock.web.app/privacy');
  static final terms = Uri.parse('https://mellowtock.web.app/terms');
  static final game = Uri.parse('https://mellowtock.web.app/games/tidy-tuck');
  static final support = Uri.parse('mailto:ganeshbhat051@gmail.com?subject=Tidy%20Tuck');
}

const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0');

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.services});
  final AppServices services;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  AppServices get s => widget.services;

  @override
  void initState() {
    super.initState();
    s.monetization.setConsentSurface(ConsentSurface.settings);
  }

  @override
  void dispose() {
    s.monetization.setConsentSurface(ConsentSurface.hidden);
    super.dispose();
  }

  Future<void> _link(Uri uri, {bool grownUpCheck = true}) async {
    if (grownUpCheck && !await confirmGrownUp(context)) return;
    if (!mounted) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication).catchError((Object _) => false);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not open ${uri.scheme == 'mailto' ? 'email' : 'the page'}.')));
    }
  }

  Future<void> _startOver() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start over?'),
        content: const Text('This empties every shelf and forgets your stars and Daily Tuck days on this device. Settings and purchases stay.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep my boxes')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: TT.coralDeep),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Start over'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await s.progress.startOver();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
          s.progress.saveFailed ? 'A fresh start for this session. Please retry saving.' : 'All tidy. A fresh start!',
        )));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([s.progress, s.monetization]),
          builder: (context, _) {
            final p = s.progress;
            final m = s.monetization;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Row(
                  children: [
                    RoundButton(icon: Icons.arrow_back_rounded, label: 'Back', onTap: () => Navigator.of(context).maybePop()),
                    const SizedBox(width: 12),
                    Text('Settings', style: theme.headlineSmall),
                  ],
                ),
                const SizedBox(height: 16),
                SaveNotice(progress: p),
                _Section(
                  title: 'Sound and feel',
                  children: [
                    _Toggle('Sound effects', Icons.volume_up_rounded, p.sound, (v) => p.setSetting('sound', v)),
                    _Toggle('Music', Icons.music_note_rounded, p.music, (v) {
                      p.setSetting('music', v);
                      s.feel.syncMusic();
                    }),
                    _Toggle('Vibration', Icons.vibration_rounded, p.haptics, (v) => p.setSetting('haptics', v)),
                  ],
                ),
                _Section(
                  title: 'Comfort',
                  children: [
                    _Toggle('Reduced motion', Icons.motion_photos_off_rounded, p.reducedMotion, (v) => p.setSetting('reduced_motion', v),
                        subtitle: 'Fewer wobbles and swoops.'),
                    _Toggle('Tap to place', Icons.touch_app_rounded, p.tapToPlace, (v) => p.setSetting('tap_to_place', v),
                        subtitle: 'Tap a thing, then tap the box. No dragging needed.'),
                  ],
                ),
                if (m.billingConfigured || (m.adsConfigured && m.privacyOptionsRequired))
                  _Section(
                    title: 'For grown-ups',
                    children: [
                      if (m.billingConfigured && !m.adsRemoved)
                        _Action(
                          'Remove ads',
                          Icons.block_rounded,
                          subtitle: m.priceLabel == null
                              ? 'One purchase, no more ads, plus 15 hints.'
                              : '${m.priceLabel} once. No more ads, plus 15 hints.',
                          onTap: m.purchaseAvailable
                              ? () async {
                                  if (await confirmGrownUp(context)) await m.buyRemoveAds();
                                }
                              : null,
                        ),
                      if (m.billingConfigured && m.adsRemoved)
                        const _Action('Ads removed', Icons.verified_rounded, subtitle: 'Thank you for supporting Tidy Tuck.'),
                      if (m.billingConfigured)
                        _Action('Restore purchases', Icons.restore_rounded, onTap: () async {
                          if (await confirmGrownUp(context)) await m.restorePurchases();
                        }),
                      if (m.adsConfigured && m.privacyOptionsRequired)
                        _Action('Privacy choices', Icons.privacy_tip_rounded, onTap: () async {
                          if (await confirmGrownUp(context)) await m.showPrivacyOptions();
                        }),
                      if (m.statusMessage != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                          child: Text(m.statusMessage!, style: theme.bodySmall?.copyWith(color: TT.inkSoft)),
                        ),
                    ],
                  ),
                _Section(
                  title: 'About',
                  children: [
                    _Action('Privacy policy', Icons.shield_outlined, onTap: () => _link(Links.privacy, grownUpCheck: false)),
                    _Action('Terms', Icons.description_outlined, onTap: () => _link(Links.terms, grownUpCheck: false)),
                    _Action('Help and feedback', Icons.mail_outline_rounded, onTap: () => _link(Links.support)),
                    _Action(
                      'Licences',
                      Icons.article_outlined,
                      onTap: () => showLicensePage(context: context, applicationName: 'Tidy Tuck', applicationVersion: appVersion),
                    ),
                    _Action('Start over', Icons.restart_alt_rounded, onTap: _startOver),
                  ],
                ),
                const SizedBox(height: 18),
                Center(
                  child: Column(
                    children: [
                      const TuckView(pose: TuckPose.sleep, size: 84),
                      Text('Tidy Tuck $appVersion', style: theme.labelMedium?.copyWith(color: TT.inkSoft)),
                      const SizedBox(height: 2),
                      Text('Made with care by MellowtockGames', style: theme.bodySmall?.copyWith(color: TT.inkSoft)),
                      const SizedBox(height: 2),
                      Text('No accounts. No tracking. Your progress stays on this device.',
                          textAlign: TextAlign.center, style: theme.bodySmall?.copyWith(color: TT.inkSoft)),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
          child: Text(title.toUpperCase(), style: Theme.of(context).textTheme.labelMedium?.copyWith(color: TT.inkSoft, letterSpacing: 1.2)),
        ),
        Container(
          decoration: BoxDecoration(color: TT.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: TT.line, width: 1.5)),
          child: Column(children: children),
        ),
      ],
    ),
  );
}

class _Toggle extends StatelessWidget {
  const _Toggle(this.label, this.icon, this.value, this.onChanged, {this.subtitle});
  final String label;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => SwitchListTile(
    value: value,
    onChanged: onChanged,
    secondary: Icon(icon, color: TT.ink),
    title: Text(label, style: Theme.of(context).textTheme.titleMedium),
    subtitle: subtitle == null ? null : Text(subtitle!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: TT.inkSoft)),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
  );
}

class _Action extends StatelessWidget {
  const _Action(this.label, this.icon, {this.onTap, this.subtitle});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: TT.ink),
    title: Text(label, style: Theme.of(context).textTheme.titleMedium),
    subtitle: subtitle == null ? null : Text(subtitle!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: TT.inkSoft)),
    trailing: onTap == null ? null : const Icon(Icons.chevron_right_rounded, color: TT.inkSoft),
    onTap: onTap,
    enabled: onTap != null || subtitle != null,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
  );
}
