import 'package:flutter/material.dart';
import 'package:hijra_app/screens/home_screen.dart';
import 'package:hijra_app/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:hijra_app/state/language_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(create: (_) => LanguageProvider(), child: MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: context.watch<LanguageProvider>().language,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        if (deviceLocale != null) {
          for (final locale in supportedLocales) {
            if (locale.languageCode == deviceLocale.languageCode) {
              return locale; // phone is en or ar → use it
            }
          }
        }
        return const Locale('en'); // anything else → English
      },

      home: HomeScreen(),
    );
  }
}
