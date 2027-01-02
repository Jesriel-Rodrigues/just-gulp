import 'package:just_gulp/domain/volume.dart';
import 'package:just_gulp/l10n/app_localizations.dart';
import 'package:just_gulp/l10n/app_texts.dart';
import 'package:material_ui/material_ui.dart';

final ptTexts = AppTexts(const Locale('pt'), Measure.metric);
final enTexts = AppTexts(const Locale('en'), Measure.metric);

/// Shows [home] in Portuguese, for tests of a single screen.
class LocalizedApp extends StatelessWidget {
  const LocalizedApp({super.key, required this.home, this.theme});

  final Widget home;
  final ThemeData? theme;

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: theme,
    locale: const Locale('pt'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppTextsDelegate(Measure.metric),
      ...GlobalMaterialLocalizations.delegates,
    ],
    home: home,
  );
}
