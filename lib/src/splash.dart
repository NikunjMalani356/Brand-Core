import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'remote_config_service.dart';
import 'theme.dart';
import 'widgets.dart';

/// The launch sequence every game shows right after the system splash
/// (plain white): first [TextSplash] ("Vayro Games"), then [IconSplash] (the
/// app icon, plus the Privacy Policy / Terms dialog on the first launch).
///
/// Put it above the navigator so it also covers a game opened at launch, and
/// remove it in [onDone]:
/// ```dart
/// MaterialApp(
///   builder: (context, child) => Stack(fit: StackFit.expand, children: [
///     child!,
///     if (_splash)
///       BrandSplash(
///         icon: const AssetImage('assets/icon/app_icon.png'),
///         needsConsent: !termsAccepted,
///         onAccept: saveTermsAccepted,
///         onDone: () => setState(() => _splash = false),
///       ),
///   ]),
/// )
/// ```
/// The game stores the acceptance itself ([onAccept]) and passes
/// [needsConsent] = false once it is saved, so the dialog opens only once.
class BrandSplash extends StatefulWidget {
  const BrandSplash({
    super.key,
    required this.icon,
    required this.needsConsent,
    required this.onAccept,
    required this.onDone,
    this.text = 'Vayro Games',
    this.iconSize = 88,
    this.consentTitle = 'Welcome',
  });

  /// The app icon (usually an [AssetImage] of the launcher icon).
  final ImageProvider icon;

  /// Show the Privacy Policy / Terms dialog (first launch only).
  final bool needsConsent;

  /// Saves the acceptance; awaited before the splash leaves.
  final Future<void> Function() onAccept;

  /// Called once both splashes are gone and the widget can be removed.
  final VoidCallback onDone;

  /// Wordmark on the first splash.
  final String text;
  final double iconSize;
  final String consentTitle;

  @override
  State<BrandSplash> createState() => _BrandSplashState();
}

class _BrandSplashState extends State<BrandSplash> {
  bool _textDone = false;

  @override
  Widget build(BuildContext context) {
    // The icon screen waits (white) under the text splash, so the text
    // splash's fade-out leads straight into it.
    return Stack(
      fit: StackFit.expand,
      children: [
        IconSplash(
          icon: widget.icon,
          iconSize: widget.iconSize,
          active: _textDone,
          needsConsent: widget.needsConsent,
          consentTitle: widget.consentTitle,
          onAccept: widget.onAccept,
          onDone: widget.onDone,
        ),
        if (!_textDone) TextSplash(text: widget.text, onDone: () => setState(() => _textDone = true)),
      ],
    );
  }
}

/// Text-only splash ("Vayro Games"): the text fades in at the centre, holds a
/// moment and fades out; after a short pause on the empty white screen the
/// screen below is revealed.
class TextSplash extends StatefulWidget {
  const TextSplash({super.key, required this.onDone, this.text = 'Vayro Games'});

  /// Called once the splash has faded out and can be removed.
  final VoidCallback onDone;
  final String text;

  @override
  State<TextSplash> createState() => _TextSplashState();
}

