import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:app_treino_academia/config/dependencias.dart';
import 'package:app_treino_academia/models/usuario_apresentacao.dart';
import 'package:app_treino_academia/viewmodels/entrada_view_model.dart';
import 'package:app_treino_academia/views/auth/login_page.dart';
import 'package:app_treino_academia/views/home/home_page.dart';
import 'package:app_treino_academia/views/introducao/introducao_page.dart';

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
          // A key troca a entrada quando outro usuário entra.
          return _Entrada(key: ValueKey(usuario.id), usuario: usuario, deps: deps);
        },
      );
}

/// Depois do login: no primeiro acesso mostra a introdução; depois, a
/// HomePage.
class _Entrada extends StatefulWidget {
  const _Entrada({super.key, required this.usuario, required this.deps});

  final User usuario;
  final Dependencias deps;

  @override
  State<_Entrada> createState() => _EntradaState();
}

class _EntradaState extends State<_Entrada> {
  late final EntradaViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = EntradaViewModel(widget.deps.preferencias, widget.usuario.id)
      ..carregar();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _vm,
        builder: (context, _) => AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: switch (_vm.mostrarIntroducao) {
            null => const Scaffold(key: ValueKey('lendo')),
            true => IntroducaoPage(
                key: const ValueKey('introducao'),
                nome: widget.usuario.primeiroNome,
                aoConcluir: _vm.concluirIntroducao,
              ),
            false => HomePage(
                key: const ValueKey('home'),
                usuario: widget.usuario,
                deps: widget.deps,
              ),
          },
        ),
      );
}
