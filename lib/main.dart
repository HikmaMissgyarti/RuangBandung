import 'package:flutter/material.dart';
import 'database/database_factory.dart';
import 'pages/splash_page.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initializeDatabaseFactory();
  await muatTema();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: gelap,
        builder: (_, g, __) => MaterialApp(
          title: 'RuangBandung',
          debugShowCheckedModeBanner: false,
          theme: buatTema(Brightness.light),
          darkTheme: buatTema(Brightness.dark),
          themeMode: g ? ThemeMode.dark : ThemeMode.light,
          home: const SplashPage(),
        ),
      );
}
