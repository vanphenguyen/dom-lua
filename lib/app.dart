import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';
import 'services/store.dart';
import 'theme.dart';

class EmberApp extends StatefulWidget {
  const EmberApp({super.key, required this.store});

  final Store store;

  /// The delegates the app runs with.
  ///
  /// `GlobalMaterialLocalizations.delegates` is material_ui's own list, and
  /// using it matters: flutter_localizations ships a *different*
  /// `CupertinoLocalizations` class with the same name, and mixing the two
  /// families makes MaterialApp report that Vietnamese is unsupported even
  /// though both packages translate it. The plural list keeps the Material,
  /// Widgets and Cupertino delegates from one family.
  ///
  /// A test that pumps one screen on its own uses this same list, so the test
  /// setup cannot drift out of step with the real app.
  static List<LocalizationsDelegate<dynamic>> get delegates => [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  @override
  State<EmberApp> createState() => _EmberAppState();
}

class _EmberAppState extends State<EmberApp> {
  late String? _language = widget.store.language;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: emberTheme(),
      locale: _language == null ? null : Locale(_language!),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: EmberApp.delegates,
      home: HomeScreen(
        store: widget.store,
        onLanguage: (code) => setState(() => _language = code),
      ),
    );
  }
}
