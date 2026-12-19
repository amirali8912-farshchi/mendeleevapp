import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'repositories/element_repository.dart';
import 'screens/periodic_table_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await ElementRepository.load();
  runApp(MendeleevApp(repository: repository));
}

class MendeleevApp extends StatelessWidget {
  const MendeleevApp({super.key, required this.repository});

  final ElementRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'جدول تناوبی عنصر ها',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: 'Vazirmatn',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3B82F6), brightness: Brightness.dark),
      ),
      home: PeriodicTableScreen(repository: repository),
    );
  }
}
