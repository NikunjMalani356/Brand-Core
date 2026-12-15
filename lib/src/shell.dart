import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'banner_slot.dart';
import 'theme.dart';
import 'widgets.dart';

/// One tab of a [HomeShell]: its bar entry and the page it shows.
class ShellTab {
  const ShellTab({required this.icon, required this.label, required this.builder});

  final IconData icon;
  final String label;
  final WidgetBuilder builder;
}

/// The app shell every game shares: 2-3 tabs, the [BrandTabBar] at the bottom
/// and the [BannerSlot] under it (one banner for all tabs).
///
/// Tabs stay alive in an [IndexedStack]. Back on any tab but the first returns
/// to the first; only the first tab exits the app.
///
/// ```dart
/// HomeShell(
///   removeAds: progress.removeAds,
///   tabs: [
///     ShellTab(icon: Icons.home_rounded, label: 'Main', builder: (_) => const MainTab()),
///     ShellTab(icon: Icons.event_available_rounded, label: 'Daily Challenges', builder: (_) => const DailyTab()),
///   ],
/// )
/// ```
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.tabs,
    this.removeAds = false,
    this.initialTab = 0,
    this.onTabChanged,
    this.systemBars = lightSystemBars,
  }) : assert(tabs.length >= 2 && tabs.length <= 3, 'a shell has 2 or 3 tabs');

  final List<ShellTab> tabs;

  /// True once the player bought "Remove Ads"; no banner is requested.
  final bool removeAds;
  final int initialTab;
  final ValueChanged<int>? onTabChanged;
  final SystemUiOverlayStyle systemBars;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _tab = widget.initialTab.clamp(0, widget.tabs.length - 1);

  void _select(int i) {
    if (i == _tab) return;
    setState(() => _tab = i);
    widget.onTabChanged?.call(i);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: widget.systemBars,
        child: Scaffold(
          body: IndexedStack(
            index: _tab,
            children: [for (final t in widget.tabs) Builder(builder: t.builder)],
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BrandTabBar(
                tabs: [for (final t in widget.tabs) BrandTab(t.icon, t.label)],
                current: _tab,
                onSelect: _select,
              ),
              BannerSlot(removeAds: widget.removeAds),
            ],
          ),
        ),
      ),
    );
  }
}

/// A secondary button under the main one on a [HomeLayout].
class HomeAction {
  const HomeAction({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

/// The Main tab every game shares, top to bottom: a top row (coins on the left,
/// round icon buttons on the right), the Picture Reveal, the game's [hero]
/// (artwork and title), the main button and two secondary buttons.
///
/// The game supplies its own widgets and callbacks; this widget knows nothing
/// about progress or pictures. The page fills the screen and scrolls on short
/// screens.
class HomeLayout extends StatelessWidget {
  const HomeLayout({
    super.key,
    this.coins,
    this.leading,
    required this.topActions,
    required this.picture,
    required this.hero,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondary,
    this.pictureAspect = 5 / 3.2,
    this.pictureMaxWidth = 260,
  }) : assert(secondary.length == 2, 'two secondary buttons'),
       assert(coins != null || leading != null, 'give coins or a leading widget');

  /// Shows the coin chip on the left of the top row. Use [leading] to show
  /// something else there (a streak chip, say).
  final int? coins;
  final Widget? leading;

  /// Width / height of the game's picture, and the widest it may be drawn.
  final double pictureAspect;
  final double pictureMaxWidth;

  /// Round icon buttons on the right of the top row, e.g. `BlueIconButton`.
  final List<Widget> topActions;

  /// Builds the Picture Reveal for [pictureWidth] logical pixels (it scales
  /// with the screen height, so the page fits without scrolling).
  final Widget Function(BuildContext context, double pictureWidth) picture;

  /// Game artwork and title shown between the picture and the buttons.
  final Widget hero;

  final String primaryLabel;
  final VoidCallback onPrimary;
  final List<HomeAction> secondary;

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [leading ?? CoinChip(coins: coins!), const Spacer(), ...topActions]),
                      const SizedBox(height: 6),
                      Center(child: picture(context, (box.maxHeight * 0.26 * pictureAspect).clamp(120.0, pictureMaxWidth))),
                      const Spacer(),
                      const SizedBox(height: 8),
                      hero,
                      const Spacer(),
                      const SizedBox(height: 12),
                      PillButton(label: primaryLabel, onTap: onPrimary),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          for (var i = 0; i < 2; i++) ...[
                            if (i == 1) const SizedBox(width: 12),
                            Expanded(
                              child: PillButton(
                                label: secondary[i].label,
                                icon: secondary[i].icon,
                                primary: false,
                                height: 54,
                                onTap: secondary[i].onTap,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
