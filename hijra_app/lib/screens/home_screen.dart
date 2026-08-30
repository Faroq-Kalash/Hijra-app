import 'package:flutter/material.dart';
import 'package:hijra_app/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:hijra_app/state/language_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = context.watch<LanguageProvider>().language;
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        backgroundColor: const Color.fromARGB(255, 161, 107, 91),
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 149, 95, 75),
              ),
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
