import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pages.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');
  final store = Store(await SharedPreferences.getInstance());
  runApp(ChistiantApp(store: store));
}

class ChistiantApp extends StatelessWidget {
  const ChistiantApp({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => MaterialApp(
        title: 'Life Chris',
        debugShowCheckedModeBanner: false,
        theme: themeChistiant(Brightness.light),
        darkTheme: themeChistiant(Brightness.dark),
        themeMode: store.theme,
        locale: const Locale('fr', 'FR'),
        supportedLocales: const [Locale('fr', 'FR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Accueil(store: store),
      ),
    );
  }
}
