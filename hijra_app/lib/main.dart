import 'package:flutter/material.dart';
import 'package:hijra_app/screens/home_screen.dart';
import 'package:hijra_app/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:hijra_app/state/language_provider.dart';
import 'package:hijra_app/state/theme_provider.dart';
import 'package:hijra_app/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Ensure that Flutter bindings are initialized before running the app
  final prefs = SharedPreferencesAsync(); // Create an instance of SharedPreferencesAsync to manage persistent storage
  final languageProvider = LanguageProvider(prefs); // Create an instance of LanguageProvider to manage the app's language state
  final themeProvider = ThemeProvider(
    prefs,
  ); // Create an instance of ThemeProvider to manage the app's theme state
  await Future.wait([themeProvider.load(), languageProvider.load()]); // Load the saved theme and language preferences asynchronously before running the app
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: languageProvider),
        ChangeNotifierProvider.value(value: themeProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: context.watch<ThemeProvider>().themeMode,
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
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const HomeScreen(),
    );
  }
}
