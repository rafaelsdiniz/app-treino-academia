import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

import 'package:app_treino_academia/config/dependencias.dart';
import 'package:app_treino_academia/config/icones.dart';
import 'package:app_treino_academia/models/usuario_apresentacao.dart';
import 'package:app_treino_academia/views/catalogo/catalogo_page.dart';
import 'package:app_treino_academia/views/painel/painel_page.dart';
import 'package:app_treino_academia/views/perfil/perfil_page.dart';
import 'package:app_treino_academia/views/treinos/treinos_page.dart';
import 'package:app_treino_academia/views/widgets/barra_navegacao.dart';

/// VIEW: "casca" do app depois do login, com a barra de navegação
/// flutuante (Painel, Treinos, Exercícios, Perfil). Sem ViewModel: só
/// guarda qual aba está aberta.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.usuario,
    required this.deps,
    this.abaInicial = 0,
  });

  final User usuario;
  final Dependencias deps;

  /// Aba aberta ao entrar (0 = Painel).
  final int abaInicial;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _painel = 0;
  static const _treinos = 1;
  static const _exercicios = 2;

  late int _aba = widget.abaInicial;

  void _trocarAba(int aba) {
    setState(() => _aba = aba);
    // "Explorar exercícios" dos Primeiros passos do Painel.
    if (aba == _exercicios) {
      widget.deps.preferencias
          .marcarCatalogoExplorado(widget.usuario.id)
          .catchError((_) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final deps = widget.deps;
    return Scaffold(
      // O conteúdo passa por trás da barra flutuante (que desfoca o fundo).
      extendBody: true,
      // IndexedStack mantém o estado de cada aba ao trocar. "ativa" avisa a
      // aba quando ela volta a aparecer, para recarregar o que mudou em
      // outra aba.
      body: IndexedStack(
        index: _aba,
        children: [
          PainelPage(
            deps: deps,
            ativa: _aba == _painel,
            aoAbrirAba: _trocarAba,
            usuarioId: widget.usuario.id,
            nome: widget.usuario.primeiroNome,
          ),
          TreinosPage(repositorio: deps.treinos, ativa: _aba == _treinos),
          CatalogoPage(repositorio: deps.exercicios),
          PerfilPage(
            usuarioId: widget.usuario.id,
            email: widget.usuario.email ?? '',
            nomePadrao: widget.usuario.primeiroNome,
            fotoUrl: widget.usuario.fotoUrl,
            repositorio: deps.perfis,
            auth: deps.auth,
          ),
        ],
      ),
      bottomNavigationBar: BarraNavegacao(
        indiceAtual: _aba,
        aoSelecionar: _trocarAba,
        itens: const [
          ItemNavegacao(icone: Icones.navPainel, rotulo: 'Painel'),
          ItemNavegacao(icone: Icones.navTreinos, rotulo: 'Treinos'),
          ItemNavegacao(icone: Icones.navExercicios, rotulo: 'Exercícios'),
          ItemNavegacao(icone: Icones.navPerfil, rotulo: 'Perfil'),
        ],
      ),
    );
  }
}