class _TextSplashState extends State<TextSplash> with SingleTickerProviderStateMixin {
  // 0-0.8 s text fades in, holds until 1.5 s, fades out by 2.15 s, a short
  // pause on the empty white screen until 2.65 s, then the screen below is
  // revealed.
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2900))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    })
    ..forward();

  /// Text fades in (0 - 0.8 s).
  late final Animation<double> _in = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, 0.276, curve: Curves.easeInOut),
  );

  /// Text fades out (1.5 - 2.15 s).
  late final Animation<double> _textOut = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.517, 0.741, curve: Curves.easeInOut),
  );

  /// After the pause, the white screen fades away (2.65 - 2.9 s).
  late final Animation<double> _out = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.914, 1.0, curve: Curves.easeOut),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final overlay = 1 - _out.value;
        return IgnorePointer(
          ignoring: overlay < 0.5,
          child: Opacity(
            opacity: overlay,
            child: ColoredBox(
              color: Colors.white,
              child: Center(
                child: Opacity(
                  opacity: _in.value * (1 - _textOut.value),
                  // Clean geometric sans, like a wordmark.
                  child: Text(
                    widget.text,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      package: 'brand_core',
                      fontSize: 38,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111111),
                      letterSpacing: -0.5,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// App icon splash: the icon fades in on white. When [needsConsent] is set a
/// Privacy Policy and Terms dialog ([ConsentCard]) opens on top of it, and the
/// screen leaves only after the player taps Continue. Otherwise it just holds
/// the icon a moment.
class IconSplash extends StatefulWidget {
  const IconSplash({
    super.key,
    required this.icon,
    required this.needsConsent,
    required this.onAccept,
    required this.onDone,
    this.active = true,
    this.iconSize = 88,
    this.consentTitle = 'Welcome',
  });

  final ImageProvider icon;

  /// Waits on a blank white screen until this turns true (for example while
  /// a [TextSplash] above it plays), then starts.
  final bool active;

  /// Show the Privacy Policy / Terms dialog.
  final bool needsConsent;

  /// Saves the acceptance; awaited before the splash leaves.
  final Future<void> Function() onAccept;

  /// Called once the splash has faded out and can be removed.
  final VoidCallback onDone;
  final double iconSize;
  final String consentTitle;

  @override
  State<IconSplash> createState() => _IconSplashState();
}

class _IconSplashState extends State<IconSplash> with TickerProviderStateMixin {
  /// Icon fades and scales in.
  late final AnimationController _icon = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  /// The consent dialog slides up into view.
  late final AnimationController _dialog = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  /// The whole white screen fades away, revealing the app.
  late final AnimationController _out = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));

  bool _accepting = false;

  @override
  void initState() {
    super.initState();
    if (widget.active) _run();
  }

  @override
  void didUpdateWidget(IconSplash old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _run();
  }

  Future<void> _run() async {
    await _icon.forward();
    if (!mounted) return;
    if (widget.needsConsent) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (mounted) _dialog.forward();
      return; // _continue() finishes the splash.
    }
    await Future<void>.delayed(const Duration(milliseconds: 900));
    await _finish();
  }

  Future<void> _continue() async {
    if (_accepting) return;
    setState(() => _accepting = true);
    await widget.onAccept();
    if (!mounted) return;
    await _dialog.reverse();
    await _finish();
  }

  Future<void> _finish() async {
    if (!mounted) return;
    await _out.forward();
    if (mounted) widget.onDone();
  }

  @override
  void dispose() {
    _icon.dispose();
    _dialog.dispose();
    _out.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iconIn = CurvedAnimation(parent: _icon, curve: Curves.easeOutCubic);
    final dialogIn = CurvedAnimation(parent: _dialog, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: Listenable.merge([_icon, _dialog, _out]),
      builder: (context, _) {
        final overlay = 1 - Curves.easeOut.transform(_out.value);
        return IgnorePointer(
          ignoring: overlay < 0.5,
          child: Opacity(
            opacity: overlay,
            child: ColoredBox(
              color: Colors.white,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Center(
                    child: Opacity(
                      opacity: iconIn.value,
                      child: Transform.scale(
                        scale: 0.85 + 0.15 * iconIn.value,
                        child: AppIconImage(image: widget.icon, size: widget.iconSize),
                      ),
                    ),
                  ),
                  if (_dialog.value > 0) ...[
                    ColoredBox(color: Colors.black.withValues(alpha: 0.35 * dialogIn.value)),
                    Center(
                      child: Opacity(
                        opacity: dialogIn.value,
                        child: Transform.translate(
                          offset: Offset(0, 24 * (1 - dialogIn.value)),
                          child: ConsentCard(
                            icon: widget.icon,
                            title: widget.consentTitle,
                            busy: _accepting,
                            onContinue: _continue,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The app icon with rounded corners and a soft shadow.
class AppIconImage extends StatelessWidget {
  const AppIconImage({super.key, required this.image, required this.size});
  final ImageProvider image;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.22),
        boxShadow: const [BoxShadow(color: Color(0x2218202B), blurRadius: 18, offset: Offset(0, 6))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: Image(image: image, fit: BoxFit.cover, semanticLabel: 'App icon'),
      ),
    );
  }
}

/// Privacy Policy and Terms dialog with a Continue button, in the family's
/// [DialogCard] / [PillButton] style. The links open [openLegalPage].
class ConsentCard extends StatefulWidget {
  const ConsentCard({
    super.key,
    required this.icon,
    required this.onContinue,
    this.title = 'Welcome',
    this.busy = false,
  });

  final ImageProvider icon;
  final VoidCallback onContinue;
  final String title;

  /// Fades the button and ignores taps (while the acceptance is saved).
  final bool busy;

  @override
  State<ConsentCard> createState() => _ConsentCardState();
}

class _ConsentCardState extends State<ConsentCard> {
  late final _privacy = TapGestureRecognizer()..onTap = () => openLegalPage(LegalPage.privacy);
  late final _terms = TapGestureRecognizer()..onTap = () => openLegalPage(LegalPage.terms);

  @override
  void dispose() {
    _privacy.dispose();
    _terms.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final link = T.body(15, weight: FontWeight.w700, color: C.blue, height: 1.45);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Material(
        type: MaterialType.transparency,
        child: DialogCard(
          title: widget.title,
          top: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: AppIconImage(image: widget.icon, size: 64),
          ),
          children: [
            Text.rich(
              TextSpan(
                style: T.body(15, color: C.muted, height: 1.45),
                children: [
                  const TextSpan(text: 'Before you start, please review our '),
                  TextSpan(text: 'Privacy Policy', style: link, recognizer: _privacy),
                  const TextSpan(text: ' and '),
                  TextSpan(text: 'Terms & Conditions', style: link, recognizer: _terms),
                  const TextSpan(text: '. By tapping Continue, you agree to them.'),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            PillButton(label: 'Continue', onTap: widget.onContinue, enabled: !widget.busy),
          ],
        ),
      ),
    );
  }
}

/// Remote Config keys (top level of the `data` JSON) holding the legal URLs.
abstract final class LegalPage {
  static const privacy = 'privacy';
  static const terms = 'terms';
}

/// Opens the page whose URL is under [key] in Remote Config's `data` JSON
/// ([LegalPage.privacy] or [LegalPage.terms]) in the browser. Does nothing
/// (and never throws) when the URL is missing or cannot be opened.
Future<void> openLegalPage(String key) async {
  try {
    // The fetch usually already runs from AdService.init; this joins it (or
    // returns at once when done) so a tap on the first launch still gets the
    // URL.
    await RemoteConfigService.instance.setUpRemoteConfig().timeout(const Duration(seconds: 6));
  } catch (_) {
    // Timed out: use whatever values are already on the phone.
  }
  final url = (await RemoteConfigService.instance.getConfigDataByKey(key: key))?.toString().trim() ?? '';
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasScheme) {
    debugPrint('No "$key" URL in Remote Config');
    return;
  }
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (e) {
    debugPrint('Could not open $url: $e');
  }
}
