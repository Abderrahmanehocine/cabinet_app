import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await localeController.restore();
  await auth.restore();
  runApp(const CabinetApp());
}

class CabinetApp extends StatelessWidget {
  const CabinetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([auth, localeController]),
      builder: (context, _) => MaterialApp(
        title: localeController.locale == null
            ? 'Cabinet Médical'
            : AppLocalizations(localeController.locale!).t('Cabinet Médical'),
        navigatorKey: navKey,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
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
