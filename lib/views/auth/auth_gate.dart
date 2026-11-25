import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:app_treino_academia/config/dependencias.dart';
import 'package:app_treino_academia/views/auth/login_page.dart';
import 'package:app_treino_academia/views/home/home_page.dart';

/// NAVEGAÇÃO: a cada mudança de autenticação (login, logout,
/// retorno do Google), decide qual tela exibir (requisito 4:
/// só usuários logados chegam na HomePage).
class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.deps});

  final Dependencias deps;

  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
        stream: deps.auth.mudancas,
        builder: (context, _) {
          final usuario = deps.auth.usuarioAtual;
          if (usuario == null) {
            // Se a sessão cair com outra tela aberta por cima (ex.: formulário),
            // fecha essas telas para o login aparecer.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                Navigator.of(context).popUntil((rota) => rota.isFirst);
              }
            });
            return LoginPage(auth: deps.auth);
          }
          return HomePage(usuario: usuario, deps: deps);
        },
      );
}
