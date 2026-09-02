import 'package:flutter/material.dart';
import 'package:hijra_app/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:hijra_app/state/language_provider.dart';
import 'package:hijra_app/state/theme_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = context.watch<LanguageProvider>().language;
    final l10n = AppLocalizations.of(context)!;
    final themeMode = context.watch<ThemeProvider>().themeMode;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          PopupMenuButton<ThemeMode>(
            onSelected: (mode) =>
                context.read<ThemeProvider>().setThemeMode(mode),
            icon: Icon(switch (themeMode) {
              ThemeMode.system =>
                MediaQuery.platformBrightnessOf(context) == Brightness.dark
                    ? Icons.dark_mode
                    : Icons.light_mode,
              ThemeMode.light => Icons.light_mode,
              ThemeMode.dark => Icons.dark_mode,
            }),
            itemBuilder: (context) => [
              CheckedPopupMenuItem(
                value: ThemeMode.system,
                checked: themeMode == ThemeMode.system,
                child: Text(l10n.themeSystem),
              ),
              CheckedPopupMenuItem(
                value: ThemeMode.light,
                checked: themeMode == ThemeMode.light,
                child: Text(l10n.themeLight),
              ),
              CheckedPopupMenuItem(
                value: ThemeMode.dark,
                checked: themeMode == ThemeMode.dark,
                child: Text(l10n.themeDark),
              ),
            ],
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(),
              child: Text(
                l10n.menuHeader,
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(title: Text(l10n.menuAccount), onTap: () {}),
            ListTile(title: Text(l10n.menuSettings), onTap: () {}),
            ListTile(title: Text(l10n.menuLogout), onTap: () {}),
            ...AppLocalizations.supportedLocales.map(
              (locale) => ListTile(
                title: Text(
                  locale.languageCode == 'ar' ? 'العربية' : 'English',
                ),
                selected: locale == selectedLanguage,
                onTap: () =>
                    context.read<LanguageProvider>().setLanguage(locale),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
