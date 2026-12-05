import 'package:material_ui/material_ui.dart';

import 'package:app_treino_academia/config/dependencias.dart';
import 'package:app_treino_academia/models/exercicio.dart';
import 'package:app_treino_academia/models/exercicio_do_treino.dart';
import 'package:app_treino_academia/models/perfil.dart';
import 'package:app_treino_academia/models/treino.dart';
import 'package:app_treino_academia/views/catalogo/catalogo_page.dart';
import 'package:app_treino_academia/views/catalogo/exercicio_detalhe_page.dart';
import 'package:app_treino_academia/views/introducao/introducao_page.dart';
import 'package:app_treino_academia/views/perfil/perfil_form_page.dart';
import 'package:app_treino_academia/views/perfil/sobre_page.dart';
import 'package:app_treino_academia/views/treinos/exercicio_do_treino_form_page.dart';
import 'package:app_treino_academia/views/treinos/treino_detalhe_page.dart';
import 'package:app_treino_academia/views/treinos/treino_form_page.dart';

/// Rotas nomeadas do app. A navegação é SEMPRE feita pelas Views
/// (Navigator.pushNamed), nunca pelos ViewModels (requisito 2).
///
/// A tela inicial não é rota: o AuthGate decide entre login e HomePage.
class Rotas {
  Rotas._();

  /// argumento: Treino (edição), int (novo treino nesse dia da semana)
  /// ou null (novo). Retorna true se salvou.
  static const treinoForm = '/treinos/form';

  /// argumento: Treino.
  static const treinoDetalhe = '/treinos/detalhe';

  /// argumento: ExercicioDoTreino (sem id = novo). Retorna true se salvou.
  static const exercicioDoTreinoForm = '/treinos/exercicio';

  /// Catálogo da wger em modo de escolha. argumento opcional:
  /// ({String? categoria, bool permitirDigitar}). Retorna o Exercicio
  /// escolhido ou CatalogoPage.digitarOutro.
  static const escolherExercicio = '/exercicios/escolher';

  /// argumento: Exercicio.
  static const exercicioDetalhe = '/exercicios/detalhe';

  /// argumento: Perfil. Retorna true se salvou.
  static const perfilForm = '/perfil/editar';

  static const sobre = '/sobre';

  /// A introdução de novo (aberta pelo Perfil); fecha ao concluir.
  static const introducao = '/introducao';

  static Route<dynamic>? gerar(RouteSettings settings, Dependencias deps) {
    final argumento = settings.arguments;
    final Widget? tela = switch (settings.name) {
      treinoForm => TreinoFormPage(
          repositorio: deps.treinos,
          original: argumento is Treino ? argumento : null,
          diaInicial: argumento is int ? argumento : null,
        ),
      treinoDetalhe => TreinoDetalhePage(
          treinos: deps.treinos,
          exercicios: deps.exerciciosDoTreino,
          treino: argumento! as Treino,
          catalogo: deps.exercicios,
        ),
      exercicioDoTreinoForm => ExercicioDoTreinoFormPage(
          repositorio: deps.exerciciosDoTreino,
          inicial: argumento! as ExercicioDoTreino,
        ),
      escolherExercicio => switch (argumento) {
          (:final String? categoria, :final bool permitirDigitar) =>
            CatalogoPage(
              repositorio: deps.exercicios,
              modoEscolha: true,
              categoriaInicial: categoria,
              permitirDigitar: permitirDigitar,
            ),
          _ => CatalogoPage(repositorio: deps.exercicios, modoEscolha: true),
        },
      exercicioDetalhe =>
        ExercicioDetalhePage(
          exercicio: argumento! as Exercicio,
          treinos: deps.treinos,
        ),
      perfilForm => PerfilFormPage(
          repositorio: deps.perfis, original: argumento! as Perfil),
      sobre => const SobrePage(),
      introducao => Builder(
          builder: (context) =>
              IntroducaoPage(aoConcluir: () => Navigator.pop(context)),
        ),
      _ => null,
    };
    if (tela == null) return null;
    return MaterialPageRoute<dynamic>(settings: settings, builder: (_) => tela);
  }
}
