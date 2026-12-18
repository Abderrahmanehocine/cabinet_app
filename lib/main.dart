import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'brand.dart';
import 'l10n.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await localeController.restore();
  await themeController.restore();
  await auth.restore();
  appRestartController.configure(
    () => runApp(CabinetApp(key: ValueKey(appRestartController.generation))),
  );
  runApp(const CabinetApp());
}

class CabinetApp extends StatelessWidget {
  const CabinetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([auth, localeController, themeController]),
      builder: (context, _) => MaterialApp(
        title: localeController.locale == null
            ? 'Cabinet Médical'
            : AppLocalizations(localeController.locale!).t('Cabinet Médical'),
        navigatorKey: navKey,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.teal,
          brightness: Brightness.light,
          useMaterial3: true,
          scaffoldBackgroundColor: brandPaper,
          cardColor: brandSurface,
          dividerColor: brandLine,
        ),
        darkTheme: ThemeData(
          colorScheme:
              ColorScheme.fromSeed(
                seedColor: Colors.teal,
                brightness: Brightness.dark,
              ).copyWith(
                surface: brandSurface,
                surfaceContainerLowest: brandPaper,
                surfaceContainerLow: brandSurface,
                surfaceContainer: brandSurface,
                outline: brandLine,
              ),
          useMaterial3: true,
          scaffoldBackgroundColor: brandPaper,
          cardColor: brandSurface,
          dividerColor: brandLine,
        ),
        themeMode: themeController.mode,
        locale: localeController.locale,
        supportedLocales: const [Locale('en'), Locale('fr'), Locale('ar')],
        localizationsDelegates: const [
          AppLocalizationsDelegate(),
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: localeController.locale == null
            ? const LanguageSelectionScreen()
            : auth.isLoggedIn
            ? const HomeShell()
            : const LoginScreen(),
      ),
    );
  }
}
