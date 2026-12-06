import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/home.dart';
import 'screens/onboarding.dart';
import 'state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark));
  final state = AppState();
  await state.carregar();
  runApp(AppScope(state: state, child: const HerHubApp()));
}

class HerHubApp extends StatelessWidget {
  const HerHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    return MaterialApp(
      title: 'HerHub',
      debugShowCheckedModeBanner: false,
      theme: herhubTheme(altoContraste: st.altoContraste),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final sistema = mq.textScaler.scale(1);
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear((sistema * st.escalaTexto).clamp(1.0, 2.0).toDouble())),
          child: child!,
        );
      },
      home: st.cadastrada ? const Shell() : const BoasVindas(),
    );
  }
}
