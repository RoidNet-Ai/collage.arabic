import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';

/// The localisation delegates the app actually uses.
///
/// This app's widgets come from `material_ui`, so its MaterialLocalizations is
/// the type they look for, and the delegate list has to come from `material_ui`
/// too. The list `gen-l10n` writes into app_localizations.dart takes
/// GlobalMaterialLocalizations from `flutter_localizations`, which is a
/// different MaterialLocalizations: with it the Arabic locale finds no
/// MaterialLocalizations at all and every screen throws. Keeping the list here
/// means a regenerated localisation file cannot break the Arabic app, and
/// `generate: false` in pubspec.yaml keeps a build from rewriting the committed
/// file in the first place.
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];
