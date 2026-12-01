import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:app_treino_academia/config/dependencias.dart';
import 'package:app_treino_academia/config/env.dart';
import 'package:app_treino_academia/config/rotas.dart';
import 'package:app_treino_academia/config/tema.dart';
import 'package:app_treino_academia/views/auth/auth_gate.dart';
import 'package:app_treino_academia/views/config_ausente_page.dart';
import 'package:app_treino_academia/views/splash_gate.dart';

/// Ponto de entrada. As chaves do Supabase NÃO ficam aqui: vêm de
/// --dart-define-from-file=env.json (ver lib/config/env.dart e README).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!Env.configurado) {
    runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'muque',
      home: ConfigAusentePage(),
    ));
    return;
  }

  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabasePublishableKey,
  );

  final deps = Dependencias.padrao();
  await deps.auth.aplicarManterConectado();

  runApp(TreinoApp(deps: deps));
}

class TreinoApp extends StatelessWidget {
  const TreinoApp({super.key, required this.deps});

  final Dependencias deps;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'muque',
        theme: Tema.claro,
        darkTheme: Tema.escuro,
        home: SplashGate(child: AuthGate(deps: deps)),
        onGenerateRoute: (settings) => Rotas.gerar(settings, deps),
      );
}
