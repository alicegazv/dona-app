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
  runApp(AppScope(state: state, child: const DonaApp()));
}

class DonaApp extends StatelessWidget {
  const DonaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    return MaterialApp(
      title: 'Dona',
      debugShowCheckedModeBanner: false,
      theme: herhubTheme(altoContraste: st.altoContraste),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final sistema = mq.textScaler.scale(1);
        Widget tela = MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear((sistema * st.escalaTexto).clamp(1.0, 2.0).toDouble()), boldText: st.altoContraste || mq.boldText),
          child: child!,
        );
        if (st.altoContraste) {
          // Alto contraste: escurece os textos cinza e clareia os fundos claros em todo o app.
          const c = 1.55;
          const t = (1 - c) * 128;
          tela = ColorFiltered(
            colorFilter: const ColorFilter.matrix(<double>[c, 0, 0, 0, t, 0, c, 0, 0, t, 0, 0, c, 0, t, 0, 0, 0, 1, 0]),
            child: tela,
          );
        }
        return tela;
      },
      home: st.cadastrada && st.logado ? const Shell() : const BoasVindas(),
    );
  }
}
