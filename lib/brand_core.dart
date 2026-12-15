/// Shared look and building blocks for the math-games brand family
/// (Math Solitaire, Math Sort Tube, Number Match, Cross Math).
///
/// ```dart
/// import 'package:brand_core/brand_core.dart';
///
/// MaterialApp(theme: buildTheme(), ...);
/// Text('Level 3', style: T.title(34, color: C.blue));
/// PillButton(label: 'Play', onTap: start);
/// ```
library;

export 'src/ads.dart';
export 'src/album.dart';
export 'src/ads_manager.dart';
export 'src/analytics.dart';
export 'src/banner_slot.dart';
export 'src/connectivity_service.dart';
export 'src/consent.dart';
export 'src/daily.dart';
export 'src/daily_page.dart';
export 'src/effects.dart';
export 'src/family.dart';
export 'src/key_value_store.dart';
export 'src/remote_config_service.dart';
export 'src/settings.dart';
export 'src/shell.dart';
export 'src/splash.dart';
export 'src/theme.dart';
export 'src/widgets.dart';
