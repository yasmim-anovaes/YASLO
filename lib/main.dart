import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'pages/autenticacao/inicio_page.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    print('Firebase inicializado: ${Firebase.apps.length}');

    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      print('Firebase inicializado com sucesso!');
    } else {
      print('Firebase já estava inicializado!');
    }

    print('Total de apps Firebase: ${Firebase.apps.length}');
  } catch (e, stack) {
    print('ERRO AO INICIALIZAR FIREBASE: $e');
    print(stack);
  }

  runApp(const YasLoApp());
}

class YasLoApp extends StatelessWidget {
  const YasLoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'YasLo - Finanças Inteligentes',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      home: const InicioPage(),
      supportedLocales: const [
        Locale('pt', 'BR'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
